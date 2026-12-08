// Git repository layout discovery and `git init`

import "std/fs"
import "strbuf"

fn repo_find_git_dir(start_dir: string) -> string:
    cur := start_dir
    if len(cur) == 0:
        cur = "."
    steps := 0
    while steps < 16:
        cand := sb_path_join(cur, ".git")
        if dir_exists(cand) == 1 and path_exists(sb_path_join(cand, "HEAD")) == 1:
            return cand
        if path_exists(sb_path_join(cur, "HEAD")) == 1 and dir_exists(sb_path_join(cur, "objects")) == 1:
            return cur
        if cur == "." or cur == "/":
            return ""
        parent := sb_dirname(cur)
        if len(parent) == 0 or parent == cur:
            return ""
        cur = parent
        steps = steps + 1
    return ""

fn repo_workdir_from_git_dir(git_dir: string) -> string:
    if git_dir == ".git":
        return "."
    if len(git_dir) > 5 and git_dir[len(git_dir) - 5:len(git_dir)] == "/.git":
        return git_dir[0:len(git_dir) - 5]
    return sb_dirname(git_dir)

fn repo_init(target_dir: string, default_branch: string) -> string:
    root := target_dir
    if len(root) == 0:
        root = "."
    br := default_branch
    if len(br) == 0:
        br = "main"
    gdir := sb_path_join(root, ".git")
    ensure_dir(gdir)
    ensure_dir(sb_path_join(gdir, "objects"))
    ensure_dir(sb_path_join(gdir, "objects/info"))
    ensure_dir(sb_path_join(gdir, "objects/pack"))
    ensure_dir(sb_path_join(gdir, "refs"))
    ensure_dir(sb_path_join(gdir, "refs/heads"))
    ensure_dir(sb_path_join(gdir, "refs/tags"))
    ensure_dir(sb_path_join(gdir, "refs/remotes"))
    ensure_dir(sb_path_join(gdir, "info"))
    write_text(sb_path_join(gdir, "HEAD"), "ref: refs/heads/" + br + "\n")
    write_text(sb_path_join(gdir, "config"), "[core]\n\trepositoryformatversion = 0\n\tfilemode = true\n\tbare = false\n")
    write_text(sb_path_join(gdir, "description"), "Unnamed repository; edit this file 'description' to name the repository.\n")
    return gdir
