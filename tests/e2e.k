import std;
import messaging_offset from "..";

fn main() {
    // 01: advance offset on ack_ok=true; failed ack preserves committed offset
    var st = messaging_offset::new_store(10, 20);
    let r1 = messaging_offset::commit_offset(st, 15, true);
    assert(r1.ok && r1.committed == 15 && r1.lag == 5);

    // 02: diagnostics for ack failure, regression, past high watermark
    let e1 = messaging_offset::commit_offset(st, 18, false);
    assert(!e1.ok && e1.rc == 1 && st.committed == 15 && messaging_offset::offset_diagnostic(e1.rc) == "ack_failed_offset_not_advanced");
    let e2 = messaging_offset::commit_offset(st, 14, true);
    assert(!e2.ok && e2.rc == 2 && messaging_offset::offset_diagnostic(e2.rc) == "offset_regression_or_past_high_watermark");
    let e3 = messaging_offset::commit_offset(st, 21, true);
    assert(!e3.ok && e3.rc == 2 && st.committed == 15);

    // 03: idempotent same-offset & exact high-watermark commit
    assert(messaging_offset::commit_offset(st, 15, true).ok);
    let r2 = messaging_offset::commit_offset(st, 20, true);
    assert(r2.ok && r2.committed == 20 && r2.lag == 0);
    // diagnostic coverage
    assert(messaging_offset::offset_diagnostic(0) == "ok");
    assert(messaging_offset::offset_diagnostic(1) == "ack_failed_offset_not_advanced");
    assert(messaging_offset::offset_diagnostic(2) == "offset_regression_or_past_high_watermark");
    assert(messaging_offset::offset_diagnostic(99) == "unknown_offset_error");
    assert(messaging_offset::offset_diagnostic(-1) == "unknown_offset_error");
    print("E2E OK");
}
