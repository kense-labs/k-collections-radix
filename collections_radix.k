namespace collections_radix;
import std;
// Compressed byte trie. Store each node's full prefix and keep siblings ordered by first differing byte.
struct Pair { key: u8[..255] = "", value: i64 = 0 }
struct Node { item: Pair = Pair { .. }, live: bool = false, child: i64 = -1, next: i64 = -1 }
struct Tree { size: i64 = 0, free: i64 = -1, nodes: Node[>..] = [] }
fn radix_diagnostic(rc: i64) -> const u8[:] { if rc == 0 { return "ok"; } if rc == 1 { return "not found"; } if rc == 2 { return "updated"; } return "key too long"; }
fn alloc(t: Tree&, key: const u8[:], value: i64, next: i64) -> i64 {
    let node = Node { item: Pair { key: key, value: value }, live: true, next: next, .. };
    let id = t.free; if id < 0 { t.nodes.push(node); return t.nodes.len - 1; }
    t.free = t.nodes[id].next; t.nodes[id] = node; return id;
}
fn release(t: Tree&, id: i64) { t.nodes[id] = Node { next: t.free, .. }; t.free = id; }
fn attach(t: Tree&, parent: i64, prev: i64, id: i64) {
    if prev < 0 { t.nodes[parent].child = id; } else { t.nodes[prev].next = id; }
}
fn common(a: const u8[:], b: const u8[:]) -> i64 {
    var n = 0; while n < a.len && n < b.len && a[n] == b[n] { n += 1; } return n;
}
fn put(t: Tree&, key: const u8[:], value: i64) -> i64 {
    if key.len > 255 { return 3; } if t.nodes.len == 0 { t.nodes.push(Node { .. }); }
    var parent = 0;
    loop {
        let n = t.nodes[parent].item.key.len;
        if n == key.len {
            let update = t.nodes[parent].live; t.nodes[parent].live = true; t.nodes[parent].item.value = value;
            if update { return 2; } t.size += 1; return 0;
        }
        var prev = -1; var id = t.nodes[parent].child;
        while id >= 0 && t.nodes[id].item.key[n] < key[n] { prev = id; id = t.nodes[id].next; }
        if id < 0 || t.nodes[id].item.key[n] != key[n] {
            let fresh = alloc(t, key, value, id); attach(t, parent, prev, fresh); t.size += 1; return 0;
        }
        let matched = common(t.nodes[id].item.key[..], key);
        if matched == t.nodes[id].item.key.len { parent = id; continue; }
        let next = t.nodes[id].next; let branch = alloc(t, key[0..matched], 0, next);
        t.nodes[branch].live = false; t.nodes[branch].child = id; t.nodes[id].next = -1;
        attach(t, parent, prev, branch); parent = branch;
    }
}
recursive fn collect(t: Tree&, id: i64, out: Pair[>..]&) {
    if t.nodes[id].live { out.push(t.nodes[id].item); }
    var child = t.nodes[id].child;
    while child >= 0 { collect(t, child, out); child = t.nodes[child].next; }
}
fn prefix_range(t: Tree&, prefix: const u8[:], out: Pair[>..]&) -> i64 {
    if prefix.len > 255 { return 3; } if t.size == 0 { return 1; }
    var id = 0;
    loop {
        let n = common(prefix, t.nodes[id].item.key[..]);
        if n == prefix.len { collect(t, id, out); return 0; }
        if n < t.nodes[id].item.key.len { return 1; }
        id = t.nodes[id].child; while id >= 0 && t.nodes[id].item.key[n] != prefix[n] { id = t.nodes[id].next; }
        if id < 0 { return 1; }
    }
}
recursive fn remove_node(t: Tree&, id: i64, key: const u8[:]) -> bool {
    let n = t.nodes[id].item.key.len; if common(t.nodes[id].item.key[..], key) != n { return false; }
    if n == key.len { if !t.nodes[id].live { return false; } t.nodes[id].live = false; return true; }
    var prev = -1; var child = t.nodes[id].child;
    while child >= 0 && t.nodes[child].item.key[n] != key[n] { prev = child; child = t.nodes[child].next; }
    if child < 0 || !remove_node(t, child, key) { return false; }
    if !t.nodes[child].live {
        let first = t.nodes[child].child; let next = t.nodes[child].next;
        if first < 0 { attach(t, id, prev, next); release(t, child); }
        else if t.nodes[first].next < 0 { t.nodes[first].next = next; attach(t, id, prev, first); release(t, child); }
    }
    return true;
}
fn erase(t: Tree&, key: const u8[:]) -> i64 {
    if key.len > 255 { return 3; } if t.size == 0 || !remove_node(t, 0, key) { return 1; }
    t.size -= 1; return 0;
}
