# k-collections-radix

K0090 · 压缩基数树 · **v0.2.0** · K `>=0.8.5` · [MIT](LICENSE) · [生态目录](https://github.com/kense-labs/kense/tree/main/ecosystem)

压缩字节基数树，复制 0–255 字节键，支持 i64 值、更新、路径分裂、删除压缩、节点回收和有序前缀枚举。空前缀遍历全部项。按原始字节比较，不使用哈希、语言排序或规范化。

## 架构与安装

公开接口与实现位于 [`collections_radix.k`](collections_radix.k)。

在消费项目运行以下命令安装并锁定兼容版本，随后在源码中 `import collections_radix;`：

```sh
k add kense-labs/k-collections-radix --version "^0.2.0"
k lock
k audit
```

## 本地验证与版本演进

[实现](collections_radix.k) · [端到端测试](tests/e2e.k) · [形式化验证与反例](verification/README.md) · [变更日志](CHANGELOG.md)

```sh
k task ci
# 或分步执行：
k install --locked --offline
k test --locked --offline
k verify
k build --locked --offline
k publish --dry-run
```

验证域：六个含公共前缀的键，更新后枚举全部 64 种删除子集和 7 个查询，按朴素字节切片核对结果顺序、值、删除失败与计数。端到端另测汉字、内嵌零字节、空树、最大长度和跨压缩边查询。

[设计](DESIGN.md)、[接口草案](API.md)与[验收规划](ACCEPTANCE.md)保留立项约定；版本演进遵循 [SemVer 2.0.0](https://github.com/kense-labs/kense/blob/main/ecosystem/VERSIONING.md)。
