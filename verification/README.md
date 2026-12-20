# 有限域契约验证

- 实现提交 `2d6e46abe0ab571a6526379f58fb1e55c6586e18`，工具 `k v0.8.5 (runtime 05df1a2ae2ee)`
- [端到端程序](../tests/e2e.k) 通过。验证范围为对象存储多段上传状态机：按段号 1..16 管理分片、校验非末段最小尺寸、非零 ETag 及所有分段齐备后方允许完成。
- [独立判据及枚举](model.k) 生成 32 个观察值，期望为真的有 5 个，为假的有 27 个。
- 输入边界为段号范围、非末段最小分片边界、ETag 缺失与齐备完成校验组合。
- 契约文件 SHA-256 为 `899eb13c6e4d3649b394226d127e170d4801396f2b0da508100ecfe1c142939d`。

## 结果

```text
states: 63 generated, 32 distinct, 0 left on queue, depth 2
actions (times enabled): Done=31 Evaluate=31
VERDICT: PASS
states: 65 generated, 33 distinct, 0 left on queue, depth 2
actions (times enabled): Done=32 Evaluate=32
VERDICT: PASS
```

TLC 穷举前 N−1 和全部 N 个观察值。每个编号由 K 测试程序的循环确定。每行包含编号、独立预期、实际判定与后置条件。模型校验判定相符且后置条件成立。检查对象是实际 K 代码在有限域内的结果表，不覆盖未枚举输入、真实并发交错、编译器正确性或外部服务行为。

## 反例

在临时副本把 `!is_final && part_bytes < st.min_part_bytes` 改为 `!is_final && part_bytes <= st.min_part_bytes` 后，第 13 号观察值出现反例。预期 1，实际 0，后置条件 0。模型中反转 Observed 判断也触发 ContractHolds 违规。原始源码未被更改。

## 复核

运行 `k run tests/e2e.k` 和 `k run verification/model.k`。正式复核使用 kense 主仓库的 [验证脚本](https://github.com/kense-labs/kense/blob/main/ecosystem/verify.py) 和 dmoka/skills 的 model-check-design 工具。
