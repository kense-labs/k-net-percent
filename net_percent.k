namespace net_percent;
import std;
import .internal.net_percent_core;

struct PercentResult {
    ok:            bool = false,
    rc:            i64  = 0,
    encoded_bytes: i64  = 0,
    escaped_count: i64  = 0,
}

inline fn percent_diagnostic(rc: i64) -> const u8[:] {
    if rc == 0 { return "ok"; }
    if rc == 1 { return "output_limit_exceeded"; }
    if rc == 2 { return "invalid_percent_escape"; }
    return "unknown_percent_error";
}

inline fn encode_component(input: const u8[:], max_out: i64, out: u8[>..]&) -> PercentResult {
    let needed = net_percent_core::encoded_len(input);
    if max_out < 0 || needed > max_out {
        return PercentResult { ok: false, rc: 1, encoded_bytes: needed, .. };
    }
    out.clear();
    var esc: i64 = 0;
    for i in input.len {
        let b = input[i];
        if net_percent_core::is_unreserved(b) {
            out.push(b);
        } else {
            out.push(37); // '%'
            out.push(net_percent_core::hex_upper((b as i64) >> 4));
            out.push(net_percent_core::hex_upper((b as i64) & 15));
            esc += 1;
        }
    }
    return PercentResult { ok: true, rc: 0, encoded_bytes: out.len, escaped_count: esc };
}

inline fn decode_component(input: const u8[:], out: u8[>..]&) -> PercentResult {
    var tmp: u8[>..] = [];
    var i:   i64     = 0;
    var esc: i64     = 0;
    while i < input.len {
        let b = input[i];
        if b == 37 {
            if i + 2 >= input.len {
                return PercentResult { ok: false, rc: 2, .. };
            }
            let hi = net_percent_core::hex_decode(input[i + 1]);
            let lo = net_percent_core::hex_decode(input[i + 2]);
            if hi < 0 || lo < 0 {
                return PercentResult { ok: false, rc: 2, .. };
            }
            tmp.push((hi * 16 + lo) as u8);
            esc += 1;
            i += 3;
        } else {
            tmp.push(b);
            i += 1;
        }
    }
    out.clear();
    out.append(tmp[..]);
    return PercentResult { ok: true, rc: 0, encoded_bytes: out.len, escaped_count: esc };
}
