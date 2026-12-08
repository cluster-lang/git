fn llvm_memset_p0_i64(dst: ptr, v: int, n: int, is_v: bool):
    unsafe:
        i := 0
        while i < n:
            ptr_write_u8(ptr_add(dst, i), v)
            i = i + 1

fn llvm_smin_i32(a: int, b: int) -> int:
    if a < b:
        return a
    return b

fn llvm_smax_i32(a: int, b: int) -> int:
    if a > b:
        return a
    return b

import "git_ir_compat"

fn xmalloc(sz: int) -> ptr:
    unsafe:
        return mem_alloc(sz)

fn free(p: ptr):
    unsafe:
        mem_free(p)

// Lifted by CL-IL (cl-il lift) - Package: linear_assignment

g__str := "/tmp/upstream-git-src/linear-assignment.c"
g__str_1 := "negative j: %d"
g__str_2 := "size_t overflow: %lu * %lu"

fn compute_assignment(column_count: int, row_count: int, cost: ptr, column2row: ptr, row2column: ptr):
    cmp: bool := false
    conv: int := 0
    cmp_i: bool := false
    mul_i: int := 0
    conv1: int := 0
    cmp_i680: bool := false
    mul_i681: int := 0
    conv3: int := 0
    mul: int := 0
    conv4: int := 0
    mul5: int := 0
    call8: ptr := null
    cmp12710: bool := false
    v_0: int := 0
    wide_trip_count: int := 0
    indvars_iv778: int := 0
    indvars_iv_next779: int := 0
    v_1: ptr := null
    invariant_gep: ptr := null
    indvars_iv: int := 0
    i1_0711: int := 0
    mul15: int := 0
    v_2: int := 0
    arrayidx: ptr := null
    v_3: int := 0
    v_4: int := 0
    gep: ptr := null
    v_5: int := 0
    cmp20: bool := false
    v_6: int := 0
    spec_select: int := 0
    indvars_iv_next: int := 0
    exitcond_not: bool := false
    i1_0_lcssa: int := 0
    mul24: int := 0
    v_7: int := 0
    v_8: ptr := null
    arrayidx27: ptr := null
    v_9: int := 0
    arrayidx29: ptr := null
    idxprom30: int := 0
    arrayidx31: ptr := null
    v_10: int := 0
    cmp32: bool := false
    v_11: int := 0
    cmp41: bool := false
    sub46: int := 0
    sub46_sink: int := 0
    _sink_ph: int := 0
    _sink: int := 0
    arrayidx51: ptr := null
    cmp9: bool := false
    cmp_i687: bool := false
    call57: ptr := null
    cmp59719_not: bool := false
    v_12: int := 0
    wide_trip_count794: int := 0
    wide_trip_count787: int := 0
    indvars_iv789: int := 0
    free_count_0721: int := 0
    arrayidx63: ptr := null
    v_13: int := 0
    cmp64: bool := false
    inc67: int := 0
    idxprom68: int := 0
    arrayidx69: ptr := null
    v_14: int := 0
    cmp71: bool := false
    sub74: int := 0
    v_15: int := 0
    v_16: ptr := null
    tobool_not: bool := false
    v_17: int := 0
    arrayidx81: ptr := null
    v_18: int := 0
    idxprom85: int := 0
    arrayidx86: ptr := null
    v_19: int := 0
    sub87: int := 0
    v_20: int := 0
    invariant_gep872: ptr := null
    indvars_iv783: int := 0
    min_0717: int := 0
    cmp92_not: bool := false
    gep873: ptr := null
    v_21: int := 0
    arrayidx99: ptr := null
    v_22: int := 0
    sub100: int := 0
    spec_select675: int := 0
    min_1: int := 0
    indvars_iv_next784: int := 0
    exitcond788_not: bool := false
    idxprom115: int := 0
    arrayidx116: ptr := null
    v_23: int := 0
    sub117: int := 0
    free_count_1: int := 0
    indvars_iv_next790: int := 0
    exitcond795_not: bool := false
    free_count_0_lcssa: int := 0
    cmp123: bool := false
    sub125: int := 0
    cond: int := 0
    cmp126: bool := false
    smax: int := 0
    wide_trip_count800: int := 0
    free_count_2738: int := 0
    phase_0737: int := 0
    cmp134733: bool := false
    free_count_3735: int := 0
    k_0734: int := 0
    inc137: int := 0
    idxprom138: int := 0
    arrayidx139: ptr := null
    v_24: int := 0
    mul140: int := 0
    idxprom142: int := 0
    arrayidx143: ptr := null
    v_25: int := 0
    v_26: int := 0
    sub146: int := 0
    v_27: int := 0
    invariant_gep874: ptr := null
    indvars_iv796: int := 0
    u1_0728: int := 0
    j2_0727: int := 0
    j1136_0726: int := 0
    u2_0725: int := 0
    gep875: ptr := null
    v_28: int := 0
    arrayidx156: ptr := null
    v_29: int := 0
    sub157: int := 0
    cmp158: bool := false
    cmp161: bool := false
    sub157_u1_0: int := 0
    v_30: int := 0
    j1136_0_j_2: int := 0
    v_31: int := 0
    j_2_j1136_0: int := 0
    u1_0_sub157: int := 0
    u2_1: int := 0
    j1136_1: int := 0
    j2_1: int := 0
    u1_1: int := 0
    indvars_iv_next797: int := 0
    exitcond801_not: bool := false
    cmp170: bool := false
    spec_select676: int := 0
    spec_select677: int := 0
    idxprom174: int := 0
    arrayidx175: ptr := null
    v_32: int := 0
    cmp176: bool := false
    sub179_neg: int := 0
    arrayidx181: ptr := null
    v_33: int := 0
    sub182: int := 0
    cmp184: bool := false
    idxprom187: int := 0
    arrayidx188: ptr := null
    v_34: int := 0
    j1136_2: int := 0
    i0_0: int := 0
    cmp191: bool := false
    inc201: int := 0
    idxprom202: int := 0
    arrayidx203: ptr := null
    k_1: int := 0
    free_count_4: int := 0
    idxprom206: int := 0
    arrayidx207: ptr := null
    idxprom208: int := 0
    arrayidx209: ptr := null
    cmp134: bool := false
    free_count_3_lcssa: int := 0
    inc211: int := 0
    cmp131: bool := false
    call215: ptr := null
    call218: ptr := null
    call221: ptr := null
    cmp223762: bool := false
    wide_trip_count835: int := 0
    wide_trip_count807: int := 0
    indvars_iv831: int := 0
    arrayidx228: ptr := null
    v_35: int := 0
    mul237: int := 0
    v_36: int := 0
    invariant_gep876: ptr := null
    indvars_iv802: int := 0
    gep877: ptr := null
    v_37: int := 0
    arrayidx242: ptr := null
    v_38: int := 0
    sub243: int := 0
    arrayidx245: ptr := null
    arrayidx247: ptr := null
    arrayidx249: ptr := null
    v_39: int := 0
    indvars_iv_next803: int := 0
    exitcond808_not: bool := false
    v_40: int := 0
    j_4: int := 0
    low_0: int := 0
    up_0: int := 0
    inc253: int := 0
    idxprom254: int := 0
    arrayidx255: ptr := null
    v_41: int := 0
    idxprom256: int := 0
    arrayidx257: ptr := null
    v_42: int := 0
    cmp259741: bool := false
    v_43: int := 0
    v_44: int := 0
    j_5_lcssa: int := 0
    up_1_lcssa: int := 0
    min230_0_lcssa: int := 0
    cmp285748: bool := false
    v_45: int := 0
    indvars_iv809: int := 0
    min230_0744: int := 0
    up_1742: int := 0
    arrayidx263: ptr := null
    v_46: int := 0
    idxprom264: int := 0
    arrayidx265: ptr := null
    v_47: int := 0
    cmp266_not: bool := false
    cmp269: bool := false
    spec_select678: int := 0
    idxprom273: int := 0
    arrayidx274: ptr := null
    v_48: int := 0
    inc277: int := 0
    up_3: int := 0
    min230_2: int := 0
    indvars_iv_next810: int := 0
    lftr_wideiv: int := 0
    exitcond812_not: bool := false
    indvars_iv_next814: int := 0
    lftr_wideiv816: int := 0
    exitcond817_not: bool := false
    v_49: int := 0
    indvars_iv813: int := 0
    arrayidx289: ptr := null
    v_50: int := 0
    idxprom290: int := 0
    arrayidx291: ptr := null
    v_51: int := 0
    cmp292: bool := false
    indvars_iv823: int := 0
    j_6: int := 0
    up_4: int := 0
    indvars_iv_next824: int := 0
    arrayidx303: ptr := null
    v_52: int := 0
    idxprom304: int := 0
    arrayidx305: ptr := null
    v_53: int := 0
    mul306: int := 0
    cmp315_not750: bool := false
    add307: int := 0
    idxprom308: int := 0
    arrayidx309: ptr := null
    v_54: int := 0
    arrayidx311: ptr := null
    v_55: int := 0
    v_56: int := 0
    sub313_neg: int := 0
    v_57: int := 0
    indvars_iv818: int := 0
    up_5751: int := 0
    arrayidx319: ptr := null
    v_58: int := 0
    add321: int := 0
    idxprom322: int := 0
    arrayidx323: ptr := null
    v_59: int := 0
    idxprom324: int := 0
    arrayidx325: ptr := null
    v_60: int := 0
    sub326: int := 0
    sub327: int := 0
    arrayidx329: ptr := null
    v_61: int := 0
    cmp330: bool := false
    arrayidx336: ptr := null
    cmp337: bool := false
    arrayidx341: ptr := null
    v_62: int := 0
    cmp342: bool := false
    idxprom346: int := 0
    arrayidx347: ptr := null
    v_63: int := 0
    inc350: int := 0
    up_6: int := 0
    indvars_iv_next819: int := 0
    lftr_wideiv821: int := 0
    exitcond822_not: bool := false
    up_5_lcssa: int := 0
    cmp315_not_lcssa: bool := false
    j_8: int := 0
    v_64: int := 0
    cmp358_not: bool := false
    j_9: int := 0
    cmp365760: bool := false
    wide_trip_count829: int := 0
    indvars_iv826: int := 0
    arrayidx370: ptr := null
    v_65: int := 0
    idxprom371: int := 0
    arrayidx372: ptr := null
    v_66: int := 0
    sub373: int := 0
    arrayidx375: ptr := null
    v_67: int := 0
    add376: int := 0
    indvars_iv_next827: int := 0
    exitcond830_not: bool := false
    j_10: int := 0
    cmp381: bool := false
    idxprom385: int := 0
    arrayidx386: ptr := null
    v_68: int := 0
    arrayidx388: ptr := null
    idxprom390: int := 0
    arrayidx391: ptr := null
    j_0_copyload: int := 0
    cmp396_not: bool := false
    indvars_iv_next832: int := 0
    exitcond836_not: bool := false
    __bb := 0
    __prev_bb := -1
    while __bb >= 0:
        if __bb == 0:
            cmp = column_count < 2
            __prev_bb = 0
            if cmp:
                __bb = 1
            else:
                __bb = 6
        elif __bb == 1:
            conv = column_count
            cmp_i = column_count < 0
            __prev_bb = 1
            if cmp_i:
                __bb = 2
            else:
                __bb = 3
        elif __bb == 2:
            die(g__str_2, 4, conv)
            __prev_bb = 2
            __bb = 3
        elif __bb == 3:
            mul_i = conv << 2
            llvm_memset_p0_i64(column2row, 0, mul_i, false)
            conv1 = row_count
            cmp_i680 = row_count < 0
            __prev_bb = 3
            if cmp_i680:
                __bb = 4
            else:
                __bb = 5
        elif __bb == 4:
            die(g__str_2, 4, conv1)
            __prev_bb = 4
            __bb = 5
        elif __bb == 5:
            mul_i681 = conv1 << 2
            llvm_memset_p0_i64(row2column, 0, mul_i681, false)
            __prev_bb = 5
            __bb = 81
        elif __bb == 6:
            conv3 = column_count
            mul = conv3 << 2
            llvm_memset_p0_i64(column2row, -1, mul, false)
            conv4 = row_count
            mul5 = conv4 << 2
            llvm_memset_p0_i64(row2column, -1, mul5, false)
            call8 = xmalloc(mul)
            cmp12710 = row_count > 1
            v_0 = column_count
            wide_trip_count = row_count
            __prev_bb = 6
            __bb = 7
        elif __bb == 7:
            __phi_0 := indvars_iv778
            if __prev_bb == 6:
                __phi_0 = v_0
            elif __prev_bb == 15:
                __phi_0 = indvars_iv_next779
            indvars_iv778 = __phi_0
            indvars_iv_next779 = indvars_iv778 + -1
            __prev_bb = 7
            if cmp12710:
                __bb = 8
            else:
                __bb = 10
        elif __bb == 8:
            unsafe:
                v_1 = ptr_add(cost, indvars_iv_next779 * 4)
            unsafe:
                invariant_gep = ptr_add(cost, indvars_iv_next779 * 4)
            __prev_bb = 8
            __bb = 9
        elif __bb == 9:
            __phi_0 := indvars_iv
            if __prev_bb == 8:
                __phi_0 = 1
            elif __prev_bb == 9:
                __phi_0 = indvars_iv_next
            __phi_1 := i1_0711
            if __prev_bb == 8:
                __phi_1 = 0
            elif __prev_bb == 9:
                __phi_1 = spec_select
            indvars_iv = __phi_0
            i1_0711 = __phi_1
            mul15 = i1_0711 * column_count
            v_2 = mul15
            unsafe:
                arrayidx = ptr_add(v_1, v_2 * 4)
            unsafe:
                v_3 = ptr_read_i32(arrayidx)
            v_4 = indvars_iv * v_0
            unsafe:
                gep = ptr_add(invariant_gep, v_4 * 4)
            unsafe:
                v_5 = ptr_read_i32(gep)
            cmp20 = v_3 > v_5
            v_6 = indvars_iv
            if cmp20:
                spec_select = v_6
            else:
                spec_select = i1_0711
            indvars_iv_next = indvars_iv + 1
            exitcond_not = indvars_iv_next == wide_trip_count
            __prev_bb = 9
            if exitcond_not:
                __bb = 10
            else:
                __bb = 9
        elif __bb == 10:
            __phi_0 := i1_0_lcssa
            if __prev_bb == 7:
                __phi_0 = 0
            elif __prev_bb == 9:
                __phi_0 = spec_select
            i1_0_lcssa = __phi_0
            mul24 = i1_0_lcssa * column_count
            v_7 = mul24
            unsafe:
                v_8 = ptr_add(cost, indvars_iv_next779 * 4)
            unsafe:
                arrayidx27 = ptr_add(v_8, v_7 * 4)
            unsafe:
                v_9 = ptr_read_i32(arrayidx27)
            unsafe:
                arrayidx29 = ptr_add(call8, indvars_iv_next779 * 4)
            unsafe:
                ptr_write(arrayidx29, v_9)
            idxprom30 = i1_0_lcssa
            unsafe:
                arrayidx31 = ptr_add(row2column, idxprom30 * 4)
            unsafe:
                v_10 = ptr_read_i32(arrayidx31)
            cmp32 = v_10 == -1
            __prev_bb = 10
            if cmp32:
                __bb = 11
            else:
                __bb = 12
        elif __bb == 11:
            v_11 = indvars_iv_next779
            __prev_bb = 11
            __bb = 14
        elif __bb == 12:
            cmp41 = v_10 > -1
            __prev_bb = 12
            if cmp41:
                __bb = 13
            else:
                __bb = 15
        elif __bb == 13:
            sub46 = -2 - v_10
            __prev_bb = 13
            __bb = 14
        elif __bb == 14:
            __phi_0 := sub46_sink
            if __prev_bb == 13:
                __phi_0 = sub46
            elif __prev_bb == 11:
                __phi_0 = v_11
            __phi_1 := _sink_ph
            if __prev_bb == 13:
                __phi_1 = -1
            elif __prev_bb == 11:
                __phi_1 = i1_0_lcssa
            sub46_sink = __phi_0
            _sink_ph = __phi_1
            unsafe:
                ptr_write(arrayidx31, sub46_sink)
            __prev_bb = 14
            __bb = 15
        elif __bb == 15:
            __phi_0 := _sink
            if __prev_bb == 12:
                __phi_0 = -1
            elif __prev_bb == 14:
                __phi_0 = _sink_ph
            _sink = __phi_0
            unsafe:
                arrayidx51 = ptr_add(column2row, indvars_iv_next779 * 4)
            unsafe:
                ptr_write(arrayidx51, _sink)
            cmp9 = indvars_iv778 > 1
            __prev_bb = 15
            if cmp9:
                __bb = 7
            else:
                __bb = 16
        elif __bb == 16:
            cmp_i687 = row_count < 0
            __prev_bb = 16
            if cmp_i687:
                __bb = 17
            else:
                __bb = 18
        elif __bb == 17:
            die(g__str_2, 4, conv4)
            __prev_bb = 17
            __bb = 18
        elif __bb == 18:
            call57 = xmalloc(mul5)
            cmp59719_not = row_count == 0
            __prev_bb = 18
            if cmp59719_not:
                __bb = 30
            else:
                __bb = 19
        elif __bb == 19:
            v_12 = column_count
            wide_trip_count794 = row_count
            wide_trip_count787 = column_count
            __prev_bb = 19
            __bb = 20
        elif __bb == 20:
            __phi_0 := indvars_iv789
            if __prev_bb == 19:
                __phi_0 = 0
            elif __prev_bb == 29:
                __phi_0 = indvars_iv_next790
            __phi_1 := free_count_0721
            if __prev_bb == 19:
                __phi_1 = 0
            elif __prev_bb == 29:
                __phi_1 = free_count_1
            indvars_iv789 = __phi_0
            free_count_0721 = __phi_1
            unsafe:
                arrayidx63 = ptr_add(row2column, indvars_iv789 * 4)
            unsafe:
                v_13 = ptr_read_i32(arrayidx63)
            cmp64 = v_13 == -1
            __prev_bb = 20
            if cmp64:
                __bb = 21
            else:
                __bb = 22
        elif __bb == 21:
            inc67 = free_count_0721 + 1
            idxprom68 = free_count_0721
            unsafe:
                arrayidx69 = ptr_add(call57, idxprom68 * 4)
            v_14 = indvars_iv789
            unsafe:
                ptr_write(arrayidx69, v_14)
            __prev_bb = 21
            __bb = 29
        elif __bb == 22:
            cmp71 = v_13 < -1
            __prev_bb = 22
            if cmp71:
                __bb = 23
            else:
                __bb = 24
        elif __bb == 23:
            sub74 = -2 - v_13
            unsafe:
                ptr_write(arrayidx63, sub74)
            __prev_bb = 23
            __bb = 29
        elif __bb == 24:
            v_15 = indvars_iv789 * v_12
            unsafe:
                v_16 = ptr_add(cost, v_15 * 4)
            tobool_not = v_13 == 0
            if tobool_not:
                v_17 = 1
            else:
                v_17 = 0
            unsafe:
                arrayidx81 = ptr_add(v_16, v_17 * 4)
            unsafe:
                v_18 = ptr_read_i32(arrayidx81)
            if tobool_not:
                idxprom85 = 1
            else:
                idxprom85 = 0
            unsafe:
                arrayidx86 = ptr_add(call8, idxprom85 * 4)
            unsafe:
                v_19 = ptr_read_i32(arrayidx86)
            sub87 = v_18 - v_19
            v_20 = v_13
            unsafe:
                invariant_gep872 = ptr_add(cost, v_15 * 4)
            __prev_bb = 24
            __bb = 25
        elif __bb == 25:
            __phi_0 := indvars_iv783
            if __prev_bb == 24:
                __phi_0 = 1
            elif __prev_bb == 27:
                __phi_0 = indvars_iv_next784
            __phi_1 := min_0717
            if __prev_bb == 24:
                __phi_1 = sub87
            elif __prev_bb == 27:
                __phi_1 = min_1
            indvars_iv783 = __phi_0
            min_0717 = __phi_1
            cmp92_not = indvars_iv783 == v_20
            __prev_bb = 25
            if cmp92_not:
                __bb = 27
            else:
                __bb = 26
        elif __bb == 26:
            unsafe:
                gep873 = ptr_add(invariant_gep872, indvars_iv783 * 4)
            unsafe:
                v_21 = ptr_read_i32(gep873)
            unsafe:
                arrayidx99 = ptr_add(call8, indvars_iv783 * 4)
            unsafe:
                v_22 = ptr_read_i32(arrayidx99)
            sub100 = v_21 - v_22
            spec_select675 = llvm_smin_i32(min_0717, sub100)
            __prev_bb = 26
            __bb = 27
        elif __bb == 27:
            __phi_0 := min_1
            if __prev_bb == 25:
                __phi_0 = min_0717
            elif __prev_bb == 26:
                __phi_0 = spec_select675
            min_1 = __phi_0
            indvars_iv_next784 = indvars_iv783 + 1
            exitcond788_not = indvars_iv_next784 == wide_trip_count787
            __prev_bb = 27
            if exitcond788_not:
                __bb = 28
            else:
                __bb = 25
        elif __bb == 28:
            idxprom115 = v_13
            unsafe:
                arrayidx116 = ptr_add(call8, idxprom115 * 4)
            unsafe:
                v_23 = ptr_read_i32(arrayidx116)
            sub117 = v_23 - min_1
            unsafe:
                ptr_write(arrayidx116, sub117)
            __prev_bb = 28
            __bb = 29
        elif __bb == 29:
            __phi_0 := free_count_1
            if __prev_bb == 21:
                __phi_0 = inc67
            elif __prev_bb == 23:
                __phi_0 = free_count_0721
            elif __prev_bb == 28:
                __phi_0 = free_count_0721
            free_count_1 = __phi_0
            indvars_iv_next790 = indvars_iv789 + 1
            exitcond795_not = indvars_iv_next790 == wide_trip_count794
            __prev_bb = 29
            if exitcond795_not:
                __bb = 30
            else:
                __bb = 20
        elif __bb == 30:
            __phi_0 := free_count_0_lcssa
            if __prev_bb == 18:
                __phi_0 = 0
            elif __prev_bb == 29:
                __phi_0 = free_count_1
            free_count_0_lcssa = __phi_0
            cmp123 = column_count < row_count
            sub125 = row_count - column_count
            if cmp123:
                cond = sub125
            else:
                cond = 0
            cmp126 = free_count_0_lcssa == cond
            __prev_bb = 30
            if cmp126:
                __bb = 32
            else:
                __bb = 31
        elif __bb == 31:
            smax = llvm_smax_i32(column_count, 2)
            wide_trip_count800 = smax
            __prev_bb = 31
            __bb = 33
        elif __bb == 32:
            free(call8)
            free(call57)
            __prev_bb = 32
            __bb = 81
        elif __bb == 33:
            __phi_0 := free_count_2738
            if __prev_bb == 31:
                __phi_0 = free_count_0_lcssa
            elif __prev_bb == 47:
                __phi_0 = free_count_3_lcssa
            __phi_1 := phase_0737
            if __prev_bb == 31:
                __phi_1 = 0
            elif __prev_bb == 47:
                __phi_1 = inc211
            free_count_2738 = __phi_0
            phase_0737 = __phi_1
            cmp134733 = free_count_2738 > 0
            __prev_bb = 33
            if cmp134733:
                __bb = 34
            else:
                __bb = 47
        elif __bb == 34:
            __phi_0 := free_count_3735
            if __prev_bb == 46:
                __phi_0 = free_count_4
            elif __prev_bb == 33:
                __phi_0 = 0
            __phi_1 := k_0734
            if __prev_bb == 46:
                __phi_1 = k_1
            elif __prev_bb == 33:
                __phi_1 = 0
            free_count_3735 = __phi_0
            k_0734 = __phi_1
            inc137 = k_0734 + 1
            idxprom138 = k_0734
            unsafe:
                arrayidx139 = ptr_add(call57, idxprom138 * 4)
            unsafe:
                v_24 = ptr_read_i32(arrayidx139)
            mul140 = v_24 * column_count
            idxprom142 = mul140
            unsafe:
                arrayidx143 = ptr_add(cost, idxprom142 * 4)
            unsafe:
                v_25 = ptr_read_i32(arrayidx143)
            unsafe:
                v_26 = ptr_read_i32(call8)
            sub146 = v_25 - v_26
            v_27 = mul140
            unsafe:
                invariant_gep874 = ptr_add(cost, v_27 * 4)
            __prev_bb = 34
            __bb = 35
        elif __bb == 35:
            __phi_0 := indvars_iv796
            if __prev_bb == 34:
                __phi_0 = 1
            elif __prev_bb == 37:
                __phi_0 = indvars_iv_next797
            __phi_1 := u1_0728
            if __prev_bb == 34:
                __phi_1 = sub146
            elif __prev_bb == 37:
                __phi_1 = u1_1
            __phi_2 := j2_0727
            if __prev_bb == 34:
                __phi_2 = -1
            elif __prev_bb == 37:
                __phi_2 = j2_1
            __phi_3 := j1136_0726
            if __prev_bb == 34:
                __phi_3 = 0
            elif __prev_bb == 37:
                __phi_3 = j1136_1
            __phi_4 := u2_0725
            if __prev_bb == 34:
                __phi_4 = 2147483647
            elif __prev_bb == 37:
                __phi_4 = u2_1
            indvars_iv796 = __phi_0
            u1_0728 = __phi_1
            j2_0727 = __phi_2
            j1136_0726 = __phi_3
            u2_0725 = __phi_4
            unsafe:
                gep875 = ptr_add(invariant_gep874, indvars_iv796 * 4)
            unsafe:
                v_28 = ptr_read_i32(gep875)
            unsafe:
                arrayidx156 = ptr_add(call8, indvars_iv796 * 4)
            unsafe:
                v_29 = ptr_read_i32(arrayidx156)
            sub157 = v_28 - v_29
            cmp158 = u2_0725 > sub157
            __prev_bb = 35
            if cmp158:
                __bb = 36
            else:
                __bb = 37
        elif __bb == 36:
            cmp161 = u1_0728 < sub157
            sub157_u1_0 = llvm_smax_i32(u1_0728, sub157)
            v_30 = indvars_iv796
            if cmp161:
                j1136_0_j_2 = j1136_0726
            else:
                j1136_0_j_2 = v_30
            v_31 = indvars_iv796
            if cmp161:
                j_2_j1136_0 = v_31
            else:
                j_2_j1136_0 = j1136_0726
            u1_0_sub157 = llvm_smin_i32(u1_0728, sub157)
            __prev_bb = 36
            __bb = 37
        elif __bb == 37:
            __phi_0 := u2_1
            if __prev_bb == 36:
                __phi_0 = sub157_u1_0
            elif __prev_bb == 35:
                __phi_0 = u2_0725
            __phi_1 := j1136_1
            if __prev_bb == 36:
                __phi_1 = j1136_0_j_2
            elif __prev_bb == 35:
                __phi_1 = j1136_0726
            __phi_2 := j2_1
            if __prev_bb == 36:
                __phi_2 = j_2_j1136_0
            elif __prev_bb == 35:
                __phi_2 = j2_0727
            __phi_3 := u1_1
            if __prev_bb == 36:
                __phi_3 = u1_0_sub157
            elif __prev_bb == 35:
                __phi_3 = u1_0728
            u2_1 = __phi_0
            j1136_1 = __phi_1
            j2_1 = __phi_2
            u1_1 = __phi_3
            indvars_iv_next797 = indvars_iv796 + 1
            exitcond801_not = indvars_iv_next797 == wide_trip_count800
            __prev_bb = 37
            if exitcond801_not:
                __bb = 38
            else:
                __bb = 35
        elif __bb == 38:
            cmp170 = j2_1 < 0
            if cmp170:
                spec_select676 = u1_1
            else:
                spec_select676 = u2_1
            if cmp170:
                spec_select677 = j1136_1
            else:
                spec_select677 = j2_1
            idxprom174 = j1136_1
            unsafe:
                arrayidx175 = ptr_add(column2row, idxprom174 * 4)
            unsafe:
                v_32 = ptr_read_i32(arrayidx175)
            cmp176 = u1_1 < spec_select676
            __prev_bb = 38
            if cmp176:
                __bb = 39
            else:
                __bb = 40
        elif __bb == 39:
            sub179_neg = u1_1 - spec_select676
            unsafe:
                arrayidx181 = ptr_add(call8, idxprom174 * 4)
            unsafe:
                v_33 = ptr_read_i32(arrayidx181)
            sub182 = sub179_neg + v_33
            unsafe:
                ptr_write(arrayidx181, sub182)
            __prev_bb = 39
            __bb = 42
        elif __bb == 40:
            cmp184 = v_32 > -1
            __prev_bb = 40
            if cmp184:
                __bb = 41
            else:
                __bb = 42
        elif __bb == 41:
            idxprom187 = spec_select677
            unsafe:
                arrayidx188 = ptr_add(column2row, idxprom187 * 4)
            unsafe:
                v_34 = ptr_read_i32(arrayidx188)
            __prev_bb = 41
            __bb = 42
        elif __bb == 42:
            __phi_0 := j1136_2
            if __prev_bb == 39:
                __phi_0 = j1136_1
            elif __prev_bb == 41:
                __phi_0 = spec_select677
            elif __prev_bb == 40:
                __phi_0 = j1136_1
            __phi_1 := i0_0
            if __prev_bb == 39:
                __phi_1 = v_32
            elif __prev_bb == 41:
                __phi_1 = v_34
            elif __prev_bb == 40:
                __phi_1 = v_32
            j1136_2 = __phi_0
            i0_0 = __phi_1
            cmp191 = i0_0 > -1
            __prev_bb = 42
            if cmp191:
                __bb = 43
            else:
                __bb = 46
        elif __bb == 43:
            __prev_bb = 43
            if cmp176:
                __bb = 44
            else:
                __bb = 45
        elif __bb == 44:
            unsafe:
                ptr_write(arrayidx139, i0_0)
            __prev_bb = 44
            __bb = 46
        elif __bb == 45:
            inc201 = free_count_3735 + 1
            idxprom202 = free_count_3735
            unsafe:
                arrayidx203 = ptr_add(call57, idxprom202 * 4)
            unsafe:
                ptr_write(arrayidx203, i0_0)
            __prev_bb = 45
            __bb = 46
        elif __bb == 46:
            __phi_0 := k_1
            if __prev_bb == 44:
                __phi_0 = k_0734
            elif __prev_bb == 45:
                __phi_0 = inc137
            elif __prev_bb == 42:
                __phi_0 = inc137
            __phi_1 := free_count_4
            if __prev_bb == 44:
                __phi_1 = free_count_3735
            elif __prev_bb == 45:
                __phi_1 = inc201
            elif __prev_bb == 42:
                __phi_1 = free_count_3735
            k_1 = __phi_0
            free_count_4 = __phi_1
            idxprom206 = v_24
            unsafe:
                arrayidx207 = ptr_add(row2column, idxprom206 * 4)
            unsafe:
                ptr_write(arrayidx207, j1136_2)
            idxprom208 = j1136_2
            unsafe:
                arrayidx209 = ptr_add(column2row, idxprom208 * 4)
            unsafe:
                ptr_write(arrayidx209, v_24)
            cmp134 = k_1 < free_count_2738
            __prev_bb = 46
            if cmp134:
                __bb = 34
            else:
                __bb = 47
        elif __bb == 47:
            __phi_0 := free_count_3_lcssa
            if __prev_bb == 33:
                __phi_0 = 0
            elif __prev_bb == 46:
                __phi_0 = free_count_4
            free_count_3_lcssa = __phi_0
            inc211 = phase_0737 + 1
            cmp131 = phase_0737 == 0
            __prev_bb = 47
            if cmp131:
                __bb = 33
            else:
                __bb = 48
        elif __bb == 48:
            call215 = xmalloc(mul)
            call218 = xmalloc(mul)
            call221 = xmalloc(mul)
            cmp223762 = free_count_3_lcssa > 0
            __prev_bb = 48
            if cmp223762:
                __bb = 49
            else:
                __bb = 80
        elif __bb == 49:
            wide_trip_count835 = free_count_3_lcssa
            wide_trip_count807 = column_count
            __prev_bb = 49
            __bb = 50
        elif __bb == 50:
            __phi_0 := indvars_iv831
            if __prev_bb == 49:
                __phi_0 = 0
            elif __prev_bb == 79:
                __phi_0 = indvars_iv_next832
            indvars_iv831 = __phi_0
            unsafe:
                arrayidx228 = ptr_add(call57, indvars_iv831 * 4)
            unsafe:
                v_35 = ptr_read_i32(arrayidx228)
            mul237 = v_35 * column_count
            v_36 = mul237
            unsafe:
                invariant_gep876 = ptr_add(cost, v_36 * 4)
            __prev_bb = 50
            __bb = 51
        elif __bb == 51:
            __phi_0 := indvars_iv802
            if __prev_bb == 50:
                __phi_0 = 0
            elif __prev_bb == 51:
                __phi_0 = indvars_iv_next803
            indvars_iv802 = __phi_0
            unsafe:
                gep877 = ptr_add(invariant_gep876, indvars_iv802 * 4)
            unsafe:
                v_37 = ptr_read_i32(gep877)
            unsafe:
                arrayidx242 = ptr_add(call8, indvars_iv802 * 4)
            unsafe:
                v_38 = ptr_read_i32(arrayidx242)
            sub243 = v_37 - v_38
            unsafe:
                arrayidx245 = ptr_add(call215, indvars_iv802 * 4)
            unsafe:
                ptr_write(arrayidx245, sub243)
            unsafe:
                arrayidx247 = ptr_add(call218, indvars_iv802 * 4)
            unsafe:
                ptr_write(arrayidx247, v_35)
            unsafe:
                arrayidx249 = ptr_add(call221, indvars_iv802 * 4)
            v_39 = indvars_iv802
            unsafe:
                ptr_write(arrayidx249, v_39)
            indvars_iv_next803 = indvars_iv802 + 1
            exitcond808_not = indvars_iv_next803 == wide_trip_count807
            __prev_bb = 51
            if exitcond808_not:
                __bb = 53
            else:
                __bb = 51
        elif __bb == 52:
            v_40 = indvars_iv_next824
            __prev_bb = 52
            __bb = 53
        elif __bb == 53:
            __phi_0 := j_4
            if __prev_bb == 52:
                __phi_0 = j_8
            elif __prev_bb == 51:
                __phi_0 = -1
            __phi_1 := low_0
            if __prev_bb == 52:
                __phi_1 = v_40
            elif __prev_bb == 51:
                __phi_1 = 0
            __phi_2 := up_0
            if __prev_bb == 52:
                __phi_2 = up_5_lcssa
            elif __prev_bb == 51:
                __phi_2 = 0
            j_4 = __phi_0
            low_0 = __phi_1
            up_0 = __phi_2
            inc253 = up_0 + 1
            idxprom254 = up_0
            unsafe:
                arrayidx255 = ptr_add(call221, idxprom254 * 4)
            unsafe:
                v_41 = ptr_read_i32(arrayidx255)
            idxprom256 = v_41
            unsafe:
                arrayidx257 = ptr_add(call215, idxprom256 * 4)
            unsafe:
                v_42 = ptr_read_i32(arrayidx257)
            cmp259741 = inc253 < column_count
            __prev_bb = 53
            if cmp259741:
                __bb = 54
            else:
                __bb = 55
        elif __bb == 54:
            v_43 = up_0
            v_44 = v_43 + 1
            __prev_bb = 54
            __bb = 57
        elif __bb == 55:
            __phi_0 := j_5_lcssa
            if __prev_bb == 53:
                __phi_0 = j_4
            elif __prev_bb == 59:
                __phi_0 = v_46
            __phi_1 := up_1_lcssa
            if __prev_bb == 53:
                __phi_1 = inc253
            elif __prev_bb == 59:
                __phi_1 = up_3
            __phi_2 := min230_0_lcssa
            if __prev_bb == 53:
                __phi_2 = v_42
            elif __prev_bb == 59:
                __phi_2 = min230_2
            j_5_lcssa = __phi_0
            up_1_lcssa = __phi_1
            min230_0_lcssa = __phi_2
            cmp285748 = low_0 < up_1_lcssa
            __prev_bb = 55
            if cmp285748:
                __bb = 56
            else:
                __bb = 61
        elif __bb == 56:
            v_45 = low_0
            __prev_bb = 56
            __bb = 62
        elif __bb == 57:
            __phi_0 := indvars_iv809
            if __prev_bb == 54:
                __phi_0 = v_44
            elif __prev_bb == 59:
                __phi_0 = indvars_iv_next810
            __phi_1 := min230_0744
            if __prev_bb == 54:
                __phi_1 = v_42
            elif __prev_bb == 59:
                __phi_1 = min230_2
            __phi_2 := up_1742
            if __prev_bb == 54:
                __phi_2 = inc253
            elif __prev_bb == 59:
                __phi_2 = up_3
            indvars_iv809 = __phi_0
            min230_0744 = __phi_1
            up_1742 = __phi_2
            unsafe:
                arrayidx263 = ptr_add(call221, indvars_iv809 * 4)
            unsafe:
                v_46 = ptr_read_i32(arrayidx263)
            idxprom264 = v_46
            unsafe:
                arrayidx265 = ptr_add(call215, idxprom264 * 4)
            unsafe:
                v_47 = ptr_read_i32(arrayidx265)
            cmp266_not = v_47 > min230_0744
            __prev_bb = 57
            if cmp266_not:
                __bb = 59
            else:
                __bb = 58
        elif __bb == 58:
            cmp269 = v_47 < min230_0744
            if cmp269:
                spec_select678 = low_0
            else:
                spec_select678 = up_1742
            idxprom273 = spec_select678
            unsafe:
                arrayidx274 = ptr_add(call221, idxprom273 * 4)
            unsafe:
                v_48 = ptr_read_i32(arrayidx274)
            unsafe:
                ptr_write(arrayidx263, v_48)
            inc277 = spec_select678 + 1
            unsafe:
                ptr_write(arrayidx274, v_46)
            __prev_bb = 58
            __bb = 59
        elif __bb == 59:
            __phi_0 := up_3
            if __prev_bb == 58:
                __phi_0 = inc277
            elif __prev_bb == 57:
                __phi_0 = up_1742
            __phi_1 := min230_2
            if __prev_bb == 58:
                __phi_1 = v_47
            elif __prev_bb == 57:
                __phi_1 = min230_0744
            up_3 = __phi_0
            min230_2 = __phi_1
            indvars_iv_next810 = indvars_iv809 + 1
            lftr_wideiv = indvars_iv_next810
            exitcond812_not = column_count == lftr_wideiv
            __prev_bb = 59
            if exitcond812_not:
                __bb = 55
            else:
                __bb = 57
        elif __bb == 60:
            indvars_iv_next814 = indvars_iv813 + 1
            lftr_wideiv816 = indvars_iv_next814
            exitcond817_not = up_1_lcssa == lftr_wideiv816
            __prev_bb = 60
            if exitcond817_not:
                __bb = 61
            else:
                __bb = 62
        elif __bb == 61:
            v_49 = low_0
            __prev_bb = 61
            __bb = 63
        elif __bb == 62:
            __phi_0 := indvars_iv813
            if __prev_bb == 56:
                __phi_0 = v_45
            elif __prev_bb == 60:
                __phi_0 = indvars_iv_next814
            indvars_iv813 = __phi_0
            unsafe:
                arrayidx289 = ptr_add(call221, indvars_iv813 * 4)
            unsafe:
                v_50 = ptr_read_i32(arrayidx289)
            idxprom290 = v_50
            unsafe:
                arrayidx291 = ptr_add(column2row, idxprom290 * 4)
            unsafe:
                v_51 = ptr_read_i32(arrayidx291)
            cmp292 = v_51 == -1
            __prev_bb = 62
            if cmp292:
                __bb = 72
            else:
                __bb = 60
        elif __bb == 63:
            __phi_0 := indvars_iv823
            if __prev_bb == 61:
                __phi_0 = v_49
            elif __prev_bb == 71:
                __phi_0 = indvars_iv_next824
            __phi_1 := j_6
            if __prev_bb == 61:
                __phi_1 = j_5_lcssa
            elif __prev_bb == 71:
                __phi_1 = j_8
            __phi_2 := up_4
            if __prev_bb == 61:
                __phi_2 = up_1_lcssa
            elif __prev_bb == 71:
                __phi_2 = up_5_lcssa
            indvars_iv823 = __phi_0
            j_6 = __phi_1
            up_4 = __phi_2
            indvars_iv_next824 = indvars_iv823 + 1
            unsafe:
                arrayidx303 = ptr_add(call221, indvars_iv823 * 4)
            unsafe:
                v_52 = ptr_read_i32(arrayidx303)
            idxprom304 = v_52
            unsafe:
                arrayidx305 = ptr_add(column2row, idxprom304 * 4)
            unsafe:
                v_53 = ptr_read_i32(arrayidx305)
            mul306 = v_53 * column_count
            cmp315_not750 = up_4 < column_count
            __prev_bb = 63
            if cmp315_not750:
                __bb = 64
            else:
                __bb = 70
        elif __bb == 64:
            add307 = mul306 + v_52
            idxprom308 = add307
            unsafe:
                arrayidx309 = ptr_add(cost, idxprom308 * 4)
            unsafe:
                v_54 = ptr_read_i32(arrayidx309)
            unsafe:
                arrayidx311 = ptr_add(call8, idxprom304 * 4)
            unsafe:
                v_55 = ptr_read_i32(arrayidx311)
            v_56 = min230_0_lcssa - v_54
            sub313_neg = v_56 + v_55
            v_57 = up_4
            __prev_bb = 64
            __bb = 65
        elif __bb == 65:
            __phi_0 := indvars_iv818
            if __prev_bb == 64:
                __phi_0 = v_57
            elif __prev_bb == 69:
                __phi_0 = indvars_iv_next819
            __phi_1 := up_5751
            if __prev_bb == 64:
                __phi_1 = up_4
            elif __prev_bb == 69:
                __phi_1 = up_6
            indvars_iv818 = __phi_0
            up_5751 = __phi_1
            unsafe:
                arrayidx319 = ptr_add(call221, indvars_iv818 * 4)
            unsafe:
                v_58 = ptr_read_i32(arrayidx319)
            add321 = v_58 + mul306
            idxprom322 = add321
            unsafe:
                arrayidx323 = ptr_add(cost, idxprom322 * 4)
            unsafe:
                v_59 = ptr_read_i32(arrayidx323)
            idxprom324 = v_58
            unsafe:
                arrayidx325 = ptr_add(call8, idxprom324 * 4)
            unsafe:
                v_60 = ptr_read_i32(arrayidx325)
            sub326 = v_59 - v_60
            sub327 = sub313_neg + sub326
            unsafe:
                arrayidx329 = ptr_add(call215, idxprom324 * 4)
            unsafe:
                v_61 = ptr_read_i32(arrayidx329)
            cmp330 = sub327 < v_61
            __prev_bb = 65
            if cmp330:
                __bb = 66
            else:
                __bb = 69
        elif __bb == 66:
            unsafe:
                ptr_write(arrayidx329, sub327)
            unsafe:
                arrayidx336 = ptr_add(call218, idxprom324 * 4)
            unsafe:
                ptr_write(arrayidx336, v_53)
            cmp337 = sub327 == min230_0_lcssa
            __prev_bb = 66
            if cmp337:
                __bb = 67
            else:
                __bb = 69
        elif __bb == 67:
            unsafe:
                arrayidx341 = ptr_add(column2row, idxprom324 * 4)
            unsafe:
                v_62 = ptr_read_i32(arrayidx341)
            cmp342 = v_62 == -1
            __prev_bb = 67
            if cmp342:
                __bb = 70
            else:
                __bb = 68
        elif __bb == 68:
            idxprom346 = up_5751
            unsafe:
                arrayidx347 = ptr_add(call221, idxprom346 * 4)
            unsafe:
                v_63 = ptr_read_i32(arrayidx347)
            unsafe:
                ptr_write(arrayidx319, v_63)
            inc350 = up_5751 + 1
            unsafe:
                ptr_write(arrayidx347, v_58)
            __prev_bb = 68
            __bb = 69
        elif __bb == 69:
            __phi_0 := up_6
            if __prev_bb == 68:
                __phi_0 = inc350
            elif __prev_bb == 66:
                __phi_0 = up_5751
            elif __prev_bb == 65:
                __phi_0 = up_5751
            up_6 = __phi_0
            indvars_iv_next819 = indvars_iv818 + 1
            lftr_wideiv821 = indvars_iv_next819
            exitcond822_not = column_count == lftr_wideiv821
            __prev_bb = 69
            if exitcond822_not:
                __bb = 70
            else:
                __bb = 65
        elif __bb == 70:
            __phi_0 := up_5_lcssa
            if __prev_bb == 63:
                __phi_0 = up_4
            elif __prev_bb == 67:
                __phi_0 = up_5751
            elif __prev_bb == 69:
                __phi_0 = up_6
            __phi_1 := cmp315_not_lcssa
            if __prev_bb == 63:
                __phi_1 = false
            elif __prev_bb == 67:
                __phi_1 = true
            elif __prev_bb == 69:
                __phi_1 = false
            __phi_2 := j_8
            if __prev_bb == 63:
                __phi_2 = j_6
            elif __prev_bb == 69:
                __phi_2 = v_58
            elif __prev_bb == 67:
                __phi_2 = v_58
            up_5_lcssa = __phi_0
            cmp315_not_lcssa = __phi_1
            j_8 = __phi_2
            __prev_bb = 70
            if cmp315_not_lcssa:
                __bb = 72
            else:
                __bb = 71
        elif __bb == 71:
            v_64 = indvars_iv_next824
            cmp358_not = up_5_lcssa == v_64
            __prev_bb = 71
            if cmp358_not:
                __bb = 52
            else:
                __bb = 63
        elif __bb == 72:
            __phi_0 := j_9
            if __prev_bb == 70:
                __phi_0 = j_8
            elif __prev_bb == 62:
                __phi_0 = j_5_lcssa
            j_9 = __phi_0
            cmp365760 = low_0 > 0
            __prev_bb = 72
            if cmp365760:
                __bb = 73
            else:
                __bb = 75
        elif __bb == 73:
            wide_trip_count829 = low_0
            __prev_bb = 73
            __bb = 74
        elif __bb == 74:
            __phi_0 := indvars_iv826
            if __prev_bb == 73:
                __phi_0 = 0
            elif __prev_bb == 74:
                __phi_0 = indvars_iv_next827
            indvars_iv826 = __phi_0
            unsafe:
                arrayidx370 = ptr_add(call221, indvars_iv826 * 4)
            unsafe:
                v_65 = ptr_read_i32(arrayidx370)
            idxprom371 = v_65
            unsafe:
                arrayidx372 = ptr_add(call215, idxprom371 * 4)
            unsafe:
                v_66 = ptr_read_i32(arrayidx372)
            sub373 = v_66 - min230_0_lcssa
            unsafe:
                arrayidx375 = ptr_add(call8, idxprom371 * 4)
            unsafe:
                v_67 = ptr_read_i32(arrayidx375)
            add376 = sub373 + v_67
            unsafe:
                ptr_write(arrayidx375, add376)
            indvars_iv_next827 = indvars_iv826 + 1
            exitcond830_not = indvars_iv_next827 == wide_trip_count829
            __prev_bb = 74
            if exitcond830_not:
                __bb = 75
            else:
                __bb = 74
        elif __bb == 75:
            __prev_bb = 75
            __bb = 76
        elif __bb == 76:
            __phi_0 := j_10
            if __prev_bb == 78:
                __phi_0 = j_0_copyload
            elif __prev_bb == 75:
                __phi_0 = j_9
            j_10 = __phi_0
            cmp381 = j_10 < 0
            __prev_bb = 76
            if cmp381:
                __bb = 77
            else:
                __bb = 78
        elif __bb == 77:
            BUG_fl(g__str, 195, g__str_1, j_10)
            __prev_bb = 77
            __bb = 78
        elif __bb == 78:
            idxprom385 = j_10
            unsafe:
                arrayidx386 = ptr_add(call218, idxprom385 * 4)
            unsafe:
                v_68 = ptr_read_i32(arrayidx386)
            unsafe:
                arrayidx388 = ptr_add(column2row, idxprom385 * 4)
            unsafe:
                ptr_write(arrayidx388, v_68)
            idxprom390 = v_68
            unsafe:
                arrayidx391 = ptr_add(row2column, idxprom390 * 4)
            unsafe:
                j_0_copyload = ptr_read_i32(arrayidx391)
            unsafe:
                ptr_write(arrayidx391, j_10)
            cmp396_not = v_35 == v_68
            __prev_bb = 78
            if cmp396_not:
                __bb = 79
            else:
                __bb = 76
        elif __bb == 79:
            indvars_iv_next832 = indvars_iv831 + 1
            exitcond836_not = indvars_iv_next832 == wide_trip_count835
            __prev_bb = 79
            if exitcond836_not:
                __bb = 80
            else:
                __bb = 50
        elif __bb == 80:
            free(call221)
            free(call218)
            free(call215)
            free(call8)
            free(call57)
            __prev_bb = 80
            __bb = 81
        elif __bb == 81:
            return
    return

