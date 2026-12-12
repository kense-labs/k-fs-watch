# 有限域契约验证

- 实现提交 `86ca80e957fe043552628ece237b9e0ad1fcc18c`，工具 `k v0.2.2-1-gad64ed9-dirty (runtime 2f7840622c2e)`
- [端到端程序](../tests/e2e.k) 通过。验证范围为单文件内容快照轮询，返回创建、修改、删除、无变化或错误。最多 4096 字节，不捕获轮询之间的瞬时事件。未模拟断电、权限切换或并发路径替换。
- [独立判据及枚举](model.k) 生成 20 个观察值，期望为真的有 16 个，为假的有 4 个。
- 输入边界为空、单字符、双字符和缺失四种前后状态以及目录错误。
- 契约文件 SHA-256 为 `2596c5a9ac27ce608d984818fffe1f236b303357c5369b23873cc1282fd96d57`。

## 结果

```text
states: 39 generated, 20 distinct, 0 left on queue, depth 2
actions (times enabled): Done=19 Evaluate=19
VERDICT: PASS
states: 41 generated, 21 distinct, 0 left on queue, depth 2
actions (times enabled): Done=20 Evaluate=20
VERDICT: PASS
```

TLC 穷举前 N−1 和全部 N 个观察值。每个编号由 K 测试程序的循环确定。每行包含编号、独立预期、实际判定与后置条件。模型校验判定相符且后置条件成立。检查对象是实际 K 代码在有限域内的结果表，不覆盖未枚举输入、真实并发交错、编译器正确性或外部服务行为。

## 反例

在临时副本把 `    let event = if !w.present { 1 } else if w.content[..] != b[..] { 2 } else { 0 };` 改为 `    let event = if w.present { 1 } else if w.content[..] != b[..] { 2 } else { 0 };` 后，第 1 号观察值出现反例。预期 1，实际 1，后置条件 0。模型中反转 Observed 判断也触发 ContractHolds 违规。原始源码未被更改。

## 复核

运行 `k run tests/e2e.k` 和 `k run verification/model.k`。正式复核使用 kense 主仓库的 [验证脚本](https://github.com/kense-labs/kense/blob/main/ecosystem/verify.py) 和 dmoka/skills 的 model-check-design 工具。
