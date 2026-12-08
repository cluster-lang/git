fn llvm_memcpy_p0_p0_i64(dst: ptr, src: ptr, n: int, is_v: bool):
    unsafe:
        i := 0
        while i < n:
            ptr_write_u8(ptr_add(dst, i), ptr_read_u8(ptr_add(src, i)))
            i = i + 1

// Lifted by CL-IL (cl-il lift) - Package: varint

fn decode_varint(bufp: ptr) -> int:
    v_0: ptr := null
    v_1: int := 0
    v_2: int := 0
    conv1: int := 0
    buf_025: ptr := null
    tobool_not26: bool := false
    buf_028: ptr := null
    val_027: int := 0
    or_cond: bool := false
    v_3: int := 0
    add: int := 0
    shl: int := 0
    v_4: int := 0
    conv10: int := 0
    add11: int := 0
    buf_0: ptr := null
    tobool_not: bool := false
    val_0_lcssa: int := 0
    buf_0_lcssa: ptr := null
    retval_0: int := 0
    __bb := 0
    __prev_bb := -1
    while __bb >= 0:
        if __bb == 0:
            unsafe:
                v_0 = int_to_ptr(ptr_read(bufp))
            unsafe:
                v_1 = ptr_read_u8(v_0)
            v_2 = v_1 & 127
            conv1 = v_2
            unsafe:
                buf_025 = ptr_add(v_0, 1 * 1)
            tobool_not26 = ((v_1 & 255) - ((v_1 & 128) * 2)) > -1
            __prev_bb = 0
            if tobool_not26:
                __bb = 3
            else:
                __bb = 1
        elif __bb == 1:
            __phi_0 := buf_028
            if __prev_bb == 2:
                __phi_0 = buf_0
            elif __prev_bb == 0:
                __phi_0 = buf_025
            __phi_1 := val_027
            if __prev_bb == 2:
                __phi_1 = add11
            elif __prev_bb == 0:
                __phi_1 = conv1
            buf_028 = __phi_0
            val_027 = __phi_1
            or_cond = val_027 > 144115188075855870
            __prev_bb = 1
            if or_cond:
                __bb = 4
            else:
                __bb = 2
        elif __bb == 2:
            unsafe:
                v_3 = ptr_read_u8(buf_028)
            add = val_027 << 7
            shl = add + 128
            v_4 = v_3 & 127
            conv10 = v_4
            add11 = shl | conv10
            unsafe:
                buf_0 = ptr_add(buf_028, 1 * 1)
            tobool_not = ((v_3 & 255) - ((v_3 & 128) * 2)) > -1
            __prev_bb = 2
            if tobool_not:
                __bb = 3
            else:
                __bb = 1
        elif __bb == 3:
            __phi_0 := val_0_lcssa
            if __prev_bb == 0:
                __phi_0 = conv1
            elif __prev_bb == 2:
                __phi_0 = add11
            __phi_1 := buf_0_lcssa
            if __prev_bb == 0:
                __phi_1 = buf_025
            elif __prev_bb == 2:
                __phi_1 = buf_0
            val_0_lcssa = __phi_0
            buf_0_lcssa = __phi_1
            unsafe:
                ptr_write(bufp, ptr_to_int(buf_0_lcssa))
            __prev_bb = 3
            __bb = 4
        elif __bb == 4:
            __phi_0 := retval_0
            if __prev_bb == 3:
                __phi_0 = val_0_lcssa
            elif __prev_bb == 1:
                __phi_0 = 0
            retval_0 = __phi_0
            return retval_0
    return 0

fn encode_varint(value: int, buf: ptr) -> int:
    varint: ptr := null
    v_0: int := 0
    conv: int := 0
    arrayidx: ptr := null
    shr18: int := 0
    tobool_not19: bool := false
    shr21: int := 0
    pos_020: int := 0
    dec: int := 0
    v_1: int := 0
    conv2: int := 0
    dec3: int := 0
    idxprom4: int := 0
    arrayidx5: ptr := null
    shr: int := 0
    tobool_not: bool := false
    pos_0_lcssa: int := 0
    tobool6_not: bool := false
    idx_ext: int := 0
    add_ptr: ptr := null
    sub: int := 0
    conv8: int := 0
    sub9: int := 0
    __bb := 0
    __prev_bb := -1
    while __bb >= 0:
        if __bb == 0:
            unsafe:
                varint = mem_alloc(128)
            // intrinsic llvm_lifetime_start_p0
            v_0 = value
            conv = v_0 & 127
            unsafe:
                arrayidx = ptr_add(varint, 15 * 1)
            unsafe:
                ptr_write_u8(arrayidx, conv)
            shr18 = value >> 7
            tobool_not19 = shr18 == 0
            __prev_bb = 0
            if tobool_not19:
                __bb = 2
            else:
                __bb = 1
        elif __bb == 1:
            __phi_0 := shr21
            if __prev_bb == 1:
                __phi_0 = shr
            elif __prev_bb == 0:
                __phi_0 = shr18
            __phi_1 := pos_020
            if __prev_bb == 1:
                __phi_1 = dec3
            elif __prev_bb == 0:
                __phi_1 = 15
            shr21 = __phi_0
            pos_020 = __phi_1
            dec = shr21 + -1
            v_1 = dec
            conv2 = v_1 | -128
            dec3 = pos_020 + -1
            idxprom4 = dec3
            unsafe:
                arrayidx5 = ptr_add(varint, idxprom4 * 1)
            unsafe:
                ptr_write_u8(arrayidx5, conv2)
            shr = dec >> 7
            tobool_not = shr == 0
            __prev_bb = 1
            if tobool_not:
                __bb = 2
            else:
                __bb = 1
        elif __bb == 2:
            __phi_0 := pos_0_lcssa
            if __prev_bb == 0:
                __phi_0 = 15
            elif __prev_bb == 1:
                __phi_0 = dec3
            pos_0_lcssa = __phi_0
            tobool6_not = buf == null
            __prev_bb = 2
            if tobool6_not:
                __bb = 4
            else:
                __bb = 3
        elif __bb == 3:
            idx_ext = pos_0_lcssa
            unsafe:
                add_ptr = ptr_add(varint, idx_ext * 1)
            sub = 16 - idx_ext
            llvm_memcpy_p0_p0_i64(buf, add_ptr, sub, false)
            __prev_bb = 3
            __bb = 4
        elif __bb == 4:
            conv8 = pos_0_lcssa
            sub9 = 16 - conv8
            // intrinsic llvm_lifetime_end_p0
            return sub9
    return 0

