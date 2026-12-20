import std;
import transfer_multipart from "..";

fn law(index: i64, expected: bool, actual: bool, post: bool) {
    print(index, " ", if expected { 1 } else { 0 }, " ", if actual { 1 } else { 0 }, " ", if post { 1 } else { 0 });
}

fn main() {
    var idx: i64 = 0;
    let pnums = [0, 1, 2, 3];
    let psizes = [0, 100, 512, 600];
    let etags: u64[2] = [0, 0xabc];
    for pi in 4 {
        for si in 4 {
            for ei in 2 {
                var up = transfer_multipart::new_upload(2, 512);
                let r = transfer_multipart::upload_part(up, pnums[pi], psizes[si], etags[ei]);
                let valid_pn = pnums[pi] == 1 || pnums[pi] == 2;
                let valid_sz = psizes[si] > 0 && (pnums[pi] == 2 || psizes[si] >= 512);
                let exp = valid_pn && valid_sz && etags[ei] != 0;
                let post = if exp {
                    r.rc == 0 && up.uploaded_parts == 1 && up.total_bytes == psizes[si] && !r.ready_to_complete
                } else {
                    r.rc != 0 && up.uploaded_parts == 0 && up.total_bytes == 0
                };
                law(idx, exp, r.ok, post);
                idx += 1;
            }
        }
    }
}
