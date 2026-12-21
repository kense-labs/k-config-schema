import std;
import config_schema from "..";
fn law(index: i64, expected: bool, actual: bool, post: bool) {
    print(index, " ", if expected { 1 } else { 0 }, " ", if actual { 1 } else { 0 }, " ", if post { 1 } else { 0 });
}
fn main() {
    let vals = ["-3", "-2", "0", "2", "3", "x", "9223372036854775808", ""]; var k = 0;
    let rules = [config_schema::Rule { key: "n", kind: "int", min: -2, max: 2, .. }];
    for i in vals.len { for layer in 3 { for unknown in 2 { for strict in 2 {
        let rows = [config_schema::Entry { key: if unknown == 1 { "x" } else { "n" }, value: vals[i], layer: layer, line: 9 }]; var e = config_schema::Problem { .. };
        let rc = config_schema::validate_config(rows[..], rules[..], strict == 1, e);
        let want = if unknown == 1 { strict == 0 } else { i >= 1 && i <= 3 };
        let ok = if want { e.line == 0 } else { e.line == 9 && e.layer == layer && e.key[..] == rows[0].key[..] && rc == (if unknown == 1 { 4 } else { 6 }) };
        let extra = config_schema::find_rule(rules[..], "n") == 0 && config_schema::count_required(rules[..]) == 0 && config_schema::check_value(rules[0], vals[i]) == (i >= 1 && i <= 3);
        law(k, want, rc == 0, ok && extra && rows[0].value[..] == vals[i]); k += 1;
    } } } }
}
