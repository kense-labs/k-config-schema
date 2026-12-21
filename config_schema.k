namespace config_schema;
import std;
struct Entry { key: u8[..127] = "", value: u8[..1023] = "", layer: i64 = 0, line: i64 = 0 }
struct Problem { key: u8[..127] = "", line: i64 = 0, layer: i64 = 0 }
inline fn problem(err: Problem&, key: const u8[:], line: i64, layer: i64, code: i64) -> i64 {
    err.key = key[0..(if key.len > 127 { 127 } else { key.len })]; err.line = line; err.layer = layer; return code;
}
inline fn valid_key(key: const u8[:]) -> bool {
    if key.len == 0 || key.len > 127 { return false; }
    var first = true; for c in key {
        if c == 46 { if first { return false; } first = true; continue; }
        if c != 95 && !ascii::is_alpha(c) && (first || (c != 45 && !ascii::is_digit(c))) { return false; } first = false;
    }
    return !first;
}
inline fn lookup(rows: const Entry[:], key: const u8[:]) -> i64 {
    for i in rows.len { if rows[i].key[..] == key { return i; } } return -1;
}
fn check_rows(rows: const Entry[:], err: Problem&) -> i64 {
    for i in rows.len { let r = rows[i];
        if r.layer < 0 || r.line < 0 || !valid_key(r.key[..]) || contains(r.value[..], 0) { return problem(err, r.key[..], r.line, r.layer, 1); }
        if lookup(rows[0..i], r.key[..]) >= 0 { return problem(err, r.key[..], r.line, r.layer, 2); }
    } return 0;
}
struct Rule { key: u8[..127], kind: u8[..16], required: bool = false, min: i64 = 0, max: i64 = 1023, line: i64 = 0 }
inline fn schema_diagnostic(rc: i64) -> const u8[:] { if rc == 0 { return "ok"; } if rc == 1 { return "invalid entry"; } if rc == 2 { return "duplicate key"; } if rc == 3 { return "invalid declaration"; } if rc == 4 { return "unknown field"; } if rc == 5 { return "missing field"; } return "constraint failed"; }
fn validate_config(rows: const Entry[:], rules: const Rule[:], strict: bool, err: Problem&) -> i64 {
    let rc = check_rows(rows, err); if rc != 0 { return rc; }
    for i in rules.len {
        let r = rules[i]; let kind = r.kind[..];
        if !valid_key(r.key[..]) || r.line < 0 || r.min > r.max || (kind != "int" && kind != "bool" && kind != "text") || (kind == "text" && r.min < 0) { return problem(err, r.key[..], r.line, -1, 3); }
        for j in i { if rules[j].key[..] == r.key[..] { return problem(err, r.key[..], r.line, -1, 2); } }
    }
    for row in rows {
        var index = -1; for j in rules.len { if rules[j].key[..] == row.key[..] { index = j; break; } }
        if index < 0 { if strict { return problem(err, row.key[..], row.line, row.layer, 4); } continue; }
        let r = rules[index]; let v = row.value[..]; var valid = false;
        if r.kind[..] == "bool" { valid = v == "true" || v == "false"; }
        else if r.kind[..] == "int" { let n, ok = parse_int(v); valid = ok && n >= r.min && n <= r.max; }
        else { valid = v.len >= r.min && v.len <= r.max; }
        if !valid { return problem(err, row.key[..], row.line, row.layer, 6); }
    }
    for r in rules { if r.required && lookup(rows, r.key[..]) < 0 { return problem(err, r.key[..], r.line, -1, 5); } }
    return 0;
}
