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
    var index = 20;
    let times = [99, 100, 2099, 2100, 2101];
    for old in 4 { for diff in 4 { for t in 5 { for startup in 2 { for stale in 3 {
        let event = if old == 3 { 0 } else { old };
        var prior = fs_watch::Entry { path: "list", size: 3, modified: 1, digest: "one", event: event, observed: 100, due: 2100 };
        if old == 0 { prior = fs_watch::Entry { .. }; }
        let sample = fs_watch::Entry { path: "list", size: if diff == 1 { 5 } else { 3 }, modified: if diff == 2 { 2 } else { 1 }, digest: if diff == 3 { "two" } else { "one" }, .. };
        var next = fs_watch::Entry { path: "keep", .. };
        let rc = fs_watch::observe(prior, sample, times[t], 2000, startup == 1, next);
        let invalid = old != 0 && t == 0;
        let change = old == 0 || diff != 0;
        let pending = if !change { event } else if old == 0 || old == 1 { 1 } else { 2 };
        let due = if !change { 2100 } else if startup == 1 { times[t] } else { times[t] + 2000 };
        let ready = !invalid && pending != 0 && (if change { startup == 1 } else { t >= 3 });
        var post = next.path[..] == "keep" && rc == -1;
        if !invalid {
            post = next.event == pending && next.due == due && next.observed == times[t] && rc == (if ready { pending } else { 0 }) && fs_watch::ready(next) == ready;
            var token = next;
            if stale == 1 { token.observed += 1; }
            if stale == 2 { token.digest = "bad"; }
            let ack = fs_watch::acknowledge(next, token);
            let expected = ready && stale == 0;
            post = post && ack == expected && next.event == (if expected { 0 } else { pending });
        }
        law(index, ready, rc > 0, post); index += 1;
    } } } } }
    var items: fs_watch::Entry[>..] = [];
    items.push(fs_watch::Entry { path: "a", event: 1, observed: 100, due: 100, .. });
    items.push(fs_watch::Entry { path: "b", event: 2, observed: 50, due: 100, .. });
    let pc = fs_watch::pending_count(items);
    let ac = fs_watch::acknowledge_all(items);
    var rw = fs_watch::Watch { present: true, content: "hi" };
    fs_watch::reset_watch(rw);
    law(index, true, pc == 1 && ac == 1, fs_watch::pending_count(items) == 0 && !rw.present && rw.content.len == 0);
}
