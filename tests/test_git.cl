// Verification suite for Cluster Git + LLVM-IR-lifted upstream git/git modules

import "../src/core/strbuf"
import "../src/core/hash"
import "../src/core/packfile"
import "../src/core/xdiff"
import "../src/ir/levenshtein"

fn main():
    // 1. Verify LLVM-IR-lifted upstream git/varint.c encode_varint <-> decode_varint
    vals := [0, 127, 128, 300, 16384, 987654]
    i := 0
    while i < list_size(vals):
        v := vals[i]
        enc := pack_ir_encode_offset(v)
        dec := pack_ir_decode_offset(enc)
        assert(dec == v, "LLVM-IR varint roundtrip mismatch")
        i = i + 1
    put "PASS: LLVM-IR varint roundtrip"

    // 2. Verify LLVM-IR-lifted upstream git/levenshtein.c
    d1 := levenshtein(str_cstr("statis"), str_cstr("status"), 0, 1, 1, 1)
    assert(d1 == 1, "LLVM-IR levenshtein distance mismatch")
    put "PASS: LLVM-IR levenshtein"

    // 3. Verify LLVM-IR-lifted upstream git/sha256/block/sha256.c init vector
    h0 := git_ir_sha256_init_verify()
    assert(h0 == 1779033703, "LLVM-IR SHA-256 H0 init constant mismatch")
    put "PASS: LLVM-IR sha256 init"

    // 4. Verify canonical Git blob SHA-1 object ID (`git hash-object`)
    empty_b := sb_str_to_bytes("")
    assert(git_object_oid("blob", empty_b) == "e69de29bb2d1d6434b8b29ae775ad8c2e48c5391", "empty blob SHA-1 mismatch")
    hi_b := sb_str_to_bytes("hello\n")
    assert(git_object_oid("blob", hi_b) == "ce013625030ba8dba906f756967f9e9ca394464a", "hello blob SHA-1 mismatch")
    put "PASS: SHA-1 object hashing"

    // 5. Verify pkt-line & diff codecs
    pkt := pkt_encode_line("want deadbeef\n") + pkt_flush()
    lines := pkt_decode_lines(pkt)
    assert(list_size(lines) == 1, "pkt-line decode count")
    assert(lines[0] == "want deadbeef\n", "pkt-line payload")
    du := xdiff_unified("a.txt", "line1\nline2\n", "a.txt", "line1\nline2_mod\n")
    assert(string_contains(du, "-line2") == 1, "xdiff deleted line")
    assert(string_contains(du, "+line2_mod") == 1, "xdiff added line")
    put "ALL_CLUSTER_GIT_UNIT_AND_IR_TESTS=PASS"
