# 有限域契约验证

- 实现提交 `84b29493f281fe53c961b4193ec00835b2a5e040`，工具 `k v0.4.1-65-gaa152f5 (runtime ad0b647c1a57)`
- [端到端程序](../tests/e2e.k) 通过。验证范围为压缩字节基数树，复制 0–255 字节键，支持 i64 值、更新、路径分裂、删除压缩、节点回收和有序前缀枚举。空前缀遍历全部项。按原始字节比较，不使用哈希、语言排序或规范化。
- [独立判据及枚举](model.k) 生成 448 个观察值，期望为真的有 243 个，为假的有 205 个。
- 输入边界为六个含公共前缀的键，更新后枚举全部 64 种删除子集和 7 个查询，按朴素字节切片核对结果顺序、值、删除失败与计数。端到端另测汉字、内嵌零字节、空树、最大长度和跨压缩边查询。
- 契约文件 SHA-256 为 `a2c00934c1aa018cdf4e21d0ac80c3255bb1d257b83e3ebd765407febf91678c`。

## 结果

```text
states: 895 generated, 448 distinct, 0 left on queue, depth 2
actions (times enabled): Done=447 Evaluate=447
VERDICT: PASS
states: 897 generated, 449 distinct, 0 left on queue, depth 2
actions (times enabled): Done=448 Evaluate=448
VERDICT: PASS
```

TLC 穷举前 N−1 和全部 N 个观察值。每个编号由 K 测试程序的循环确定。每行包含编号、独立预期、实际判定与后置条件。模型校验判定相符且后置条件成立。检查对象是实际 K 代码在有限域内的结果表，不覆盖未枚举输入、真实并发交错、编译器正确性或外部服务行为。

## 反例

在临时副本把 `if t.nodes[id].live { out.push` 改为 `if t.nodes[id].live && id != 0 { out.push` 后，第 7 号观察值出现反例。预期 1，实际 1，后置条件 0。模型中反转 Observed 判断也触发 ContractHolds 违规。原始源码未被更改。

## 复核

运行 `k run tests/e2e.k` 和 `k run verification/model.k`。正式复核使用 kense 主仓库的 [验证脚本](https://github.com/kense-labs/kense/blob/main/ecosystem/verify.py) 和 dmoka/skills 的 model-check-design 工具。
