# HIT OrangePi Robot Image

面向 HIT ArduSub 系统的 OrangePi 板载计算基础镜像仓库。

> 当前成熟度：`scaffold`。仓库已经固定板型、系统分层和软件接口，但尚未发布经过 Orange Pi 5 Plus 实机验证的可烧写镜像。

## 仓库职责

本仓库负责：

- Orange Pi 5 Plus / RK3588 的基础系统与板级 profile；
- ROS 2、MAVROS、MCAP、OpenCV、GStreamer 和硬件加速运行时；
- 相机、视觉检测、里程计、运动规划与飞控适配的公共接口；
- 镜像构建、版本锁定、硬件自检、验收和发布说明。

本仓库不负责：

- ArduSub 实时控制与保护逻辑；
- BlueOS 网关源码；
- QGroundControl；
- UWSIM 物理仿真；
- 具体任务、科研模型权重和生产凭据；
- 成像声呐与声呐里程计。

## 系统位置

```text
QGC / 浏览器
      │
Raspberry Pi + BlueOS
      ├── Pixhawk / ArduSub
      └── Ethernet / MAVLink
                 │
Orange Pi 5 Plus + 本仓库镜像
      ├── 相机和其他直连传感器
      ├── 视觉检测
      ├── 视觉/融合里程计
      ├── 运动规划
      └── 安全控制适配器 → MAVROS → BlueOS
```

BlueOS 是 Pixhawk 串口的唯一所有者。OrangePi 不绕过 BlueOS 直接占用飞控串口。

## v1 技术候选

| 项目 | 候选基线 | 状态 |
| --- | --- | --- |
| 板卡 | Orange Pi 5 Plus / RK3588 | 待实机验收 |
| 内存 | 16 GiB 推荐，8 GiB 最低候选 | 待资源测试 |
| 系统盘 | NVMe SSD | 待掉电与恢复测试 |
| 主机系统 | Ubuntu Server 24.04 arm64 | 待 BSP 验证 |
| ROS | ROS 2 Jazzy + Cyclone DDS | 接口已确定 |
| 飞控接入 | BlueOS MAVLink Endpoint + MAVROS | 接口已确定 |
| NPU | RKNN Runtime | 待版本锁定与实测 |
| 图像加速 | RGA、MPP、GStreamer | 待版本锁定与实测 |

## 文档入口

建议依次阅读：

1. [系统架构](docs/ARCHITECTURE.md)
2. [硬件与系统基线](docs/HARDWARE_BASELINE.md)
3. [镜像分层](docs/IMAGE_LAYERS.md)
4. [软件接口契约](docs/INTERFACE_CONTRACT.md)
5. [UWSIM 兼容约束](docs/UWSIM_COMPATIBILITY.md)
6. [硬件验收手册](docs/HARDWARE_ACCEPTANCE.md)
7. [开发方法](docs/DEVELOPMENT.md)
8. [路线图](docs/ROADMAP.md)

## 当前可执行检查

```bash
make validate
./scripts/doctor.sh
```

`doctor.sh` 默认只读并只报告环境。只有在真实 Orange Pi 5 Plus 上进行验收时才使用 `--strict`。

## 发布原则

- 大型 `.img`、`.img.xz`、模型权重和容器导出包不进入 Git 历史。
- 可烧写镜像通过 GitHub Releases 发布，并附 SHA-256、SBOM、依赖锁和验收结果。
- 每个第三方组件保留原始许可证和固定版本。
- 未通过实机验收的内容只能标记为 `candidate`，不得标记为 `stable`。

项目自有脚本和文档采用 Apache-2.0 许可证，第三方内容按各自许可证使用。
