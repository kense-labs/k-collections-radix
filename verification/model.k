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
        var n = 0; var live = 0;
        for i in 6 { if ((mask >> i) & 1) == 1 {
            live += 1; if keys[i].len >= q.len && keys[i][0..q.len] == q {
                if n >= out.len || out[n].key[..] != keys[i] || out[n].value != (if i == 2 { 10 } else { i }) { ok = false; } n += 1;
            }
        } }
        law(k, n > 0, rc == 0, ok && n == out.len && live == t.size); k += 1;
    } }
}
