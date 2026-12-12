# k-fs-watch

K 语言的变更监听库。**实验性实现** · [MIT](LICENSE) · [生态目录](https://github.com/kense-labs/kense/tree/main/ecosystem)

单文件内容快照轮询，返回创建、修改、删除、无变化或错误。最多 4096 字节，不捕获轮询之间的瞬时事件。未模拟断电、权限切换或并发路径替换。

## 使用

```k
import fs_watch from "kense-labs/k-fs-watch@main";
```

[实际接口](fs_watch.k) · [端到端调用示例](tests/e2e.k) · [有限域验证与反例](verification/README.md)

```sh
k run tests/e2e.k
k run verification/model.k
```

验证域为空、单字符、双字符和缺失四种前后状态以及目录错误。 [原始设计](DESIGN.md)、[接口提案](API.md)与[验收规划](ACCEPTANCE.md)用于追踪后续工作，未覆盖的能力不计为已实现。
