fn xmalloc(sz: int) -> ptr:
    unsafe:
        return mem_alloc(sz)

fn free(p: ptr):
    if p == null:
        return
    return

import "git_ir_compat"

fn strlen(s: ptr) -> int:
    unsafe:
        i := 0
        while ptr_read_u8(ptr_add(s, i)) != 0:
            i = i + 1
        return i

// Lifted by CL-IL (cl-il lift) - Package: levenshtein

g__str := "size_t overflow: %lu * %lu"

fn levenshtein(string1: ptr, string2: ptr, w: int, s: int, a: int, d: int) -> int:
    call: int := 0
    conv: int := 0
    call1: int := 0
    conv2: int := 0
    add: int := 0
    sext: int := 0
    conv3: int := 0
    cmp_i: bool := false
    mul_i: int := 0
    call5: ptr := null
    call9: ptr := null
    call13: ptr := null
    cmp_not198: bool := false
    v_0: int := 0
    wide_trip_count: int := 0
    cmp16202: bool := false
    cmp23200: bool := false
    wide_trip_count221: int := 0
    wide_trip_count215: int := 0
    indvars_iv: int := 0
    arrayidx: ptr := null
    v_1: int := 0
    v_2: int := 0
    indvars_iv_next: int := 0
    exitcond_not: bool := false
    exitcond222_not: bool := false
    indvars_iv217: int := 0
    row0_0206: ptr := null
    row2_0204: ptr := null
    row1_0203: ptr := null
    indvars_iv_next218: int := 0
    v_3: int := 0
    v_4: int := 0
    arrayidx29: ptr := null
    cmp41: bool := false
    arrayidx47: ptr := null
    indvars_iv211: int := 0
    arrayidx27: ptr := null
    v_5: int := 0
    v_6: int := 0
    arrayidx32: ptr := null
    v_7: int := 0
    cmp34_not: bool := false
    mul36: int := 0
    add37: int := 0
    indvars_iv_next212: int := 0
    arrayidx40: ptr := null
    cmp43: bool := false
    or_cond: bool := false
    v_8: int := 0
    v_9: int := 0
    cmp52: bool := false
    v_10: int := 0
    v_11: int := 0
    arrayidx60: ptr := null
    v_12: int := 0
    cmp62: bool := false
    arrayidx70: ptr := null
    v_13: int := 0
    add71: int := 0
    cmp72: bool := false
    v_14: int := 0
    arrayidx86: ptr := null
    v_15: int := 0
    add87: int := 0
    cmp88: bool := false
    v_16: int := 0
    arrayidx103: ptr := null
    v_17: int := 0
    add104: int := 0
    cmp105: bool := false
    exitcond216_not: bool := false
    row1_0_lcssa: ptr := null
    row2_0_lcssa: ptr := null
    row0_0_lcssa: ptr := null
    v_18: int := 0
    arrayidx122: ptr := null
    v_19: int := 0
    __bb := 0
    __prev_bb := -1
    while __bb >= 0:
        if __bb == 0:
            call = strlen(string1)
            conv = call
            call1 = strlen(string2)
            conv2 = call1
            add = call1 << 32
            sext = add + 4294967296
            conv3 = sext >> 32
            cmp_i = conv3 > 4611686018427387903
            __prev_bb = 0
            if cmp_i:
                __bb = 1
            else:
                __bb = 2
        elif __bb == 1:
            die(g__str, 4, conv3)
            __prev_bb = 1
            __bb = 2
        elif __bb == 2:
            mul_i = sext >> 30
            call5 = xmalloc(mul_i)
            call9 = xmalloc(mul_i)
            call13 = xmalloc(mul_i)
            cmp_not198 = conv2 < 0
            __prev_bb = 2
            if cmp_not198:
                __bb = 4
            else:
                __bb = 3
        elif __bb == 3:
            v_0 = call1 + 1
            wide_trip_count = v_0 & 4294967295
            __prev_bb = 3
            __bb = 6
        elif __bb == 4:
            cmp16202 = conv > 0
            __prev_bb = 4
            if cmp16202:
                __bb = 5
            else:
                __bb = 20
        elif __bb == 5:
            cmp23200 = conv2 > 0
            wide_trip_count221 = call & 2147483647
            wide_trip_count215 = call1 & 2147483647
            __prev_bb = 5
            __bb = 8
        elif __bb == 6:
            __phi_0 := indvars_iv
            if __prev_bb == 3:
                __phi_0 = 0
            elif __prev_bb == 6:
                __phi_0 = indvars_iv_next
            indvars_iv = __phi_0
            unsafe:
                arrayidx = ptr_add(call9, indvars_iv * 4)
            v_1 = indvars_iv
            v_2 = a * v_1
            unsafe:
                ptr_write_i32(arrayidx, v_2)
            indvars_iv_next = indvars_iv + 1
            exitcond_not = indvars_iv_next == wide_trip_count
            __prev_bb = 6
            if exitcond_not:
                __bb = 4
            else:
                __bb = 6
        elif __bb == 7:
            exitcond222_not = indvars_iv_next218 == wide_trip_count221
            __prev_bb = 7
            if exitcond222_not:
                __bb = 20
            else:
                __bb = 8
        elif __bb == 8:
            __phi_0 := indvars_iv217
            if __prev_bb == 5:
                __phi_0 = 0
            elif __prev_bb == 7:
                __phi_0 = indvars_iv_next218
            __phi_1 := row0_0206
            if __prev_bb == 5:
                __phi_1 = call5
            elif __prev_bb == 7:
                __phi_1 = row1_0203
            __phi_2 := row2_0204
            if __prev_bb == 5:
                __phi_2 = call13
            elif __prev_bb == 7:
                __phi_2 = row0_0206
            __phi_3 := row1_0203
            if __prev_bb == 5:
                __phi_3 = call9
            elif __prev_bb == 7:
                __phi_3 = row2_0204
            indvars_iv217 = __phi_0
            row0_0206 = __phi_1
            row2_0204 = __phi_2
            row1_0203 = __phi_3
            indvars_iv_next218 = indvars_iv217 + 1
            v_3 = indvars_iv_next218
            v_4 = d * v_3
            unsafe:
                ptr_write_i32(row2_0204, v_4)
            __prev_bb = 8
            if cmp23200:
                __bb = 9
            else:
                __bb = 7
        elif __bb == 9:
            unsafe:
                arrayidx29 = ptr_add(string1, indvars_iv217 * 1)
            cmp41 = indvars_iv217 != 0
            unsafe:
                arrayidx47 = ptr_add(arrayidx29, -1 * 1)
            __prev_bb = 9
            __bb = 10
        elif __bb == 10:
            __phi_0 := indvars_iv211
            if __prev_bb == 9:
                __phi_0 = 0
            elif __prev_bb == 19:
                __phi_0 = indvars_iv_next212
            indvars_iv211 = __phi_0
            unsafe:
                arrayidx27 = ptr_add(row1_0203, indvars_iv211 * 4)
            unsafe:
                v_5 = ptr_read_i32(arrayidx27)
            unsafe:
                v_6 = ptr_read_u8(arrayidx29)
            unsafe:
                arrayidx32 = ptr_add(string2, indvars_iv211 * 1)
            unsafe:
                v_7 = ptr_read_u8(arrayidx32)
            cmp34_not = v_6 == v_7
            if cmp34_not:
                mul36 = 0
            else:
                mul36 = s
            add37 = mul36 + v_5
            indvars_iv_next212 = indvars_iv211 + 1
            unsafe:
                arrayidx40 = ptr_add(row2_0204, indvars_iv_next212 * 4)
            unsafe:
                ptr_write_i32(arrayidx40, add37)
            cmp43 = indvars_iv211 != 0
            or_cond = cmp41 and cmp43
            __prev_bb = 10
            if or_cond:
                __bb = 11
            else:
                __bb = 15
        elif __bb == 11:
            unsafe:
                v_8 = ptr_read_u8(arrayidx47)
            unsafe:
                v_9 = ptr_read_u8(arrayidx32)
            cmp52 = v_8 == v_9
            __prev_bb = 11
            if cmp52:
                __bb = 12
            else:
                __bb = 15
        elif __bb == 12:
            unsafe:
                v_10 = ptr_read_u8(arrayidx29)
            v_11 = indvars_iv211 + -1
            unsafe:
                arrayidx60 = ptr_add(string2, v_11 * 1)
            unsafe:
                v_12 = ptr_read_u8(arrayidx60)
            cmp62 = v_10 == v_12
            __prev_bb = 12
            if cmp62:
                __bb = 13
            else:
                __bb = 15
        elif __bb == 13:
            unsafe:
                arrayidx70 = ptr_add(row0_0206, v_11 * 4)
            unsafe:
                v_13 = ptr_read_i32(arrayidx70)
            add71 = v_13 + w
            cmp72 = add37 > add71
            __prev_bb = 13
            if cmp72:
                __bb = 14
            else:
                __bb = 15
        elif __bb == 14:
            unsafe:
                ptr_write_i32(arrayidx40, add71)
            __prev_bb = 14
            __bb = 15
        elif __bb == 15:
            unsafe:
                v_14 = ptr_read_i32(arrayidx40)
            unsafe:
                arrayidx86 = ptr_add(row1_0203, indvars_iv_next212 * 4)
            unsafe:
                v_15 = ptr_read_i32(arrayidx86)
            add87 = v_15 + d
            cmp88 = v_14 > add87
            __prev_bb = 15
            if cmp88:
                __bb = 16
            else:
                __bb = 17
        elif __bb == 16:
            unsafe:
                ptr_write_i32(arrayidx40, add87)
            __prev_bb = 16
            __bb = 17
        elif __bb == 17:
            unsafe:
                v_16 = ptr_read_i32(arrayidx40)
            unsafe:
                arrayidx103 = ptr_add(row2_0204, indvars_iv211 * 4)
            unsafe:
                v_17 = ptr_read_i32(arrayidx103)
            add104 = v_17 + a
            cmp105 = v_16 > add104
            __prev_bb = 17
            if cmp105:
                __bb = 18
            else:
                __bb = 19
        elif __bb == 18:
            unsafe:
                ptr_write_i32(arrayidx40, add104)
            __prev_bb = 18
            __bb = 19
        elif __bb == 19:
            exitcond216_not = indvars_iv_next212 == wide_trip_count215
            __prev_bb = 19
            if exitcond216_not:
                __bb = 7
            else:
                __bb = 10
        elif __bb == 20:
            __phi_0 := row1_0_lcssa
            if __prev_bb == 4:
                __phi_0 = call9
            elif __prev_bb == 7:
                __phi_0 = row2_0204
            __phi_1 := row2_0_lcssa
            if __prev_bb == 4:
                __phi_1 = call13
            elif __prev_bb == 7:
                __phi_1 = row0_0206
            __phi_2 := row0_0_lcssa
            if __prev_bb == 4:
                __phi_2 = call5
            elif __prev_bb == 7:
                __phi_2 = row1_0203
            row1_0_lcssa = __phi_0
            row2_0_lcssa = __phi_1
            row0_0_lcssa = __phi_2
            v_18 = add >> 30
            unsafe:
                arrayidx122 = ptr_add(row1_0_lcssa, v_18 * 1)
            unsafe:
                v_19 = ptr_read_i32(arrayidx122)
            free(row0_0_lcssa)
            free(row1_0_lcssa)
            free(row2_0_lcssa)
            return v_19
    return 0

