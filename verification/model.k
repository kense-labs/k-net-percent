import std;
import net_percent from "..";

fn law(index: i64, expected: bool, actual: bool, post: bool) {
    print(index, " ", if expected { 1 } else { 0 }, " ", if actual { 1 } else { 0 }, " ", if post { 1 } else { 0 });
}

fn main() {
    var idx: i64 = 0;
    let inputs = ["", "abc-._~", "a b", "x/y?z=1", "%20"];
    let need = [0, 7, 5, 13, 5];
    for ii in 5 {
        for cap in 15 {
            var enc = str("orig");
            let r = net_percent::encode_component(inputs[ii], cap, enc);
            let exp = cap >= need[ii];
            var post = false;
            if exp {
                var dec: u8[>..] = [];
                let d = net_percent::decode_component(enc[..], dec);
                post = r.rc == 0 && enc.len == need[ii] && d.ok && dec[..] == inputs[ii];
            } else {
                post = r.rc == 1 && enc[..] == "orig";
            }
            law(idx, exp, r.ok, post);
            idx += 1;
        }
    }
}
