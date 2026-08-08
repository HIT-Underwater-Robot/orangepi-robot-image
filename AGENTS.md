# AI Contribution Guide

本文件帮助后续智能体和开发者在不破坏底层边界的前提下继续维护仓库。

## 开始工作前

1. 阅读 `README.md`。
2. 阅读 `docs/ARCHITECTURE.md`、`docs/INTERFACE_CONTRACT.md` 和 `docs/ROADMAP.md`。
3. 检查当前分支、`git status -sb` 和已有 PR。
4. 只修改当前任务需要的文件，不清理无关工作区内容。

## 不可破坏的边界

- Pixhawk 负责实时闭环、安全保护、解锁和失效保护。
- Raspberry Pi BlueOS 是 Pixhawk 串口的唯一所有者。
- OrangePi 只通过 BlueOS 的 MAVLink 网络端点访问飞控。
- 规划器不得直接发布 MAVROS setpoint；必须经过安全控制适配器。
- 算法不得依赖 UWSIM 真值话题。
- ROS 算法层使用 ENU/FLU；NED/FRD 转换只发生在 MAVROS/飞控边界。
- 成像声呐与声呐里程计不属于当前仓库范围。

## 开发规则

- 从接口、配置和测试开始，再增加算法实现。
- 板级差异放入 `profiles/`，不要散落到公共脚本中。
- 优先使用标准 ROS 消息；增加自定义消息前必须记录理由。
- 硬件加速后端必须保留可运行的 CPU 参考后端。
- 模型转换在开发机或 CI 完成；板载镜像只保留推理运行时。
- 所有外部源码、系统镜像、容器和模型必须固定版本或摘要。
- 禁止提交密码、SSH 私钥、WireGuard 私钥、设备唯一配置和生产证书。
- 禁止把大型镜像或模型权重提交到 Git。
- 不得声称未执行的硬件、热稳定、性能或水池测试已经通过。

## 变更层级

从低风险到高风险依次为：

1. 文档和接口说明；
2. profile、manifest 和只读检查；
3. 可重复的镜像构建；
4. ROS bringup 和 CPU 参考算法；
5. RKNN/RGA/MPP 硬件加速；
6. 里程计、规划和闭环控制；
7. 内核、设备树和 BSP。

修改第 6、7 层前必须有人类复核设计和实机测试计划。

## 最小验证

```bash
make validate
shellcheck scripts/*.sh
```

涉及真实板卡时还应执行：

```bash
./scripts/doctor.sh --strict
```

提交说明必须明确区分：已检查、已构建、已仿真、已上板、已水池测试。

## 当前下一步

当前仓库仍是 `scaffold`。合理的下一项工作是按 `docs/HARDWARE_ACCEPTANCE.md` 固定一份可追溯的 Orange Pi 5 Plus Ubuntu 24.04 基础镜像、内核和 BSP 来源，记录 SHA-256，然后实现不会包含凭据的可重复 rootfs 配置流程。不要直接跳到复杂视觉或规划算法。
