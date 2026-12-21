namespace net_percent_core;
import std;

inline fn is_unreserved(b: u8) -> bool {
    if b >= 65 && b <= 90 { return true; }
    if b >= 97 && b <= 122 { return true; }
    if b >= 48 && b <= 57 { return true; }
    return b == 45 || b == 46 || b == 95 || b == 126; // - . _ ~
}

inline fn hex_upper(v: i64) -> u8 {
    if v < 10 { return (48 + v) as u8; }
    return (55 + v) as u8;
}

inline fn hex_decode(b: u8) -> i64 {
    if b >= 48 && b <= 57 { return (b - 48) as i64; }
    if b >= 65 && b <= 70 { return (b - 55) as i64; }
    if b >= 97 && b <= 102 { return (b - 87) as i64; }
    return -1;
}

inline fn encoded_len(s: const u8[:]) -> i64 {
    var n: i64 = 0;
    for i in s.len {
        if is_unreserved(s[i]) { n += 1; } else { n += 3; }
    }
    return n;
}
