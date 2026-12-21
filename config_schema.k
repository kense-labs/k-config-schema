namespace config_schema;
import std;

struct Entry { key: u8[..127] = "", value: u8[..1023] = "", layer: i64 = 0, line: i64 = 0 }
struct Problem { key: u8[..127] = "", line: i64 = 0, layer: i64 = 0 }
struct Rule { key: u8[..127], kind: u8[..16], required: bool = false, min: i64 = 0, max: i64 = 1023, line: i64 = 0 }

inline fn problem(err: Problem&, key: const u8[:], line: i64, layer: i64, code: i64) -> i64 {
    err.key = key[0..(if key.len > 127 { 127 } else { key.len })];
    err.line = line;
    err.layer = layer;
    return code;
}

inline fn valid_key(key: const u8[:]) -> bool {
    if key.len == 0 || key.len > 127 { return false; }
    var first = true;
    for c in key {
        if c == 46 { if first { return false; } first = true; continue; }
        if c != 95 && !ascii::is_alpha(c) && (first || (c != 45 && !ascii::is_digit(c))) { return false; }
        first = false;
    }
    return !first;
}

inline fn lookup(rows: const Entry[:], key: const u8[:]) -> i64 {
    for i in rows.len {
        if rows[i].key[..] == key { return i; }
    }
    return -1;
}

inline fn find_rule(rules: const Rule[:], key: const u8[:]) -> i64 {
    for i in rules.len {
        if rules[i].key[..] == key { return i; }
    }
    return -1;
}

inline fn count_required(rules: const Rule[:]) -> i64 {
    var n = 0;
    for i in rules.len {
        if rules[i].required { n += 1; }
    }
    return n;
}

inline fn check_value(r: const Rule&, v: const u8[:]) -> bool {
    if r.kind[..] == "bool" { return v == "true" || v == "false"; }
    if r.kind[..] == "int" {
        let n, ok = parse_int(v);
        return ok && n >= r.min && n <= r.max;
    }
    return v.len >= r.min && v.len <= r.max;
}

inline fn check_rows(rows: const Entry[:], err: Problem&) -> i64 {
    for i in rows.len {
        if rows[i].layer < 0 || rows[i].line < 0 || !valid_key(rows[i].key[..]) || contains(rows[i].value[..], 0) {
            return problem(err, rows[i].key[..], rows[i].line, rows[i].layer, 1);
        }
        if lookup(rows[0..i], rows[i].key[..]) >= 0 {
            return problem(err, rows[i].key[..], rows[i].line, rows[i].layer, 2);
        }
    }
    return 0;
}

inline fn schema_diagnostic(rc: i64) -> const u8[:] {
    if rc == 0 { return "ok"; }
    if rc == 1 { return "invalid entry"; }
    if rc == 2 { return "duplicate key"; }
    if rc == 3 { return "invalid declaration"; }
    if rc == 4 { return "unknown field"; }
    if rc == 5 { return "missing field"; }
    return "constraint failed";
}

fn validate_config(rows: const Entry[:], rules: const Rule[:], strict: bool, err: Problem&) -> i64 {
    let rc = check_rows(rows, err);
    if rc != 0 { return rc; }
    for i in rules.len {
        let kind = rules[i].kind[..];
        if !valid_key(rules[i].key[..]) || rules[i].line < 0 || rules[i].min > rules[i].max || (kind != "int" && kind != "bool" && kind != "text") || (kind == "text" && rules[i].min < 0) {
            return problem(err, rules[i].key[..], rules[i].line, -1, 3);
        }
        for j in i {
            if rules[j].key[..] == rules[i].key[..] {
                return problem(err, rules[i].key[..], rules[i].line, -1, 2);
            }
        }
    }
    for i in rows.len {
        let index = find_rule(rules, rows[i].key[..]);
        if index < 0 {
            if strict { return problem(err, rows[i].key[..], rows[i].line, rows[i].layer, 4); }
            continue;
        }
        if !check_value(rules[index], rows[i].value[..]) {
            return problem(err, rows[i].key[..], rows[i].line, rows[i].layer, 6);
        }
    }
    for i in rules.len {
        if rules[i].required && lookup(rows, rules[i].key[..]) < 0 {
            return problem(err, rules[i].key[..], rules[i].line, -1, 5);
        }
    }
    return 0;
}

inline fn is_valid(rows: const Entry[:], rules: const Rule[:], strict: bool) -> bool {
    var err = Problem { .. };
    return validate_config(rows, rules, strict, err) == 0;
}
