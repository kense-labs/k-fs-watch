# k-fs-watch

K0105 · 变更监听 · **实验性实现** · [MIT](LICENSE) · [生态目录](https://github.com/kense-labs/kense/tree/main/ecosystem)

单文件内容快照轮询，返回创建、修改、删除、无变化或错误。最多 4096 字节，不捕获轮询之间的瞬时事件。未模拟断电、权限切换或并发路径替换。 递归目录轮询按后缀筛选，使用 SHA-256 及修改时间，支持延迟、确认、失败重试和删除报告。

## 使用与验证

在消费项目运行 `k add kense-labs/k-fs-watch` 和 `k lock`，然后在源码中使用 `import fs_watch;`。

[实现](fs_watch.k) · [端到端示例](tests/e2e.k) · [验证记录与反例](verification/README.md)

~~~sh
k install --locked --offline
k test --locked --offline
k verify
k build --locked --offline
~~~

空、单字符、双字符和缺失四种前后状态以及目录错误。 另加 480 项状态、内容、时间和确认组合，边界 499、500。

[设计](DESIGN.md)、[接口草案](API.md)和[验收规划](ACCEPTANCE.md)保留立项时的约定。已验证边界以当前证据为准。
