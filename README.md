# k-collections-radix

K0090 · 压缩基数树 · **实验性实现** · [MIT](LICENSE) · [生态目录](https://github.com/kense-labs/kense/tree/main/ecosystem)

压缩字节基数树，复制 0–255 字节键，支持 i64 值、更新、路径分裂、删除压缩、节点回收和有序前缀枚举。空前缀遍历全部项。按原始字节比较，不使用哈希、语言排序或规范化。

## 使用与验证

在消费项目运行 `k add kense-labs/k-collections-radix` 和 `k lock`，然后在源码中使用 `import collections_radix;`。

[实现](collections_radix.k) · [端到端示例](tests/e2e.k) · [验证记录与反例](verification/README.md)

~~~sh
k install --locked --offline
k test --locked --offline
k verify
k build --locked --offline
~~~

六个含公共前缀的键，更新后枚举全部 64 种删除子集和 7 个查询，按朴素字节切片核对结果顺序、值、删除失败与计数。端到端另测汉字、内嵌零字节、空树、最大长度和跨压缩边查询。

[设计](DESIGN.md)、[接口草案](API.md)和[验收规划](ACCEPTANCE.md)保留立项时的约定。已验证边界以当前证据为准。
