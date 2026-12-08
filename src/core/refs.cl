// Git references, symbolic HEAD, tags, branches, and revision parsing

import "std/fs"
import "strbuf"
import "object_file"

fn refs_head_raw(git_dir: string) -> string:
    hp := sb_path_join(git_dir, "HEAD")
    if path_exists(hp) == 0:
        return ""
    return sb_trim_nl(read_text(hp))

fn refs_current_branch(git_dir: string) -> string:
    raw := refs_head_raw(git_dir)
    if len(raw) > 5 and raw[0:5] == "ref: ":
        r := raw[5:len(raw)]
        if len(r) > 11 and r[0:11] == "refs/heads/":
            return r[11:len(r)]
        return r
    return ""

fn refs_head_ref_path(git_dir: string) -> string:
    raw := refs_head_raw(git_dir)
    if len(raw) > 5 and raw[0:5] == "ref: ":
        return raw[5:len(raw)]
    return ""

fn refs_resolve_ref(git_dir: string, ref_name: string) -> string:
    if ref_name == "HEAD":
        raw := refs_head_raw(git_dir)
        if len(raw) > 5 and raw[0:5] == "ref: ":
            return refs_resolve_ref(git_dir, raw[5:len(raw)])
        if sb_is_hex40(raw):
            return raw
        return ""
    cand_exact := sb_path_join(git_dir, ref_name)
    if path_exists(cand_exact) == 1:
        val := sb_trim_nl(read_text(cand_exact))
        if len(val) > 5 and val[0:5] == "ref: ":
            return refs_resolve_ref(git_dir, val[5:len(val)])
        return val
    cand_head := sb_path_join(git_dir, "refs/heads/" + ref_name)
    if path_exists(cand_head) == 1:
        return sb_trim_nl(read_text(cand_head))
    cand_tag := sb_path_join(git_dir, "refs/tags/" + ref_name)
    if path_exists(cand_tag) == 1:
        return sb_trim_nl(read_text(cand_tag))
    return ""

fn refs_update_ref(git_dir: string, ref_path: string, oid: string) -> int:
    full := sb_path_join(git_dir, ref_path)
    ensure_dir(sb_dirname(full))
    return write_text(full, oid + "\n")

fn refs_update_head_target(git_dir: string, oid: string) -> int:
    sym := refs_head_ref_path(git_dir)
    if len(sym) > 0:
        return refs_update_ref(git_dir, sym, oid)
    return write_text(sb_path_join(git_dir, "HEAD"), oid + "\n")

fn refs_collect_under(git_dir: string, rel_dir: string, &names_out: vector[string], &oids_out: vector[string]):
    abs := sb_path_join(git_dir, rel_dir)
    if dir_exists(abs) == 0:
        return
    items := list_dir(abs)
    i := 0
    while i < list_size(items):
        nm := items[i]
        rel := rel_dir + "/" + nm
        full := sb_path_join(git_dir, rel)
        if dir_exists(full) == 1:
            refs_collect_under(git_dir, rel, names_out, oids_out)
        else:
            v := sb_trim_nl(read_text(full))
            if sb_is_hex40(v):
                names_out.push(rel)
                oids_out.push(v)
        i = i + 1

fn refs_resolve_rev(git_dir: string, spec: string) -> string:
    if sb_is_hex40(spec):
        return spec
    // Support HEAD~N and <ref>~N
    tilde_pos := -1
    ti := 0
    while ti < len(spec):
        if byte_at(spec, ti) == 126:
            tilde_pos = ti
            ti = len(spec)
        ti = ti + 1
    if tilde_pos > 0:
        base := spec[0:tilde_pos]
        steps := 1
        if tilde_pos + 1 < len(spec):
            steps = to_int(spec[tilde_pos + 1:len(spec)])
        oid := refs_resolve_rev(git_dir, base)
        while steps > 0 and len(oid) == 40:
            obj := obj_read(git_dir, oid)
            if obj.kind != "commit":
                return ""
            c := obj_parse_commit(oid, obj.payload)
            if list_size(c.parents) == 0:
                return ""
            oid = c.parents[0]
            steps = steps - 1
        return oid

    direct := refs_resolve_ref(git_dir, spec)
    if len(direct) == 40:
        return direct
    if len(spec) >= 4:
        sub := sb_path_join(git_dir, "objects/" + spec[0:2])
        if dir_exists(sub) == 1:
            rest := spec[2:len(spec)]
            files := list_dir(sub)
            fi := 0
            while fi < list_size(files):
                fnm := files[fi]
                if len(fnm) >= len(rest) and fnm[0:len(rest)] == rest:
                    return spec[0:2] + fnm
                fi = fi + 1
    return ""
