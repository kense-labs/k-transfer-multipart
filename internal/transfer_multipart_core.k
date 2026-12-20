namespace transfer_multipart_core;
import std;

fn all_present(present: bool[16], total_parts: i64) -> bool {
    for i in total_parts {
        if !present[i] { return false; }
    }
    return true;
}
