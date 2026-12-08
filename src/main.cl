// Cluster Git CLI Entrypoint — Powered by cluster-anything (CIR + LLVM IR -> cl-il lift)

import "builtin/plumbing"
import "builtin/porcelain"
import "ir/levenshtein"

fn _suggest_similar_command(unknown: string) -> string:
    cmds := ["init", "status", "add", "commit", "log", "branch", "checkout", "tag", "reset", "diff", "rm", "remote", "hash-object", "cat-file", "update-index", "write-tree", "commit-tree", "read-tree", "ls-files", "ls-tree", "rev-parse", "update-ref", "symbolic-ref", "show-ref"]
    best := ""
    best_dist := 999
    i := 0
    while i < list_size(cmds):
        cand := cmds[i]
        d := levenshtein(str_cstr(unknown), str_cstr(cand), 0, 1, 1, 1)
        if d < best_dist:
            best_dist = d
            best = cand
        i = i + 1
    if best_dist <= 3:
        return best
    return ""

fn git_print_help():
    put "usage: git [-v | --version] [-h | --help] <command> [<args>]"
    put ""
    put "Cluster Git (compiled via Cluster + cluster-anything IR + cl-il lift)"
    put "  init, add, status, commit, log, branch, checkout, tag, reset, diff, rm, remote"
    put "  hash-object, cat-file, update-index, write-tree, commit-tree, read-tree, ls-files, ls-tree, rev-parse, update-ref, symbolic-ref, show-ref"

fn main():
    argc := sys_argc()
    if argc < 1:
        git_print_help()
        sys_exit(0)
    cmd := sys_arg(0)
    args := vector[string]()
    ai := 1
    while ai < argc:
        args.push(sys_arg(ai))
        ai = ai + 1

    if cmd == "--version" or cmd == "-v" or cmd == "version":
        put "git version 2.48.0.cluster-ir"
        sys_exit(0)
    if cmd == "--help" or cmd == "-h" or cmd == "help":
        git_print_help()
        sys_exit(0)

    if cmd == "init":
        sys_exit(cmd_init(args))
    if cmd == "hash-object":
        sys_exit(cmd_hash_object(args))
    if cmd == "cat-file":
        sys_exit(cmd_cat_file(args))
    if cmd == "update-index":
        sys_exit(cmd_update_index(args))
    if cmd == "write-tree":
        sys_exit(cmd_write_tree(args))
    if cmd == "commit-tree":
        sys_exit(cmd_commit_tree(args))
    if cmd == "read-tree":
        sys_exit(cmd_read_tree(args))
    if cmd == "ls-files":
        sys_exit(cmd_ls_files(args))
    if cmd == "ls-tree":
        sys_exit(cmd_ls_tree(args))
    if cmd == "rev-parse":
        sys_exit(cmd_rev_parse(args))
    if cmd == "update-ref":
        sys_exit(cmd_update_ref(args))
    if cmd == "symbolic-ref":
        sys_exit(cmd_symbolic_ref(args))
    if cmd == "show-ref":
        sys_exit(cmd_show_ref(args))
    if cmd == "add":
        sys_exit(cmd_add(args))
    if cmd == "commit":
        sys_exit(cmd_commit(args))
    if cmd == "status":
        sys_exit(cmd_status(args))
    if cmd == "log":
        sys_exit(cmd_log(args))
    if cmd == "branch":
        sys_exit(cmd_branch(args))
    if cmd == "checkout":
        sys_exit(cmd_checkout(args))
    if cmd == "tag":
        sys_exit(cmd_tag(args))
    if cmd == "reset":
        sys_exit(cmd_reset(args))
    if cmd == "diff":
        sys_exit(cmd_diff(args))
    if cmd == "rm":
        sys_exit(cmd_rm(args))
    if cmd == "remote":
        sys_exit(cmd_remote(args))

    put "git: '" + cmd + "' is not a git command. See 'git --help'."
    sim := _suggest_similar_command(cmd)
    if len(sim) > 0:
        put "\nThe most similar command is\n\t" + sim
    sys_exit(1)
