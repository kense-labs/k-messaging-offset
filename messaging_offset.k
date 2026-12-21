namespace messaging_offset;
import std;
import .internal.messaging_offset_core;

struct OffsetStore {
    committed:      i64 = 0,
    high_watermark: i64 = 0,
    commits:        i64 = 0,
}

struct CommitResult {
    ok:        bool = false,
    rc:        i64  = 0,
    committed: i64  = 0,
    lag:       i64  = 0,
}

inline fn new_store(committed: i64, high_watermark: i64) -> OffsetStore {
    return OffsetStore { committed: committed, high_watermark: high_watermark, commits: 0 };
}

inline fn offset_diagnostic(rc: i64) -> const u8[:] {
    if rc == 0 { return "ok"; }
    if rc == 1 { return "ack_failed_offset_not_advanced"; }
    if rc == 2 { return "offset_regression_or_past_high_watermark"; }
    return "unknown_offset_error";
}

inline fn commit_offset(st: OffsetStore&, target_offset: i64, ack_ok: bool) -> CommitResult {
    if !ack_ok {
        return CommitResult { ok: false, rc: 1, committed: st.committed, lag: st.high_watermark - st.committed };
    }
    if !messaging_offset_core::in_bounds(target_offset, st.committed, st.high_watermark) {
        return CommitResult { ok: false, rc: 2, committed: st.committed, lag: st.high_watermark - st.committed };
    }
    st.committed = target_offset;
    st.commits += 1;
    return CommitResult { ok: true, rc: 0, committed: st.committed, lag: st.high_watermark - st.committed };
}
