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
    print("E2E OK");
}
