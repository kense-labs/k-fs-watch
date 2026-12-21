# 变更监听接口草案

建议导入名为 `fs_watch`。以下为讨论用伪签名，未承诺 K ABI。

```text
reset_watch(w)
watch_diagnostic(path) -> const u8[:]
next_change(w, path) -> i64
observe(previous, sample, now, delay, initial, out) -> i64
ready(item) -> bool
acknowledge(item, completed) -> bool
pending_count(state) -> i64
acknowledge_all(state) -> i64
scan_tree(root, suffix, now, delay, initial, state, removed) -> i64
```

| 契约 | 含义 |
| --- | --- |
| 输入 | 根路径与文件项，首个夹具使用「为变更监听构造最小有效根路径与文件项，调用 next_change。对照组覆盖临时目录、空文件与链接」 |
| 成功 | 返回文件操作结果，可按[验收用例](ACCEPTANCE.md)复核 |
| 失败 | 保留错误分类和出错上下文。权限不足不遗留半写入文件 |
| 生命周期 | 调用方持有输入。跨调用保存的数据须显式复制或转移所有权 |

## 递归轮询

scan_tree(root, suffix, now, delay, initial, state, removed) 扫描普通文件，按完整路径排序。调用方为每个根和后缀持有独立快照，使用单调毫秒时钟。首次扫描可设 initial 立即处理。之后从最后一次内容或元数据变化开始等待 delay 毫秒，未确认的就绪事件在后续扫描继续可见。ready 判定可交付，acknowledge 只接受当前样本。event 1 表示新建，2 表示修改，3 表示已移除。删除通过 removed 单独返回，重命名视作删除和新增。返回值是就绪数量，负数表示参数、读取或预算错误且不替换快照。

适用于可信的单写入者目录树。要求父目录存在，路径不得含换行。忽略符号链接，不跟随子目录链接。单文件上限 16 MiB，总内容上限 64 MiB，最多 4096 个匹配文件、16384 个目录项、32 级子目录和 1024 字节路径。通过 SHA-256 区分等长同秒修改。对写入者使用原子替换的目录效果最佳，无法捕获两次轮询之间消失的事件，也不能提供并发文件系统的原子快照。
