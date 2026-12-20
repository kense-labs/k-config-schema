# k-config-schema

K0207 · 配置约束 · **v0.2.0** · K `>=0.8.5` · [MIT](LICENSE) · [生态目录](https://github.com/kense-labs/kense/tree/main/ecosystem)

只读检查已合并的点分键配置，支持必填、整数闭区间、文本字节长度、布尔真值和严格未知项策略，拒绝重复声明和重复输入。错误保留键路径、来源层和行号，声明错误以 -1 表示。键最多 127 字节、值最多 1023 字节，不包含递归对象或正则约束。

## 架构与安装

公开接口与实现位于 [`config_schema.k`](config_schema.k)。

在消费项目运行以下命令安装并锁定兼容版本，随后在源码中 `import config_schema;`：

```sh
k add kense-labs/k-config-schema --version "^0.2.0"
k lock
k audit
```

## 本地验证与版本演进

[实现](config_schema.k) · [端到端测试](tests/e2e.k) · [形式化验证与反例](verification/README.md) · [变更日志](CHANGELOG.md)

```sh
k task ci
# 或分步执行：
k install --locked --offline
k test --locked --offline
k verify
k build --locked --offline
k publish --dry-run
```

验证域：八个整数文本样本、三个来源层、键是否已知及严格开关，核对合法集合、错误种类和定位。端到端另测空配置、缺失必填字段、跨层来源、汉字长度、布尔项、重复和重放。

[设计](DESIGN.md)、[接口草案](API.md)与[验收规划](ACCEPTANCE.md)保留立项约定；版本演进遵循 [SemVer 2.0.0](https://github.com/kense-labs/kense/blob/main/ecosystem/VERSIONING.md)。
