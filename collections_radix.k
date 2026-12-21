namespace collections_radix;
import std;
// Compressed byte trie. Store each node's full prefix and keep siblings ordered by first differing byte.
struct Pair { key: u8[..255] = "", value: i64 = 0 }
struct Node { item: Pair = Pair { .. }, live: bool = false, child: i64 = -1, next: i64 = -1 }
struct Tree { size: i64 = 0, free: i64 = -1, nodes: Node[>..] = [] }
inline fn radix_diagnostic(rc: i64) -> const u8[:] { if rc == 0 { return "ok"; } if rc == 1 { return "not found"; } if rc == 2 { return "updated"; } return "key too long"; }
inline fn alloc(t: Tree&, key: const u8[:], value: i64, next: i64) -> i64 {
    let node = Node { item: Pair { key: key, value: value }, live: true, next: next, .. };
    let id = t.free; if id < 0 || id >= t.nodes.len { t.nodes.push(node); return t.nodes.len - 1; }
    t.free = t.nodes[id].next; t.nodes[id] = node; return id;
}
inline fn release(t: Tree&, id: i64) { if id >= 0 && id < t.nodes.len { t.nodes[id] = Node { next: t.free, .. }; t.free = id; } }
inline fn attach(t: Tree&, parent: i64, prev: i64, id: i64) {
    if prev < 0 { if parent >= 0 && parent < t.nodes.len { t.nodes[parent].child = id; } }
    else if prev < t.nodes.len { t.nodes[prev].next = id; }
}
inline fn common(a: const u8[:], b: const u8[:]) -> i64 {
    let lim = if a.len < b.len { a.len } else { b.len };
    var n = 0; while n < lim && a[n] == b[n] { n += 1; } return n;
}
inline fn put(t: Tree&, key: const u8[:], value: i64) -> i64 {
    if key.len > 255 { return 3; } if t.nodes.len == 0 { t.nodes.push(Node { .. }); }
    var parent = 0;
    loop {
        if parent < 0 || parent >= t.nodes.len { return 3; }
        let n = t.nodes[parent].item.key.len;
        if n == key.len {
            let update = t.nodes[parent].live; t.nodes[parent].live = true; t.nodes[parent].item.value = value;
            if update { return 2; } t.size += 1; return 0;
        }
        let kb = if n >= 0 && n < key.len { key[n] } else { 0 };
        var prev = -1; var id = t.nodes[parent].child;
        while id >= 0 && id < t.nodes.len && n >= 0 && n < t.nodes[id].item.key.len && t.nodes[id].item.key[n] < kb { prev = id; id = t.nodes[id].next; }
        if id < 0 || id >= t.nodes.len || n < 0 || n >= t.nodes[id].item.key.len || t.nodes[id].item.key[n] != kb {
            let fresh = alloc(t, key, value, id); attach(t, parent, prev, fresh); t.size += 1; return 0;
        }
        let matched = common(t.nodes[id].item.key[..], key);
        if matched == t.nodes[id].item.key.len { parent = id; continue; }
        let next = t.nodes[id].next;
        let sub = if matched >= 0 && matched <= key.len { key[0..matched] } else { key[0..0] };
        let branch = alloc(t, sub, 0, next);
        if branch >= 0 && branch < t.nodes.len && id < t.nodes.len {
            t.nodes[branch].live = false; t.nodes[branch].child = id; t.nodes[id].next = -1;
        }
        attach(t, parent, prev, branch); parent = branch;
    }
}
recursive fn collect(t: Tree&, id: i64, out: Pair[>..]&) {
    if id < 0 || id >= t.nodes.len { return; }
    if t.nodes[id].live { out.push(t.nodes[id].item); }
    var child = t.nodes[id].child;
    while child >= 0 && child < t.nodes.len { collect(t, child, out); child = t.nodes[child].next; }
}
inline fn prefix_range(t: Tree&, prefix: const u8[:], out: Pair[>..]&) -> i64 {
    if prefix.len > 255 { return 3; } if t.size == 0 { return 1; }
    var id = 0;
    loop {
        if id < 0 || id >= t.nodes.len { return 1; }
        let n = common(prefix, t.nodes[id].item.key[..]);
        if n == prefix.len { collect(t, id, out); return 0; }
        if n < t.nodes[id].item.key.len || n < 0 || n >= prefix.len { return 1; }
        let pb = prefix[n];
        id = t.nodes[id].child;
        while id >= 0 && id < t.nodes.len && (n >= t.nodes[id].item.key.len || t.nodes[id].item.key[n] != pb) { id = t.nodes[id].next; }
        if id < 0 { return 1; }
    }
}
recursive fn remove_node(t: Tree&, id: i64, key: const u8[:]) -> bool {
    if id < 0 || id >= t.nodes.len { return false; }
    let n = t.nodes[id].item.key.len; if common(t.nodes[id].item.key[..], key) != n { return false; }
    if n == key.len { if !t.nodes[id].live { return false; } t.nodes[id].live = false; return true; }
    if n < 0 || n >= key.len { return false; }
    let kb = key[n];
    var prev = -1; var child = t.nodes[id].child;
    while child >= 0 && child < t.nodes.len && (n >= t.nodes[child].item.key.len || t.nodes[child].item.key[n] != kb) { prev = child; child = t.nodes[child].next; }
    if child < 0 || !remove_node(t, child, key) { return false; }
    if child < t.nodes.len && !t.nodes[child].live {
        let first = t.nodes[child].child; let next = t.nodes[child].next;
        if first < 0 { attach(t, id, prev, next); release(t, child); }
        else if first < t.nodes.len && t.nodes[first].next < 0 { t.nodes[first].next = next; attach(t, id, prev, first); release(t, child); }
    }
    return true;
}
inline fn erase(t: Tree&, key: const u8[:]) -> i64 {
    if key.len > 255 { return 3; } if t.size == 0 || !remove_node(t, 0, key) { return 1; }
    t.size -= 1; return 0;
}
inline fn get(t: Tree&, key: const u8[:], out: i64&) -> bool {
    if key.len > 255 || t.size == 0 || t.nodes.len == 0 { return false; }
    var id = 0;
    loop {
        if id < 0 || id >= t.nodes.len { return false; }
        let n = t.nodes[id].item.key.len;
        if common(t.nodes[id].item.key[..], key) != n { return false; }
        if n == key.len {
            if !t.nodes[id].live { return false; }
            out = t.nodes[id].item.value;
            return true;
        }
        if n < 0 || n >= key.len { return false; }
        let kb = key[n];
        id = t.nodes[id].child;
        while id >= 0 && id < t.nodes.len && (n >= t.nodes[id].item.key.len || t.nodes[id].item.key[n] != kb) { id = t.nodes[id].next; }
        if id < 0 { return false; }
    }
}
inline fn contains(t: Tree&, key: const u8[:]) -> bool {
    var v: i64 = 0;
    return get(t, key, v);
}
inline fn len(t: Tree&) -> i64 { return t.size; }
inline fn is_empty(t: Tree&) -> bool { return t.size == 0; }
inline fn clear(t: Tree&) { t.size = 0; t.free = -1; t.nodes = []; }
