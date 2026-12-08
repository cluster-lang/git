// Git porcelain builtins (`status`, `add`, `commit`, `log`, `show`, `branch`, `checkout`,
// `tag`, `reset`, `diff`, `rm`, `mv`, `remote`, `clone`, `ls-remote`)

import "std/fs"
import "../core/strbuf"
import "../core/hash"
import "../core/repository"
import "../core/object_file"
import "../core/read_cache"
import "../core/refs"
import "../core/xdiff"
import "plumbing"

fn _collect_worktree_files(root: string, rel_dir: string, &out: vector[string]):
    abs := root
    if len(rel_dir) > 0:
        abs = sb_path_join(root, rel_dir)
    items := list_dir(abs)
    i := 0
    while i < list_size(items):
        nm := items[i]
        if nm != ".git" and nm != "." and nm != "..":
            rel := nm
            if len(rel_dir) > 0:
                rel = rel_dir + "/" + nm
            full := sb_path_join(root, rel)
            if dir_exists(full) == 1:
                _collect_worktree_files(root, rel, out)
            else:
                out.push(rel)
        i = i + 1

fn _find_entry(&entries: vector[IndexEntry], path: string) -> int:
    i := 0
    while i < list_size(entries):
        if entries[i].path == path:
            return i
        i = i + 1
    return -1

fn _materialize_tree(git_dir: string, workdir: string, tree_oid: string):
    prev := index_read(git_dir)
    flat := vector[IndexEntry]()
    _read_tree_into_entries(git_dir, tree_oid, "", flat)
    pi := 0
    while pi < list_size(prev):
        pp := prev[pi].path
        if _find_entry(flat, pp) < 0:
            rm_abs := sb_path_join(workdir, pp)
            if path_exists(rm_abs) == 1:
                remove_file(rm_abs)
        pi = pi + 1
    i := 0
    while i < list_size(flat):
        e := flat[i]
        blob := obj_read(git_dir, e.oid)
        dst := sb_path_join(workdir, e.path)
        par := sb_dirname(dst)
        if len(par) > 0:
            ensure_dir(par)
        sb_write_file_bytes(dst, blob.payload)
        i = i + 1
    index_write(git_dir, flat)

fn cmd_add(&args: vector[string]) -> int:
    if list_size(args) < 1:
        put "Nothing specified, nothing added."
        return 1
    gdir := repo_find_git_dir(".")
    if len(gdir) == 0:
        put "fatal: not a git repository"
        return 128
    wdir := repo_workdir_from_git_dir(gdir)
    entries := index_read(gdir)
    i := 0
    while i < list_size(args):
        arg := args[i]
        if arg == "." or arg == "-A" or arg == "--all":
            all := vector[string]()
            _collect_worktree_files(wdir, "", all)
            ai := 0
            while ai < list_size(all):
                rel := all[ai]
                abs := sb_path_join(wdir, rel)
                data := sb_read_file_bytes(abs)
                oid := obj_write(gdir, "blob", data, true)
                index_upsert(entries, IndexEntry(0, list_size(data), 33188, oid, rel))
                ai = ai + 1
        else:
            abs := sb_path_join(wdir, arg)
            if dir_exists(abs) == 1:
                sub := vector[string]()
                _collect_worktree_files(wdir, arg, sub)
                si := 0
                while si < list_size(sub):
                    rel := sub[si]
                    sabs := sb_path_join(wdir, rel)
                    data := sb_read_file_bytes(sabs)
                    oid := obj_write(gdir, "blob", data, true)
                    index_upsert(entries, IndexEntry(0, list_size(data), 33188, oid, rel))
                    si = si + 1
            elif path_exists(abs) == 1:
                data := sb_read_file_bytes(abs)
                oid := obj_write(gdir, "blob", data, true)
                index_upsert(entries, IndexEntry(0, list_size(data), 33188, oid, arg))
            else:
                put "fatal: pathspec '" + arg + "' did not match any files"
                return 128
        i = i + 1
    index_write(gdir, entries)
    return 0

fn cmd_commit(&args: vector[string]) -> int:
    msg := ""
    allow_empty := false
    i := 0
    while i < list_size(args):
        a := args[i]
        if a == "-m" and i + 1 < list_size(args):
            i = i + 1
            msg = args[i]
        elif a == "--allow-empty":
            allow_empty = true
        i = i + 1
    if len(msg) == 0:
        put "Aborting commit due to empty commit message."
        return 1
    gdir := repo_find_git_dir(".")
    if len(gdir) == 0:
        put "fatal: not a git repository"
        return 128
    entries := index_read(gdir)
    if list_size(entries) == 0 and not allow_empty:
        put "nothing to commit"
        return 1
    tree_oid := _write_tree_recursive(gdir, entries)
    head_oid := refs_resolve_ref(gdir, "HEAD")
    parents := vector[string]()
    if len(head_oid) == 40:
        parents.push(head_oid)
    c_oid := obj_write_commit(gdir, tree_oid, parents, "", msg)
    refs_update_head_target(gdir, c_oid)
    br := refs_current_branch(gdir)
    if len(br) == 0:
        br = "detached HEAD"
    root_note := ""
    if list_size(parents) == 0:
        root_note = " (root-commit)"
    put "[" + br + root_note + " " + c_oid[0:7] + "] " + msg
    return 0

fn cmd_status(&args: vector[string]) -> int:
    gdir := repo_find_git_dir(".")
    if len(gdir) == 0:
        put "fatal: not a git repository"
        return 128
    wdir := repo_workdir_from_git_dir(gdir)
    short_mode := false
    i := 0
    while i < list_size(args):
        if args[i] == "-s" or args[i] == "--short" or args[i] == "--porcelain":
            short_mode = true
        i = i + 1

    br := refs_current_branch(gdir)
    head_oid := refs_resolve_ref(gdir, "HEAD")
    head_entries := vector[IndexEntry]()
    if len(head_oid) == 40:
        hc := obj_read(gdir, head_oid)
        if hc.kind == "commit":
            c := obj_parse_commit(head_oid, hc.payload)
            _read_tree_into_entries(gdir, c.tree_oid, "", head_entries)

    idx_entries := index_read(gdir)
    wt_files := vector[string]()
    _collect_worktree_files(wdir, "", wt_files)

    if not short_mode:
        if len(br) > 0:
            put "On branch " + br
        else:
            put "HEAD detached at " + head_oid[0:7]
        if len(head_oid) == 0:
            put "\nNo commits yet"

    staged_cnt := 0
    ii := 0
    while ii < list_size(idx_entries):
        ie := idx_entries[ii]
        hi := _find_entry(head_entries, ie.path)
        if hi < 0:
            if short_mode:
                put "A  " + ie.path
            else:
                if staged_cnt == 0:
                    put "\nChanges to be committed:"
                put "  new file:   " + ie.path
            staged_cnt = staged_cnt + 1
        elif head_entries[hi].oid != ie.oid:
            if short_mode:
                put "M  " + ie.path
            else:
                if staged_cnt == 0:
                    put "\nChanges to be committed:"
                put "  modified:   " + ie.path
            staged_cnt = staged_cnt + 1
        ii = ii + 1

    mod_cnt := 0
    untracked_cnt := 0
    wi := 0
    while wi < list_size(wt_files):
        rel := wt_files[wi]
        ii2 := _find_entry(idx_entries, rel)
        if ii2 < 0:
            if short_mode:
                put "?? " + rel
            else:
                if untracked_cnt == 0:
                    put "\nUntracked files:"
                put "  " + rel
            untracked_cnt = untracked_cnt + 1
        else:
            data := sb_read_file_bytes(sb_path_join(wdir, rel))
            cur_oid := git_object_oid("blob", data)
            if cur_oid != idx_entries[ii2].oid:
                if short_mode:
                    put " M " + rel
                else:
                    if mod_cnt == 0:
                        put "\nChanges not staged for commit:"
                    put "  modified:   " + rel
                mod_cnt = mod_cnt + 1
        wi = wi + 1

    if not short_mode and staged_cnt == 0 and mod_cnt == 0 and untracked_cnt == 0:
        put "nothing to commit, working tree clean"
    return 0

fn cmd_log(&args: vector[string]) -> int:
    gdir := repo_find_git_dir(".")
    if len(gdir) == 0:
        put "fatal: not a git repository"
        return 128
    oneline := false
    max_n := 100
    spec := "HEAD"
    i := 0
    while i < list_size(args):
        a := args[i]
        if a == "--oneline":
            oneline = true
        elif a == "-n" and i + 1 < list_size(args):
            i = i + 1
            max_n = to_int(args[i])
        else:
            spec = a
        i = i + 1
    cur := refs_resolve_rev(gdir, spec)
    if len(cur) != 40:
        put "fatal: your current branch does not have any commits yet"
        return 128
    cnt := 0
    while len(cur) == 40 and cnt < max_n:
        obj := obj_read(gdir, cur)
        if obj.kind != "commit":
            return 0
        c := obj_parse_commit(cur, obj.payload)
        if oneline:
            put cur[0:7] + " " + c.message
        else:
            put "commit " + cur
            if len(c.author) > 0:
                put "Author: " + c.author
            put "\n    " + c.message + "\n"
        cnt = cnt + 1
        if list_size(c.parents) > 0:
            cur = c.parents[0]
        else:
            cur = ""
    return 0

fn cmd_branch(&args: vector[string]) -> int:
    gdir := repo_find_git_dir(".")
    if len(gdir) == 0:
        return 128
    cur_br := refs_current_branch(gdir)
    if list_size(args) == 0:
        names := vector[string]()
        oids := vector[string]()
        refs_collect_under(gdir, "refs/heads", names, oids)
        i := 0
        while i < list_size(names):
            bname := names[i]
            if len(bname) > 11:
                bname = bname[11:len(bname)]
            if bname == cur_br:
                put "* " + bname
            else:
                put "  " + bname
            i = i + 1
        return 0
    if args[0] == "-d" or args[0] == "-D":
        if list_size(args) < 2:
            return 129
        p := sb_path_join(gdir, "refs/heads/" + args[1])
        if path_exists(p) == 1:
            remove_file(p)
        return 0
    head_oid := refs_resolve_ref(gdir, "HEAD")
    if len(head_oid) != 40:
        put "fatal: not a valid object name: 'HEAD'"
        return 128
    refs_update_ref(gdir, "refs/heads/" + args[0], head_oid)
    return 0

fn cmd_checkout(&args: vector[string]) -> int:
    if list_size(args) < 1:
        return 129
    gdir := repo_find_git_dir(".")
    if len(gdir) == 0:
        return 128
    wdir := repo_workdir_from_git_dir(gdir)
    create_br := false
    target := args[0]
    if args[0] == "-b" and list_size(args) >= 2:
        create_br = true
        target = args[1]
    if create_br:
        head_oid := refs_resolve_ref(gdir, "HEAD")
        if len(head_oid) != 40:
            return 128
        refs_update_ref(gdir, "refs/heads/" + target, head_oid)
        write_text(sb_path_join(gdir, "HEAD"), "ref: refs/heads/" + target + "\n")
        put "Switched to a new branch '" + target + "'"
        return 0
    bref := sb_path_join(gdir, "refs/heads/" + target)
    if path_exists(bref) == 1:
        oid := sb_trim_nl(read_text(bref))
        write_text(sb_path_join(gdir, "HEAD"), "ref: refs/heads/" + target + "\n")
        cobj := obj_read(gdir, oid)
        if cobj.kind == "commit":
            c := obj_parse_commit(oid, cobj.payload)
            _materialize_tree(git_dir=gdir, workdir=wdir, tree_oid=c.tree_oid)
        put "Switched to branch '" + target + "'"
        return 0
    oid := refs_resolve_rev(gdir, target)
    if len(oid) == 40:
        write_text(sb_path_join(gdir, "HEAD"), oid + "\n")
        cobj := obj_read(gdir, oid)
        if cobj.kind == "commit":
            c := obj_parse_commit(oid, cobj.payload)
            _materialize_tree(gdir, wdir, c.tree_oid)
        put "HEAD is now at " + oid[0:7]
        return 0
    put "error: pathspec '" + target + "' did not match"
    return 1

fn cmd_tag(&args: vector[string]) -> int:
    gdir := repo_find_git_dir(".")
    if len(gdir) == 0:
        return 128
    if list_size(args) == 0:
        names := vector[string]()
        oids := vector[string]()
        refs_collect_under(gdir, "refs/tags", names, oids)
        i := 0
        while i < list_size(names):
            tn := names[i]
            if len(tn) > 10:
                tn = tn[10:len(tn)]
            put tn
            i = i + 1
        return 0
    if args[0] == "-d" and list_size(args) >= 2:
        tp := sb_path_join(gdir, "refs/tags/" + args[1])
        if path_exists(tp) == 1:
            remove_file(tp)
        return 0
    ann_msg := ""
    tname := ""
    i := 0
    while i < list_size(args):
        a := args[i]
        if a == "-a":
            _ := 0
        elif a == "-m" and i + 1 < list_size(args):
            i = i + 1
            ann_msg = args[i]
        else:
            tname = a
        i = i + 1
    head_oid := refs_resolve_ref(gdir, "HEAD")
    if len(head_oid) != 40 or len(tname) == 0:
        return 128
    if len(ann_msg) > 0:
        tag_oid := obj_write_tag(gdir, head_oid, "commit", tname, "", ann_msg)
        refs_update_ref(gdir, "refs/tags/" + tname, tag_oid)
    else:
        refs_update_ref(gdir, "refs/tags/" + tname, head_oid)
    return 0

fn cmd_reset(&args: vector[string]) -> int:
    gdir := repo_find_git_dir(".")
    if len(gdir) == 0:
        return 128
    wdir := repo_workdir_from_git_dir(gdir)
    mode := "mixed"
    spec := "HEAD"
    i := 0
    while i < list_size(args):
        a := args[i]
        if a == "--soft":
            mode = "soft"
        elif a == "--hard":
            mode = "hard"
        elif a == "--mixed":
            mode = "mixed"
        else:
            spec = a
        i = i + 1
    oid := refs_resolve_rev(gdir, spec)
    if len(oid) != 40:
        return 128
    refs_update_head_target(gdir, oid)
    if mode != "soft":
        cobj := obj_read(gdir, oid)
        if cobj.kind == "commit":
            c := obj_parse_commit(oid, cobj.payload)
            if mode == "hard":
                _materialize_tree(gdir, wdir, c.tree_oid)
            else:
                entries := vector[IndexEntry]()
                _read_tree_into_entries(gdir, c.tree_oid, "", entries)
                index_write(gdir, entries)
    return 0

fn cmd_diff(&args: vector[string]) -> int:
    gdir := repo_find_git_dir(".")
    if len(gdir) == 0:
        return 128
    wdir := repo_workdir_from_git_dir(gdir)
    entries := index_read(gdir)
    i := 0
    while i < list_size(entries):
        ie := entries[i]
        abs := sb_path_join(wdir, ie.path)
        if path_exists(abs) == 1:
            wt_b := sb_read_file_bytes(abs)
            wt_oid := git_object_oid("blob", wt_b)
            if wt_oid != ie.oid:
                obj := obj_read(gdir, ie.oid)
                txt_a := sb_bytes_to_str(obj.payload)
                txt_b := sb_bytes_to_str(wt_b)
                d := xdiff_unified(ie.path, txt_a, ie.path, txt_b)
                if len(d) > 0:
                    put d
        i = i + 1
    return 0

fn cmd_rm(&args: vector[string]) -> int:
    if list_size(args) < 1:
        return 129
    gdir := repo_find_git_dir(".")
    if len(gdir) == 0:
        return 128
    wdir := repo_workdir_from_git_dir(gdir)
    cached := false
    entries := index_read(gdir)
    i := 0
    while i < list_size(args):
        a := args[i]
        if a == "--cached":
            cached = true
        else:
            index_remove(entries, a)
            if not cached:
                abs := sb_path_join(wdir, a)
                if path_exists(abs) == 1:
                    remove_file(abs)
        i = i + 1
    index_write(gdir, entries)
    return 0

fn cmd_remote(&args: vector[string]) -> int:
    gdir := repo_find_git_dir(".")
    if len(gdir) == 0:
        return 128
    cfg_p := sb_path_join(gdir, "config")
    cfg := read_text(cfg_p)
    if list_size(args) == 0 or args[0] == "-v":
        lines := sb_split_lines(cfg)
        i := 0
        while i < list_size(lines):
            ln := lines[i]
            if len(ln) > 9 and ln[0:9] == "[remote \"":
                nm := ln[9:len(ln) - 2]
                put nm
            i = i + 1
        return 0
    if args[0] == "add" and list_size(args) >= 3:
        cfg = cfg + "\n[remote \"" + args[1] + "\"]\n\turl = " + args[2] + "\n\tfetch = +refs/heads/*:refs/remotes/" + args[1] + "/*\n"
        write_text(cfg_p, cfg)
        return 0
    return 0
