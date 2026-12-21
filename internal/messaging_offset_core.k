namespace messaging_offset_core;
import std;

inline fn in_bounds(target: i64, cur: i64, hw: i64) -> bool {
    return target >= cur && target <= hw;
}
