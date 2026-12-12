namespace fs_watch;

import std;
import os;

struct Watch { present: bool = false, content: u8[..4096] = "" }
fn watch_diagnostic(p: const u8[:]) -> const u8[:] {
    if p.len == 0 || contains(p, 0) || stat_kind(p, false) > 1 { return "invalid path"; }
    if stat_size(p, false) > 4096 { return "too large"; } return "";
}
fn next_change(w: Watch&, p: const u8[:]) -> i64 {
    if watch_diagnostic(p).len != 0 { return -1; }
    if stat_kind(p, false) == 0 { let had = w.present; w = Watch { .. }; return if had { 3 } else { 0 }; }
    var b: u8[>..] = []; if !read_file(p, b) || b.len > 4096 { return -1; }
    let event = if !w.present { 1 } else if w.content[..] != b[..] { 2 } else { 0 };
    w.present = true; w.content = b[..]; return event;
}
