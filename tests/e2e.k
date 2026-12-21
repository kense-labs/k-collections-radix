import std;
import collections_radix from "..";
fn main() {
    var t = collections_radix::Tree { .. }; var a: collections_radix::Pair[>..] = []; var v: i64 = 0;
    assert(collections_radix::is_empty(t) && collections_radix::len(t) == 0 && !collections_radix::contains(t, "a"));
    assert(collections_radix::prefix_range(t, "", a) == 1);
    let keys = ["中文", "中", "中华", "abc", "ab", "abc\x00", ""];
    for j in keys.len { assert(collections_radix::put(t, keys[j], j) == 0); }
    assert(!collections_radix::is_empty(t) && collections_radix::len(t) == 7);
    assert(collections_radix::contains(t, "中华") && collections_radix::get(t, "中华", v) && v == 2);
    assert(collections_radix::get(t, "", v) && v == 6 && !collections_radix::get(t, "missing", v));
    assert(collections_radix::prefix_range(t, "中", a) == 0 && a.len == 3 && a[0].key[..] == "中" && a[1].key[..] == "中华" && a[2].key[..] == "中文");
    assert(collections_radix::erase(t, "中") == 0 && collections_radix::erase(t, "中华") == 0 && collections_radix::erase(t, "中华") == 1);
    assert(!collections_radix::contains(t, "中华"));
    assert(collections_radix::prefix_range(t, "中", a) == 0 && a.len == 4 && a[3].value == 0);
    var big: u8[256] = [65; 256]; assert(collections_radix::radix_diagnostic(collections_radix::put(t, big[..], 1)) == "key too long" && t.size == 5);
    var b = collections_radix::Tree { .. }; assert(collections_radix::put(b, big[0..255], 9) == 0 && collections_radix::prefix_range(b, "A", a) == 0 && a[4].value == 9 && t.size == 5);
    assert(collections_radix::prefix_range(t, "abc", a) == 0 && a[5].value == 3 && a[6].value == 5);
    assert(collections_radix::put(t, "reuse", 77) == 0);
    collections_radix::clear(b);
    assert(collections_radix::is_empty(b) && collections_radix::len(b) == 0);
    print("E2E OK");
}
