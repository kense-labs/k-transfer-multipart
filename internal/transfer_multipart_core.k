namespace transfer_multipart_core;
import std;

inline fn all_present(present: const bool[16]&, total_parts: i64) -> bool {
    for i in total_parts {
        if !present[(i) & 15] { return false; }
    }
    return true;
}
