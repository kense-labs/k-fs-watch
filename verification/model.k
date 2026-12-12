import std;
import fs_watch from "..";
import os;

fn law(index: i64, expected: bool, actual: bool, post: bool) {
    print(index, " ", if expected { 1 } else { 0 }, " ", if actual { 1 } else { 0 }, " ", if post { 1 } else { 0 });
}
fn main() {
    let path = str("fixture-", random_seed());

    let texts = ["", "", "a", "bb"];
    for i in 20 { let a = i / 5; let b = i % 5;
        var w = fs_watch::Watch { .. };
        if a > 0 { assert(write_file(path, texts[a])); }
        fs_watch::next_change(w, path);
        if a > 0 { assert(delete_file(path)); }
        if b == 4 { assert(make_dir(path)); } else if b > 0 { assert(write_file(path, texts[b])); }
        let e = fs_watch::next_change(w, path);
        let expected = if b == 4 { -1 } else if a == b { 0 } else if a == 0 { 1 } else if b == 0 { 3 } else { 2 };
        let state = if b == 4 { a } else { b };
        law(i, b != 4, e >= 0, e == expected && w.present == (state != 0) && w.content[..] == texts[state]);
        if b == 4 { assert(delete_dir(path)); } else if b > 0 { assert(delete_file(path)); } }
}
