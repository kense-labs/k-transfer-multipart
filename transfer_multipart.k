namespace transfer_multipart;
import std;
import .internal.transfer_multipart_core;

struct MultipartUpload {
    total_parts:    i64      = 1,
    min_part_bytes: i64      = 512,
    present:        bool[16] = [false; 16],
    sizes:          i64[16]  = [0; 16],
    etags:          u64[16]  = [0; 16],
    uploaded_parts: i64      = 0,
    total_bytes:    i64      = 0,
}

struct PartResult {
    ok:                bool = false,
    rc:                i64  = 0,
    uploaded_parts:    i64  = 0,
    ready_to_complete: bool = false,
}

inline fn new_upload(total_parts: i64, min_part_bytes: i64) -> MultipartUpload {
    var tp = if total_parts < 1 { 1 } else if total_parts > 16 { 16 } else { total_parts };
    var mp = if min_part_bytes < 1 { 1 } else { min_part_bytes };
    return MultipartUpload { total_parts: tp, min_part_bytes: mp, .. };
}

inline fn multipart_diagnostic(rc: i64) -> const u8[:] {
    if rc == 0 { return "ok"; }
    if rc == 1 { return "invalid_part_number"; }
    if rc == 2 { return "part_below_minimum_size"; }
    if rc == 3 { return "missing_part_etag"; }
    return "unknown_multipart_error";
}

inline fn upload_part(
    st:         MultipartUpload&,
    part_num:   i64,
    part_bytes: i64,
    etag:       u64,
) -> PartResult {
    if part_num < 1 || part_num > st.total_parts {
        return PartResult { ok: false, rc: 1, uploaded_parts: st.uploaded_parts, ready_to_complete: false };
    }
    let is_final = part_num == st.total_parts;
    if part_bytes <= 0 || (!is_final && part_bytes < st.min_part_bytes) {
        return PartResult { ok: false, rc: 2, uploaded_parts: st.uploaded_parts, ready_to_complete: false };
    }
    if etag == 0 {
        return PartResult { ok: false, rc: 3, uploaded_parts: st.uploaded_parts, ready_to_complete: false };
    }
    let idx = part_num - 1;
    if st.present[idx] {
        st.total_bytes -= st.sizes[idx];
    } else {
        st.uploaded_parts += 1;
        st.present[idx] = true;
    }
    st.sizes[idx] = part_bytes;
    st.etags[idx] = etag;
    st.total_bytes += part_bytes;
    let ready = transfer_multipart_core::all_present(st.present, st.total_parts);
    return PartResult { ok: true, rc: 0, uploaded_parts: st.uploaded_parts, ready_to_complete: ready };
}
