// Git Packfile v2 + pkt-line wire codec integrated with LLVM-IR-lifted upstream `varint.cl`

import "strbuf"
import "hash"
import "zlib_codec"
import "object_file"
import "../ir/varint"

fn pack_type_code(kind: string) -> int:
    if kind == "commit":
        return 1
    if kind == "tree":
        return 2
    if kind == "blob":
        return 3
    if kind == "tag":
        return 4
    return 3

fn pack_push_type_size(&out: vector[int], kind_code: int, size_in: int):
    sz := size_in
    b0 := ((kind_code & 7) << 4) | (sz & 15)
    sz = sz >> 4
    if sz > 0:
        b0 = b0 | 128
    out.push(b0)
    while sz > 0:
        nx := sz & 127
        sz = sz >> 7
        if sz > 0:
            nx = nx | 128
        out.push(nx)

fn pack_ir_encode_offset(off: int) -> vector[int]:
    // Directly invoke LLVM-IR-lifted `encode_varint` from upstream `git/git` varint.c!
    unsafe:
        buf := mem_alloc(32)
        n := encode_varint(off, buf)
        return sb_ptr_to_bytes(buf, n)

fn pack_ir_decode_offset(&bytes: vector[int]) -> int:
    // Directly invoke LLVM-IR-lifted `decode_varint` from upstream `git/git` varint.c!
    unsafe:
        buf := sb_bytes_to_ptr(bytes)
        pbox := mem_alloc(8)
        ptr_write(pbox, ptr_to_int(buf))
        return decode_varint(pbox)

fn pack_build_v2(git_dir: string, &oids: vector[string]) -> vector[int]:
    out := vector[int]()
    // PACK header (80, 65, 67, 75), version 2, object count
    out.push(80)
    out.push(65)
    out.push(67)
    out.push(75)
    sb_push_u32_be(out, 2)
    sb_push_u32_be(out, list_size(oids))

    i := 0
    while i < list_size(oids):
        obj := obj_read(git_dir, oids[i])
        if len(obj.oid) == 40:
            tcode := pack_type_code(obj.kind)
            pack_push_type_size(out, tcode, obj.size)
            zl := git_zlib_compress(obj.payload)
            sb_append_bytes(out, zl)
        i = i + 1

    tail := git_sha1_raw_20(out)
    sb_append_bytes(out, tail)
    return out

fn pkt_hex4(v: int) -> string:
    h0 := sb_hex_digit((v >> 12) & 15)
    h1 := sb_hex_digit((v >> 8) & 15)
    h2 := sb_hex_digit((v >> 4) & 15)
    h3 := sb_hex_digit(v & 15)
    return h0 + h1 + h2 + h3

fn pkt_encode_line(payload: string) -> string:
    total := 4 + len(payload)
    return pkt_hex4(total) + payload

fn pkt_flush() -> string:
    return "0000"

fn pkt_decode_lines(raw: string) -> vector[string]:
    out := vector[string]()
    pos := 0
    n := len(raw)
    while pos + 4 <= n:
        hdr := raw[pos:pos + 4]
        if hdr == "0000":
            pos = pos + 4
        else:
            sz := (sb_hex_val(byte_at(hdr, 0)) << 12) | (sb_hex_val(byte_at(hdr, 1)) << 8) | (sb_hex_val(byte_at(hdr, 2)) << 4) | sb_hex_val(byte_at(hdr, 3))
            if sz < 4 or pos + sz > n:
                return out
            out.push(raw[pos + 4:pos + sz])
            pos = pos + sz
    return out
