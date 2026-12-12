# 有限域契约验证

- 实现提交 `b4145f8c070e185e7528eb67b9737ea749c54ee3`，工具 `k v0.4.1-65-gaa152f5 (runtime ad0b647c1a57)`
- [端到端程序](../tests/e2e.k) 通过。验证范围为只读检查已合并的点分键配置，支持必填、整数闭区间、文本字节长度、布尔真值和严格未知项策略，拒绝重复声明和重复输入。错误保留键路径、来源层和行号，声明错误以 -1 表示。键最多 127 字节、值最多 1023 字节，不包含递归对象或正则约束。
- [独立判据及枚举](model.k) 生成 96 个观察值，期望为真的有 42 个，为假的有 54 个。
- 输入边界为八个整数文本样本、三个来源层、键是否已知及严格开关，核对合法集合、错误种类和定位。端到端另测空配置、缺失必填字段、跨层来源、汉字长度、布尔项、重复和重放。
- 契约文件 SHA-256 为 `23dd7f6dc5029215ace2e043d583c6b8ad1ad6cd7d372df7b52484e6125f73e6`。

## 结果

```text
states: 191 generated, 96 distinct, 0 left on queue, depth 2
actions (times enabled): Done=95 Evaluate=95
VERDICT: PASS
states: 193 generated, 97 distinct, 0 left on queue, depth 2
actions (times enabled): Done=96 Evaluate=96
VERDICT: PASS
```

TLC 穷举前 N−1 和全部 N 个观察值。每个编号由 K 测试程序的循环确定。每行包含编号、独立预期、实际判定与后置条件。模型校验判定相符且后置条件成立。检查对象是实际 K 代码在有限域内的结果表，不覆盖未枚举输入、真实并发交错、编译器正确性或外部服务行为。

## 反例

在临时副本把 `n >= r.min && n <= r.max` 改为 `n >= r.min && n < r.max` 后，第 36 号观察值出现反例。预期 1，实际 0，后置条件 0。模型中反转 Observed 判断也触发 ContractHolds 违规。原始源码未被更改。

## 复核

运行 `k run tests/e2e.k` 和 `k run verification/model.k`。正式复核使用 kense 主仓库的 [验证脚本](https://github.com/kense-labs/kense/blob/main/ecosystem/verify.py) 和 dmoka/skills 的 model-check-design 工具。
