// Unified line-level diff engine (LCS dynamic programming)

import "strbuf"

fn xdiff_unified(label_a: string, txt_a: string, label_b: string, txt_b: string) -> string:
    if txt_a == txt_b:
        return ""
    a := sb_split_lines(txt_a)
    b := sb_split_lines(txt_b)
    m := list_size(a)
    n := list_size(b)
    cols := n + 1
    dp := vector[int]()
    total := (m + 1) * cols
    k := 0
    while k < total:
        dp.push(0)
        k = k + 1

    i := m - 1
    while i >= 0:
        j := n - 1
        while j >= 0:
            if a[i] == b[j]:
                dp[(i * cols + j)] = 1 + dp[(i + 1) * cols + (j + 1)]
            else:
                d1 := dp[(i + 1) * cols + j]
                d2 := dp[i * cols + (j + 1)]
                if d1 >= d2:
                    dp[(i * cols + j)] = d1
                else:
                    dp[(i * cols + j)] = d2
            j = j - 1
        i = i - 1

    out := "--- a/" + label_a + "\n+++ b/" + label_b + "\n@@ -1," + to_text(m) + " +1," + to_text(n) + " @@\n"
    x := 0
    y := 0
    while x < m or y < n:
        if x < m and y < n and a[x] == b[y]:
            out = out + " " + a[x] + "\n"
            x = x + 1
            y = y + 1
        elif x < m and (y == n or dp[(x + 1) * cols + y] >= dp[x * cols + (y + 1)]):
            out = out + "-" + a[x] + "\n"
            x = x + 1
        else:
            out = out + "+" + b[y] + "\n"
            y = y + 1
    return out
