import std;
import transfer_multipart from "..";

fn main() {
    // 01: upload out-of-order parts; final part may be smaller than min_part_bytes
    var up = transfer_multipart::new_upload(2, 512);
    let r2 = transfer_multipart::upload_part(up, 2, 100, 0x222);
    assert(r2.ok && r2.uploaded_parts == 1 && !r2.ready_to_complete);
    let r1 = transfer_multipart::upload_part(up, 1, 512, 0x111);
    assert(r1.ok && r1.uploaded_parts == 2 && r1.ready_to_complete && up.total_bytes == 612);

    // 02: diagnostics for undersized non-final part, bad part_num, zero etag
    var up2 = transfer_multipart::new_upload(2, 512);
    let e1 = transfer_multipart::upload_part(up2, 1, 511, 0x111);
    assert(!e1.ok && e1.rc == 2 && transfer_multipart::multipart_diagnostic(e1.rc) == "part_below_minimum_size");
    let e2 = transfer_multipart::upload_part(up2, 3, 512, 0x111);
    assert(!e2.ok && e2.rc == 1 && transfer_multipart::multipart_diagnostic(e2.rc) == "invalid_part_number");
    let e3 = transfer_multipart::upload_part(up2, 1, 512, 0);
    assert(!e3.ok && e3.rc == 3 && transfer_multipart::multipart_diagnostic(e3.rc) == "missing_part_etag");

    // 03: idempotent part overwrite updates total_bytes cleanly
    assert(transfer_multipart::upload_part(up, 2, 200, 0x333).ok);
    assert(up.uploaded_parts == 2 && up.total_bytes == 712);
    // diagnostic coverage
    assert(transfer_multipart::multipart_diagnostic(0) == "ok");
    assert(transfer_multipart::multipart_diagnostic(1) == "invalid_part_number");
    assert(transfer_multipart::multipart_diagnostic(2) == "part_below_minimum_size");
    assert(transfer_multipart::multipart_diagnostic(3) == "missing_part_etag");
    assert(transfer_multipart::multipart_diagnostic(99) == "unknown_multipart_error");
    assert(transfer_multipart::multipart_diagnostic(-1) == "unknown_multipart_error");
    print("E2E OK");
}
