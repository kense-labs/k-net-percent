# 有限域契约验证

- 实现提交 `adf1649f7e2c0dcbe2f146d845b55650bf264989`，工具 `k v0.8.5 (runtime 05df1a2ae2ee)`
- [端到端程序](../tests/e2e.k) 通过。验证范围为RFC 3986 网址百分号编码与严格解码，支持最大输出长度预算及无损往返校验。
- [独立判据及枚举](model.k) 生成 75 个观察值，期望为真的有 45 个，为假的有 30 个。
- 输入边界为非保留字符与需转义字节混合输入、输出容量边界与非法 % 序列解码。
- 契约文件 SHA-256 为 `72ea89d87f8bab28741e61312d10b57c102269a78851027ef1d010d9496fb4f4`。

## 结果

```text
states: 149 generated, 75 distinct, 0 left on queue, depth 2
actions (times enabled): Done=74 Evaluate=74
VERDICT: PASS
states: 151 generated, 76 distinct, 0 left on queue, depth 2
actions (times enabled): Done=75 Evaluate=75
VERDICT: PASS
```

TLC 穷举前 N−1 和全部 N 个观察值。每个编号由 K 测试程序的循环确定。每行包含编号、独立预期、实际判定与后置条件。模型校验判定相符且后置条件成立。检查对象是实际 K 代码在有限域内的结果表，不覆盖未枚举输入、真实并发交错、编译器正确性或外部服务行为。

## 反例

在临时副本把 `needed > max_out` 改为 `needed >= max_out` 后，第 0 号观察值出现反例。预期 1，实际 0，后置条件 0。模型中反转 Observed 判断也触发 ContractHolds 违规。原始源码未被更改。

## 复核

运行 `k run tests/e2e.k` 和 `k run verification/model.k`。正式复核使用 kense 主仓库的 [验证脚本](https://github.com/kense-labs/kense/blob/main/ecosystem/verify.py) 和 dmoka/skills 的 model-check-design 工具。
