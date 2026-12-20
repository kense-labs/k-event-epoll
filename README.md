# k-event-epoll

K1083 · 事件队列后端 · **v0.1.0** · K `>=0.8.5` · [MIT](LICENSE) · [生态目录](https://github.com/kense-labs/kense/tree/main/ecosystem)

epoll 事件队列后端模型，校验句柄注册表与代次令牌，撤销旧句柄后绝不把过期事件送达新注册者。

## 架构与安装

根门面 [`event_epoll.k`](event_epoll.k) 暴露公开类型与 API，核心实现隔离在 [`internal/`](internal/) 目录。

在消费项目运行以下命令安装并锁定兼容版本，随后在源码中 `import event_epoll;`：

```sh
k add kense-labs/k-event-epoll --version "^0.1.0"
k lock
k audit
```

## 本地验证与版本演进

[实现](event_epoll.k) · [端到端测试](tests/e2e.k) · [形式化验证与反例](verification/README.md) · [变更日志](CHANGELOG.md)

```sh
k task ci
# 或分步执行：
k install --locked --offline
k test --locked --offline
k verify
k build --locked --offline
k publish --dry-run
```

验证域：fd 注册状态、代次匹配与关注事件掩码共 48 组事件轮询校验。

[设计](DESIGN.md)、[接口草案](API.md)与[验收规划](ACCEPTANCE.md)保留立项约定；版本演进遵循 [SemVer 2.0.0](https://github.com/kense-labs/kense/blob/main/ecosystem/VERSIONING.md)。
