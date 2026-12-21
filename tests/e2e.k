import std;
import config_schema from "..";
fn main() {
    let rules = [config_schema::Rule { key: "db.port", kind: "int", required: true, min: 1, max: 65535, line: 2 }, config_schema::Rule { key: "tls", kind: "bool", .. }, config_schema::Rule { key: "name", kind: "text", min: 1, max: 3, .. }];
    var rows = [config_schema::Entry { key: "db.port", value: "5432", layer: 1, line: 8 }, config_schema::Entry { key: "tls", value: "true", layer: 2, line: 1 }, config_schema::Entry { key: "name", value: "中", layer: 0, line: 2 }];
    var e = config_schema::Problem { .. };
    assert(config_schema::count_required(rules[..]) == 1);
    assert(config_schema::find_rule(rules[..], "tls") == 1 && config_schema::find_rule(rules[..], "missing") == -1);
    assert(config_schema::check_value(rules[0], "5432") && !config_schema::check_value(rules[0], "0"));
    assert(config_schema::validate_config(rows[..], rules[..], true, e) == 0 && config_schema::is_valid(rows[..], rules[..], true));
    rows[1].value = "yes";
    assert(config_schema::schema_diagnostic(config_schema::validate_config(rows[..], rules[..], true, e)) == "constraint failed" && e.key[..] == "tls" && e.layer == 2 && e.line == 1);
    assert(!config_schema::is_valid(rows[..], rules[..], true));
    rows[1].value = "false";
    assert(config_schema::validate_config(rows[0..0], rules[..], true, e) == 5 && e.key[..] == "db.port" && e.line == 2);
    rows[2].key = "tls";
    assert(config_schema::validate_config(rows[..], rules[..], true, e) == 2 && e.line == 2);
    rows[2].key = "name";
    assert(config_schema::validate_config(rows[..], rules[..], true, e) == 0 && rows[0].value[..] == "5432");
    print("E2E OK");
}
