// Lifted by CL-IL (cl-il lift) - Package: hex_ll

g_hexval_table: ptr := null

fn hex_to_bytes(binary: ptr, hex: ptr, len: int) -> int:
    tobool_not11: bool := false
    len_addr_014: int := 0
    hex_addr_013: ptr := null
    binary_addr_012: ptr := null
    v_0: int := 0
    idxprom_i: int := 0
    arrayidx_i: ptr := null
    v_1: int := 0
    conv_i: int := 0
    shl: int := 0
    arrayidx1: ptr := null
    v_2: int := 0
    idxprom_i8: int := 0
    arrayidx_i9: ptr := null
    v_3: int := 0
    conv_i10: int := 0
    v_or: int := 0
    tobool3_not: bool := false
    conv: int := 0
    incdec_ptr: ptr := null
    dec: int := 0
    add_ptr: ptr := null
    tobool_not: bool := false
    retval_2: int := 0
    __bb := 0
    __prev_bb := -1
    while __bb >= 0:
        if __bb == 0:
            tobool_not11 = len == 0
            __prev_bb = 0
            if tobool_not11:
                __bb = 3
            else:
                __bb = 1
        elif __bb == 1:
            __phi_0 := len_addr_014
            if __prev_bb == 2:
                __phi_0 = dec
            elif __prev_bb == 0:
                __phi_0 = len
            __phi_1 := hex_addr_013
            if __prev_bb == 2:
                __phi_1 = add_ptr
            elif __prev_bb == 0:
                __phi_1 = hex
            __phi_2 := binary_addr_012
            if __prev_bb == 2:
                __phi_2 = incdec_ptr
            elif __prev_bb == 0:
                __phi_2 = binary
            len_addr_014 = __phi_0
            hex_addr_013 = __phi_1
            binary_addr_012 = __phi_2
            unsafe:
                v_0 = ptr_read_u8(hex_addr_013)
            idxprom_i = v_0
            unsafe:
                arrayidx_i = ptr_add(g_hexval_table, idxprom_i * 1)
            unsafe:
                v_1 = ptr_read_u8(arrayidx_i)
            conv_i = v_1
            shl = conv_i << 4
            unsafe:
                arrayidx1 = ptr_add(hex_addr_013, 1 * 1)
            unsafe:
                v_2 = ptr_read_u8(arrayidx1)
            idxprom_i8 = v_2
            unsafe:
                arrayidx_i9 = ptr_add(g_hexval_table, idxprom_i8 * 1)
            unsafe:
                v_3 = ptr_read_u8(arrayidx_i9)
            conv_i10 = v_3
            v_or = shl | conv_i10
            tobool3_not = v_or < 256
            __prev_bb = 1
            if tobool3_not:
                __bb = 2
            else:
                __bb = 3
        elif __bb == 2:
            conv = v_or
            unsafe:
                incdec_ptr = ptr_add(binary_addr_012, 1 * 1)
            unsafe:
                ptr_write_u8(binary_addr_012, conv)
            dec = len_addr_014 + -1
            unsafe:
                add_ptr = ptr_add(hex_addr_013, 2 * 1)
            tobool_not = dec == 0
            __prev_bb = 2
            if tobool_not:
                __bb = 3
            else:
                __bb = 1
        elif __bb == 3:
            __phi_0 := retval_2
            if __prev_bb == 0:
                __phi_0 = 0
            elif __prev_bb == 2:
                __phi_0 = 0
            elif __prev_bb == 1:
                __phi_0 = -1
            retval_2 = __phi_0
            return retval_2
    return 0

