import std;
import fs_watch from "..";
import os;

fn main() {
    let path = str("fixture-", random_seed());

    var w = fs_watch::Watch { .. }; assert(fs_watch::next_change(w, path) == 0);
    assert(write_file(path, "a") && fs_watch::next_change(w, path) == 1);
    assert(write_file(path, "b") && fs_watch::next_change(w, path) == 2);
    assert(fs_watch::next_change(w, ".") == -1 && fs_watch::next_change(w, path) == 0);
    assert(delete_file(path) && fs_watch::next_change(w, path) == 3);
    fs_watch::reset_watch(w);
    assert(!w.present && w.content.len == 0);
    var state: fs_watch::Entry[>..] = []; var removed: fs_watch::Entry[>..] = [];
    let dir = str(path, "/sub"); let file = str(dir, "/list.txt");
    assert(fs_watch::scan_tree(path, ".txt", 0, 2000, true, state, removed) == 0);
    assert(make_dir(path) && make_dir(dir) && write_file(file, "abc") && utimes(file, 1700000000));
    assert(write_file(str(path, "/ignored.tmp"), "x"));
    assert(fs_watch::scan_tree(path, ".txt", 1, 2000, false, state, removed) == 0 && state.len == 1);
    assert(fs_watch::scan_tree(path, ".txt", 2001, 2000, false, state, removed) == 1 && state[0].event == 1);
    let first = state[0]; assert(fs_watch::acknowledge(state[0], first));
    assert(write_file_atomic(file, "def") && utimes(file, 1700000000));
    assert(fs_watch::scan_tree(path, ".txt", 2002, 2000, false, state, removed) == 0 && state[0].event == 2);
    assert(fs_watch::scan_tree(path, ".txt", 4002, 2000, false, state, removed) == 1);
    assert(!fs_watch::acknowledge(state[0], first) && fs_watch::ready(state[0]));
    assert(fs_watch::pending_count(state) == 1);
    assert(fs_watch::acknowledge_all(state) == 1 && fs_watch::pending_count(state) == 0);
    state[0].event = 2;
    assert(fs_watch::scan_tree(path, ".txt", 2000, 2000, false, state, removed) == -1 && state[0].event == 2);
    var long_txt = str(""); for i in 120 { long_txt.push(97); }
    assert(write_file(file, long_txt) && fs_watch::scan_tree(file, ".txt", 4003, 2000, false, state, removed) == -2);
    assert(fs_watch::scan_tree(path, ".txt", 4003, 2000, false, state, removed) == 0);
    assert(delete_file(file) && delete_dir(dir) && delete_file(str(path, "/ignored.tmp")) && delete_dir(path));
    assert(fs_watch::scan_tree(path, ".txt", 4004, 2000, false, state, removed) == 0 && state.len == 0 && removed.len == 1 && removed[0].event == 3);
    print("E2E OK");
}
