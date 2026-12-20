import std;
import messaging_offset from "..";

fn law(index: i64, expected: bool, actual: bool, post: bool) {
    print(index, " ", if expected { 1 } else { 0 }, " ", if actual { 1 } else { 0 }, " ", if post { 1 } else { 0 });
}

fn main() {
    var idx: i64 = 0;
    let targets = [9, 10, 15, 20, 21];
    for ti in 5 {
        for ack in 2 {
            var st = messaging_offset::new_store(10, 20);
            let r = messaging_offset::commit_offset(st, targets[ti], ack == 1);
            let exp = ack == 1 && targets[ti] >= 10 && targets[ti] <= 20;
            let post = if exp {
                r.rc == 0 && st.committed == targets[ti] && r.lag == 20 - targets[ti]
            } else {
                r.rc != 0 && st.committed == 10
            };
            law(idx, exp, r.ok, post);
            idx += 1;
        }
    }
}
