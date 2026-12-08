// Pure Cluster compatibility shims for LLVM-IR-lifted upstream git/git C modules

fn die(fmt: string, sz1: int, sz2: int):
    put "fatal: " + fmt
    sys_exit(128)

fn BUG_fl(file: string, line: int, fmt: string, val: int):
    put "BUG at " + file + ":" + to_text(line) + " (" + fmt + ")"
    sys_exit(1)
