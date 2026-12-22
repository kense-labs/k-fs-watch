# 有限域契约验证

- 实现提交 `cd4a34a4c50e5049df3c92df65fe30db206e1919`，工具 `k v0.8.5 (runtime 05df1a2ae2ee)`
- [端到端程序](../tests/e2e.k) 通过。验证范围为单文件内容快照轮询，返回创建、修改、删除、无变化或错误。最多 4096 字节，不捕获轮询之间的瞬时事件。未模拟断电、权限切换或并发路径替换。 递归目录轮询按后缀筛选，使用 SHA-256 及修改时间，支持延迟、确认、失败重试和删除报告。
- [独立判据及枚举](model.k) 生成 501 个观察值，期望为真的有 209 个，为假的有 292 个。
- 输入边界为空、单字符、双字符和缺失四种前后状态以及目录错误。 另加 480 项状态、内容、时间和确认组合，边界 499、500。
- 契约文件 SHA-256 为 `030389691d4d1630d7c123fb6a86213247d255110f0723c4268b4edabf16f4aa`。

## 结果

```text
states: 1001 generated, 501 distinct, 0 left on queue, depth 2
actions (times enabled): Done=500 Evaluate=500
VERDICT: PASS
states: 1003 generated, 502 distinct, 0 left on queue, depth 2
actions (times enabled): Done=501 Evaluate=501
VERDICT: PASS
```

TLC 穷举前 N−1 和全部 N 个观察值。每个编号由 K 测试程序的循环确定。每行包含编号、独立预期、实际判定与后置条件。模型校验判定相符且后置条件成立。检查对象是实际 K 代码在有限域内的结果表，不覆盖未枚举输入、真实并发交错、编译器正确性或外部服务行为。

## 反例

在临时副本把 `item.observed != completed.observed || item.event != completed.event` 改为 `item.event != completed.event` 后，第 24 号观察值出现反例。预期 1，实际 1，后置条件 0。模型中反转 Observed 判断也触发 ContractHolds 违规。原始源码未被更改。

## 复核

运行 `k run tests/e2e.k` 和 `k run verification/model.k`。正式复核使用 kense 主仓库的 [验证脚本](https://github.com/kense-labs/kense/blob/main/ecosystem/verify.py) 和 dmoka/skills 的 model-check-design 工具。
