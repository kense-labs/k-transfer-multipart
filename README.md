# k-transfer-multipart

K0512 · 多段对象上传 · **v0.1.1** · K `>=0.8.5` · [MIT](LICENSE) · [生态目录](https://github.com/kense-labs/kense/tree/main/ecosystem)

对象存储多段上传状态机：按段号 1..16 管理分片、校验非末段最小尺寸、非零 ETag 及所有分段齐备后方允许完成。

## 架构与安装

根门面 [`transfer_multipart.k`](transfer_multipart.k) 暴露公开类型与 API，核心实现隔离在 [`internal/`](internal/) 目录。

在消费项目运行以下命令安装并锁定兼容版本，随后在源码中 `import transfer_multipart;`：

```sh
k add kense-labs/k-transfer-multipart --version "^0.1.1"
k lock
k audit
```

## 本地验证与版本演进

[实现](transfer_multipart.k) · [端到端测试](tests/e2e.k) · [形式化验证与反例](verification/README.md) · [变更日志](CHANGELOG.md)

```sh
k task ci
# 或分步执行：
k install --locked --offline
k test --locked --offline
k verify
k build --locked --offline
k publish --dry-run
```

验证域：段号范围、非末段最小分片边界、ETag 缺失与齐备完成校验组合。

[设计](DESIGN.md)、[接口草案](API.md)与[验收规划](ACCEPTANCE.md)保留立项约定；版本演进遵循 [SemVer 2.0.0](https://github.com/kense-labs/kense/blob/main/ecosystem/VERSIONING.md)。
