import std;
import collections_radix from "..";
fn law(index: i64, expected: bool, actual: bool, post: bool) {
    print(index, " ", if expected { 1 } else { 0 }, " ", if actual { 1 } else { 0 }, " ", if post { 1 } else { 0 });
}
fn main() {
    let keys = ["", "a", "ab", "abc", "abd", "b"]; let queries = ["", "a", "ab", "abc", "ac", "b", "c"];
    var k = 0; for mask in 64 { for q in queries {
        var t = collections_radix::Tree { .. }; var ok = true;
        for j in 6 { let i = 5 - j; collections_radix::put(t, keys[i], i); }
        if collections_radix::put(t, "ab", 10) != 2 { ok = false; }
        for j in 6 { if ((mask >> j) & 1) == 0 { if collections_radix::erase(t, keys[j]) != 0 || collections_radix::erase(t, keys[j]) != 1 { ok = false; } } }
        var out: collections_radix::Pair[>..] = []; let rc = collections_radix::prefix_range(t, q, out);
        var n = 0; var live = 0; var gv: i64 = 0;
        for i in 6 {
            let present = ((mask >> i) & 1) == 1;
            if collections_radix::contains(t, keys[i]) != present { ok = false; }
            if present {
                live += 1;
                let exp_v = if i == 2 { 10 } else { i };
                if !collections_radix::get(t, keys[i], gv) || gv != exp_v { ok = false; }
                if keys[i].len >= q.len && keys[i][0..q.len] == q {
                    if n >= out.len || out[n].key[..] != keys[i] || out[n].value != exp_v { ok = false; } n += 1;
                }
            }
        }
        let sz_ok = n == out.len && live == collections_radix::len(t) && collections_radix::is_empty(t) == (live == 0);
        collections_radix::clear(t);
        law(k, n > 0, rc == 0, ok && sz_ok && collections_radix::is_empty(t)); k += 1;
    } }
}
