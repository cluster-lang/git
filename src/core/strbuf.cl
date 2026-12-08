// Binary-safe byte buffer, file I/O, hex, and path helpers for Cluster Git

extern fn fopen(path: ptr, mode: ptr) -> ptr
extern fn fread(buf: ptr, sz: int, count: int, fp: ptr) -> int
extern fn fseek(fp: ptr, offset: int, whence: int) -> int
extern fn ftell(fp: ptr) -> int
extern fn fclose(fp: ptr) -> int

fn sb_str_to_bytes(s: string) -> vector[int]:
    out := vector[int]()
    n := len(s)
    i := 0
    while i < n:
        out.push(byte_at(s, i))
        i = i + 1
    return out

fn sb_bytes_to_str(&b: vector[int]) -> string:
    out := ""
    n := list_size(b)
    i := 0
    while i < n:
        c := b[i] & 255
        if c == 0:
            out = out + "?"
        else:
            out = out + chr(c)
        i = i + 1
    return out

fn sb_bytes_to_ptr(&b: vector[int]) -> ptr:
    n := list_size(b)
    sz := n
    if sz < 1:
        sz = 1
    unsafe:
        p := mem_alloc(sz)
        i := 0
        while i < n:
            ptr_write_u8(ptr_add(p, i), b[i] & 255)
            i = i + 1
        return p

fn sb_ptr_to_bytes(p: ptr, n: int) -> vector[int]:
    out := vector[int]()
    if p == null or n <= 0:
        return out
    unsafe:
        i := 0
        while i < n:
            out.push(ptr_read_u8(ptr_add(p, i)))
            i = i + 1
    return out

fn sb_read_file_bytes(path: string) -> vector[int]:
    out := vector[int]()
    unsafe:
        fp := fopen(str_cstr(path), str_cstr("rb"))
        if fp == null:
            return out
        fseek(fp, 0, 2)
        sz := ftell(fp)
        fseek(fp, 0, 0)
        if sz > 0:
            buf := mem_alloc(sz)
            got := fread(buf, 1, sz, fp)
            i := 0
            while i < got:
                out.push(ptr_read_u8(ptr_add(buf, i)))
                i = i + 1
        fclose(fp)
    return out

fn sb_write_file_bytes(path: string, &data: vector[int]) -> int:
    return file_write_bytes(path, data)

fn sb_hex_digit(v: int) -> string:
    if v < 10:
        return chr(48 + v)
    return chr(87 + v)

fn sb_bytes_to_hex(&b: vector[int]) -> string:
    out := ""
    n := list_size(b)
    i := 0
    while i < n:
        v := b[i] & 255
        out = out + sb_hex_digit((v >> 4) & 15) + sb_hex_digit(v & 15)
        i = i + 1
    return out

fn sb_hex_val(ch: int) -> int:
    if ch >= 48 and ch <= 57:
        return ch - 48
    if ch >= 97 and ch <= 102:
        return ch - 87
    if ch >= 65 and ch <= 70:
        return ch - 55
    return -1

fn sb_hex_to_bytes(hex_s: string) -> vector[int]:
    out := vector[int]()
    n := len(hex_s)
    i := 0
    while i + 1 < n:
        hi := sb_hex_val(byte_at(hex_s, i))
        lo := sb_hex_val(byte_at(hex_s, i + 1))
        if hi < 0 or lo < 0:
            return vector[int]()
        out.push((hi << 4) | lo)
        i = i + 2
    return out

fn sb_is_hex40(s: string) -> bool:
    if len(s) != 40:
        return false
    i := 0
    while i < 40:
        if sb_hex_val(byte_at(s, i)) < 0:
            return false
        i = i + 1
    return true

fn sb_push_u32_be(&out: vector[int], v: int):
    out.push((v >> 24) & 255)
    out.push((v >> 16) & 255)
    out.push((v >> 8) & 255)
    out.push(v & 255)

fn sb_read_u32_be(&b: vector[int], off: int) -> int:
    return ((b[off] & 255) << 24) | ((b[off + 1] & 255) << 16) | ((b[off + 2] & 255) << 8) | (b[off + 3] & 255)

fn sb_append_bytes(&dst: vector[int], &src: vector[int]):
    i := 0
    n := list_size(src)
    while i < n:
        dst.push(src[i])
        i = i + 1

fn sb_path_join(a: string, b: string) -> string:
    if len(a) == 0 or a == ".":
        return b
    if len(b) == 0:
        return a
    if byte_at(a, len(a) - 1) == 47:
        return a + b
    return a + "/" + b

fn sb_dirname(p: string) -> string:
    i := len(p) - 1
    while i >= 0:
        if byte_at(p, i) == 47:
            if i == 0:
                return "/"
            return p[0:i]
        i = i - 1
    return ""

fn sb_basename(p: string) -> string:
    i := len(p) - 1
    while i >= 0:
        if byte_at(p, i) == 47:
            return p[i + 1:len(p)]
        i = i - 1
    return p

fn sb_trim_nl(s: string) -> string:
    n := len(s)
    while n > 0 and (byte_at(s, n - 1) == 10 or byte_at(s, n - 1) == 13):
        n = n - 1
    return s[0:n]

fn sb_split_lines(s: string) -> vector[string]:
    out := vector[string]()
    n := len(s)
    start := 0
    i := 0
    while i < n:
        if byte_at(s, i) == 10:
            end := i
            if end > start and byte_at(s, end - 1) == 13:
                end = end - 1
            out.push(s[start:end])
            start = i + 1
        i = i + 1
    if start < n:
        out.push(s[start:n])
    return out
