import std;
import net_percent from "..";

fn main() {
    // 01: encode & round-trip decode
    var enc: u8[>..] = [];
    let r1 = net_percent::encode_component("a/b c~1_2-3.4", 64, enc);
    assert(r1.ok && enc[..] == "a%2Fb%20c~1_2-3.4" && r1.escaped_count == 2);
    var dec: u8[>..] = [];
    let d1 = net_percent::decode_component(enc[..], dec);
    assert(d1.ok && dec[..] == "a/b c~1_2-3.4");

    // 02: diagnostics for budget overflow and malformed escape
    var keep = str("keep");
    let e1 = net_percent::encode_component("a b", 4, keep);
    assert(!e1.ok && e1.rc == 1 && net_percent::percent_diagnostic(e1.rc) == "output_limit_exceeded" && keep[..] == "keep");
    let e2 = net_percent::decode_component("bad%2G", keep);
    assert(!e2.ok && e2.rc == 2 && net_percent::percent_diagnostic(e2.rc) == "invalid_percent_escape" && keep[..] == "keep");

    // 03: exact boundary fit
    var exact: u8[>..] = [];
    let r2 = net_percent::encode_component("a b", 5, exact);
    assert(r2.ok && exact[..] == "a%20b");
    print("E2E OK");
}
