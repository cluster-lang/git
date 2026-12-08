// Binary-safe SHA-1 & SHA-256 hashing + LLVM-IR-lifted blk_SHA256 bridge

import "strbuf"
import "../ir/sha256"

fn _h_rol32(x: int, n: int) -> int:
    v := x & 4294967295
    return ((v << n) | (v >> (32 - n))) & 4294967295

fn git_sha1_raw_20(&msg: vector[int]) -> vector[int]:
    mask := 4294967295
    mlen := list_size(msg)
    bit_len := mlen * 8
    buf := vector[int]()
    i := 0
    while i < mlen:
        buf.push(msg[i] & 255)
        i = i + 1
    buf.push(128)
    while (list_size(buf) + 8) % 64 != 0:
        buf.push(0)
    hi := (bit_len >> 32) & mask
    lo := bit_len & mask
    sb_push_u32_be(buf, hi)
    sb_push_u32_be(buf, lo)

    h0 := 1732584193
    h1 := 4023233417
    h2 := 2562383102
    h3 := 271733878
    h4 := 3285377520

    total := list_size(buf)
    chunk := 0
    w := vector[int]()
    wi := 0
    while wi < 80:
        w.push(0)
        wi = wi + 1

    while chunk < total:
        t := 0
        while t < 16:
            bi := chunk + t * 4
            w[(t)] = ((buf[bi] << 24) | (buf[bi + 1] << 16) | (buf[bi + 2] << 8) | buf[bi + 3]) & mask
            t = t + 1
        while t < 80:
            w[(t)] = _h_rol32(w[t - 3] ^ w[t - 8] ^ w[t - 14] ^ w[t - 16], 1)
            t = t + 1

        a := h0
        b := h1
        c := h2
        d := h3
        e := h4

        k := 0
        while k < 80:
            f := 0
            kc := 0
            if k < 20:
                f = (b & c) | ((b ^ mask) & d)
                kc = 1518500249
            elif k < 40:
                f = b ^ c ^ d
                kc = 1859775393
            elif k < 60:
                f = (b & c) | (b & d) | (c & d)
                kc = 2400959708
            else:
                f = b ^ c ^ d
                kc = 3395469782
            temp := (_h_rol32(a, 5) + f + e + kc + w[k]) & mask
            e = d
            d = c
            c = _h_rol32(b, 30)
            b = a
            a = temp
            k = k + 1

        h0 = (h0 + a) & mask
        h1 = (h1 + b) & mask
        h2 = (h2 + c) & mask
        h3 = (h3 + d) & mask
        h4 = (h4 + e) & mask
        chunk = chunk + 64

    digest := vector[int]()
    sb_push_u32_be(digest, h0)
    sb_push_u32_be(digest, h1)
    sb_push_u32_be(digest, h2)
    sb_push_u32_be(digest, h3)
    sb_push_u32_be(digest, h4)
    return digest

fn git_sha1_bytes(&msg: vector[int]) -> string:
    d := git_sha1_raw_20(msg)
    return sb_bytes_to_hex(d)

fn git_sha1_str(s: string) -> string:
    b := sb_str_to_bytes(s)
    return git_sha1_bytes(b)

fn git_object_raw(obj_type: string, &payload: vector[int]) -> vector[int]:
    hdr := sb_str_to_bytes(obj_type + " " + to_text(list_size(payload)))
    hdr.push(0)
    sb_append_bytes(hdr, payload)
    return hdr

fn git_object_oid(obj_type: string, &payload: vector[int]) -> string:
    raw := git_object_raw(obj_type, payload)
    return git_sha1_bytes(raw)

fn git_ir_sha256_init_verify() -> int:
    unsafe:
        ctx := mem_alloc(128)
        blk_SHA256_Init(ctx)
        h0 := ptr_read_i32(ctx)
        return h0
