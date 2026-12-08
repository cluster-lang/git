// Git plumbing builtins (`init`, `hash-object`, `cat-file`, `update-index`, `write-tree`,
// `commit-tree`, `read-tree`, `ls-files`, `ls-tree`, `rev-parse`, `update-ref`, `symbolic-ref`,
// `show-ref`, `for-each-ref`, `pack-objects`)

import "std/fs"
import "../core/strbuf"
import "../core/hash"
import "../core/repository"
import "../core/object_file"
import "../core/read_cache"
import "../core/refs"
import "../core/packfile"

fn _find_slash_pos(s: string) -> int:
    i := 0
    while i < len(s):
        if byte_at(s, i) == 47:
            return i
        i = i + 1
    return -1

fn _write_tree_recursive(git_dir: string, &entries: vector[IndexEntry]) -> string:
    direct := vector[TreeEntry]()
    subdirs := vector[string]()
    i := 0
    while i < list_size(entries):
        e := entries[i]
        sp := _find_slash_pos(e.path)
        if sp < 0:
            m := "100644"
            if e.mode == 33261:
                m = "100755"
            direct.push(TreeEntry(m, e.path, e.oid))
        else:
            dname := e.path[0:sp]
            has := false
            di := 0
            while di < list_size(subdirs):
                if subdirs[di] == dname:
                    has = true
                    di = list_size(subdirs)
                di = di + 1
            if not has:
                subdirs.push(dname)
        i = i + 1

    si := 0
    while si < list_size(subdirs):
        sub := subdirs[si]
        prefix := sub + "/"
        sub_entries := vector[IndexEntry]()
        j := 0
        while j < list_size(entries):
            ep := entries[j].path
            if len(ep) > len(prefix) and ep[0:len(prefix)] == prefix:
                sub_entries.push(IndexEntry(entries[j].mtime_s, entries[j].size, entries[j].mode, entries[j].oid, ep[len(prefix):len(ep)]))
            j = j + 1
        sub_oid := _write_tree_recursive(git_dir, sub_entries)
        direct.push(TreeEntry("040000", sub, sub_oid))
        si = si + 1

    return obj_write_tree(git_dir, direct)

fn _read_tree_into_entries(git_dir: string, tree_oid: string, prefix: string, &out: vector[IndexEntry]):
    obj := obj_read(git_dir, tree_oid)
    if obj.kind != "tree":
        return
    tentries := obj_parse_tree(obj.payload)
    i := 0
    while i < list_size(tentries):
        te := tentries[i]
        full := te.name
        if len(prefix) > 0:
            full = prefix + "/" + te.name
        if te.mode == "040000" or te.mode == "40000":
            _read_tree_into_entries(git_dir, te.oid, full, out)
        else:
            blob := obj_read(git_dir, te.oid)
            m := 33188
            if te.mode == "100755":
                m = 33261
            out.push(IndexEntry(0, blob.size, m, te.oid, full))
        i = i + 1

fn cmd_init(&args: vector[string]) -> int:
    target := "."
    branch := "main"
    i := 0
    while i < list_size(args):
        a := args[i]
        if (a == "-b" or a == "--initial-branch") and i + 1 < list_size(args):
            i = i + 1
            branch = args[i]
        elif a != "-q" and a != "--quiet":
            target = a
        i = i + 1
    gdir := repo_init(target, branch)
    put "Initialized empty Git repository in " + real_path(gdir) + "/"
    return 0

fn cmd_hash_object(&args: vector[string]) -> int:
    write_db := false
    obj_type := "blob"
    fpath := ""
    i := 0
    while i < list_size(args):
        a := args[i]
        if a == "-w":
            write_db = true
        elif a == "-t" and i + 1 < list_size(args):
            i = i + 1
            obj_type = args[i]
        else:
            fpath = a
        i = i + 1
    if len(fpath) == 0:
        put "fatal: hash-object requires a file path"
        return 128
    gdir := repo_find_git_dir(".")
    if len(gdir) == 0 and write_db:
        put "fatal: not a git repository"
        return 128
    data := sb_read_file_bytes(fpath)
    oid := obj_write(gdir, obj_type, data, write_db)
    put oid
    return 0

fn cmd_cat_file(&args: vector[string]) -> int:
    if list_size(args) < 2:
        put "usage: git cat-file (-t|-s|-p) <object>"
        return 129
    mode := args[0]
    spec := args[1]
    gdir := repo_find_git_dir(".")
    if len(gdir) == 0:
        put "fatal: not a git repository"
        return 128
    oid := refs_resolve_rev(gdir, spec)
    if len(oid) != 40:
        put "fatal: Not a valid object name " + spec
        return 128
    obj := obj_read(gdir, oid)
    if len(obj.oid) == 0:
        put "fatal: git cat-file: could not read object " + oid
        return 128
    if mode == "-t":
        put obj.kind
        return 0
    if mode == "-s":
        put obj.size
        return 0
    if mode == "-p":
        if obj.kind == "tree":
            tentries := obj_parse_tree(obj.payload)
            i := 0
            while i < list_size(tentries):
                te := tentries[i]
                tkind := "blob"
                if te.mode == "040000" or te.mode == "40000":
                    tkind = "tree"
                m := te.mode
                if m == "40000":
                    m = "040000"
                put m + " " + tkind + " " + te.oid + "\t" + te.name
                i = i + 1
            return 0
        txt := sb_bytes_to_str(obj.payload)
        if len(txt) > 0 and byte_at(txt, len(txt) - 1) == 10:
            txt = txt[0:len(txt) - 1]
        put txt
        return 0
    return 1

fn cmd_update_index(&args: vector[string]) -> int:
    gdir := repo_find_git_dir(".")
    if len(gdir) == 0:
        put "fatal: not a git repository"
        return 128
    wdir := repo_workdir_from_git_dir(gdir)
    do_add := false
    do_remove := false
    paths := vector[string]()
    i := 0
    while i < list_size(args):
        a := args[i]
        if a == "--add":
            do_add = true
        elif a == "--remove":
            do_remove = true
        else:
            paths.push(a)
        i = i + 1
    entries := index_read(gdir)
    pi := 0
    while pi < list_size(paths):
        rel := paths[pi]
        abs := sb_path_join(wdir, rel)
        if path_exists(abs) == 1:
            data := sb_read_file_bytes(abs)
            oid := obj_write(gdir, "blob", data, true)
            mt := file_mtime_ns(abs) / 1000000000
            if do_add or list_size(entries) >= 0:
                index_upsert(entries, IndexEntry(mt, list_size(data), 33188, oid, rel))
        elif do_remove:
            index_remove(entries, rel)
        pi = pi + 1
    index_write(gdir, entries)
    return 0

fn cmd_write_tree(&args: vector[string]) -> int:
    gdir := repo_find_git_dir(".")
    if len(gdir) == 0:
        put "fatal: not a git repository"
        return 128
    entries := index_read(gdir)
    oid := _write_tree_recursive(gdir, entries)
    put oid
    return 0

fn cmd_commit_tree(&args: vector[string]) -> int:
    if list_size(args) < 1:
        put "usage: git commit-tree <tree> [-p <parent>] [-m <msg>]"
        return 129
    gdir := repo_find_git_dir(".")
    if len(gdir) == 0:
        put "fatal: not a git repository"
        return 128
    tree_oid := refs_resolve_rev(gdir, args[0])
    parents := vector[string]()
    msg := ""
    i := 1
    while i < list_size(args):
        a := args[i]
        if a == "-p" and i + 1 < list_size(args):
            i = i + 1
            p_oid := refs_resolve_rev(gdir, args[i])
            if len(p_oid) == 40:
                parents.push(p_oid)
        elif a == "-m" and i + 1 < list_size(args):
            i = i + 1
            if len(msg) > 0:
                msg = msg + "\n\n"
            msg = msg + args[i]
        i = i + 1
    c_oid := obj_write_commit(gdir, tree_oid, parents, "", msg)
    put c_oid
    return 0

fn cmd_read_tree(&args: vector[string]) -> int:
    if list_size(args) < 1:
        return 129
    gdir := repo_find_git_dir(".")
    if len(gdir) == 0:
        return 128
    spec := args[0]
    if spec == "--empty":
        empty := vector[IndexEntry]()
        index_write(gdir, empty)
        return 0
    oid := refs_resolve_rev(gdir, spec)
    obj := obj_read(gdir, oid)
    tree_oid := oid
    if obj.kind == "commit":
        c := obj_parse_commit(oid, obj.payload)
        tree_oid = c.tree_oid
    entries := vector[IndexEntry]()
    _read_tree_into_entries(gdir, tree_oid, "", entries)
    index_write(gdir, entries)
    return 0

fn cmd_ls_files(&args: vector[string]) -> int:
    gdir := repo_find_git_dir(".")
    if len(gdir) == 0:
        return 128
    stage := false
    i := 0
    while i < list_size(args):
        if args[i] == "-s" or args[i] == "--stage":
            stage = true
        i = i + 1
    entries := index_read(gdir)
    ei := 0
    while ei < list_size(entries):
        e := entries[ei]
        if stage:
            put "100644 " + e.oid + " 0\t" + e.path
        else:
            put e.path
        ei = ei + 1
    return 0

fn cmd_ls_tree(&args: vector[string]) -> int:
    if list_size(args) < 1:
        return 129
    gdir := repo_find_git_dir(".")
    if len(gdir) == 0:
        return 128
    recursive := false
    spec := ""
    i := 0
    while i < list_size(args):
        a := args[i]
        if a == "-r":
            recursive = true
        else:
            spec = a
        i = i + 1
    oid := refs_resolve_rev(gdir, spec)
    obj := obj_read(gdir, oid)
    tree_oid := oid
    if obj.kind == "commit":
        c := obj_parse_commit(oid, obj.payload)
        tree_oid = c.tree_oid
    if recursive:
        flat := vector[IndexEntry]()
        _read_tree_into_entries(gdir, tree_oid, "", flat)
        fi := 0
        while fi < list_size(flat):
            put "100644 blob " + flat[fi].oid + "\t" + flat[fi].path
            fi = fi + 1
        return 0
    tobj := obj_read(gdir, tree_oid)
    tentries := obj_parse_tree(tobj.payload)
    ti := 0
    while ti < list_size(tentries):
        te := tentries[ti]
        tk := "blob"
        if te.mode == "040000" or te.mode == "40000":
            tk = "tree"
        m := te.mode
        if m == "40000":
            m = "040000"
        put m + " " + tk + " " + te.oid + "\t" + te.name
        ti = ti + 1
    return 0

fn cmd_rev_parse(&args: vector[string]) -> int:
    if list_size(args) < 1:
        return 129
    gdir := repo_find_git_dir(".")
    if len(gdir) == 0:
        put "fatal: not a git repository"
        return 128
    a := args[0]
    if a == "--git-dir":
        put gdir
        return 0
    if a == "--show-toplevel":
        put real_path(repo_workdir_from_git_dir(gdir))
        return 0
    if a == "--abbrev-ref" and list_size(args) >= 2:
        if args[1] == "HEAD":
            br := refs_current_branch(gdir)
            if len(br) > 0:
                put br
            else:
                put "HEAD"
            return 0
    oid := refs_resolve_rev(gdir, a)
    if len(oid) != 40:
        put "fatal: ambiguous argument '" + a + "': unknown revision"
        return 128
    put oid
    return 0

fn cmd_update_ref(&args: vector[string]) -> int:
    if list_size(args) < 2:
        return 129
    gdir := repo_find_git_dir(".")
    if len(gdir) == 0:
        return 128
    if args[0] == "-d":
        p := sb_path_join(gdir, args[1])
        if path_exists(p) == 1:
            remove_file(p)
        return 0
    oid := refs_resolve_rev(gdir, args[1])
    if len(oid) != 40:
        return 128
    refs_update_ref(gdir, args[0], oid)
    return 0

fn cmd_symbolic_ref(&args: vector[string]) -> int:
    if list_size(args) < 1:
        return 129
    gdir := repo_find_git_dir(".")
    if len(gdir) == 0:
        return 128
    if list_size(args) == 1:
        raw := refs_head_raw(gdir)
        if len(raw) > 5 and raw[0:5] == "ref: ":
            put raw[5:len(raw)]
            return 0
        return 1
    write_text(sb_path_join(gdir, args[0]), "ref: " + args[1] + "\n")
    return 0

fn cmd_show_ref(&args: vector[string]) -> int:
    gdir := repo_find_git_dir(".")
    if len(gdir) == 0:
        return 128
    names := vector[string]()
    oids := vector[string]()
    refs_collect_under(gdir, "refs", names, oids)
    i := 0
    while i < list_size(names):
        put oids[i] + " " + names[i]
        i = i + 1
    return 0
