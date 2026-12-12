# k-config-schema

K0207 · 配置约束 · **实验性实现** · [MIT](LICENSE) · [生态目录](https://github.com/kense-labs/kense/tree/main/ecosystem)

只读检查已合并的点分键配置，支持必填、整数闭区间、文本字节长度、布尔真值和严格未知项策略，拒绝重复声明和重复输入。错误保留键路径、来源层和行号，声明错误以 -1 表示。键最多 127 字节、值最多 1023 字节，不包含递归对象或正则约束。

## 使用与验证

在消费项目运行 `k add kense-labs/k-config-schema` 和 `k lock`，然后在源码中使用 `import config_schema;`。

[实现](config_schema.k) · [端到端示例](tests/e2e.k) · [验证记录与反例](verification/README.md)

~~~sh
k install --locked --offline
k test --locked --offline
k verify
k build --locked --offline
~~~

八个整数文本样本、三个来源层、键是否已知及严格开关，核对合法集合、错误种类和定位。端到端另测空配置、缺失必填字段、跨层来源、汉字长度、布尔项、重复和重放。

[设计](DESIGN.md)、[接口草案](API.md)和[验收规划](ACCEPTANCE.md)保留立项时的约定。已验证边界以当前证据为准。
