# 硬件与系统基线

## 1. v1 目标板

首个 profile 固定为 Orange Pi 5 Plus：

| 项目 | v1 候选 |
| --- | --- |
| SoC | Rockchip RK3588 |
| CPU 架构 | arm64 / aarch64 |
| 内存 | 16 GiB 推荐；8 GiB 作为最低候选 |
| 系统盘 | NVMe SSD |
| 有线网络 | 千兆或 2.5G Ethernet，实机确认使用端口 |
| 相机 | 首阶段使用标准 UVC/V4L2 双目或两个同步相机 |
| 飞控链路 | Ethernet → Raspberry Pi BlueOS，不直连 Pixhawk 串口 |

官方板卡资料：[Orange Pi 5 Plus](https://www.orangepi.org/html/hardWare/computerAndMicrocontrollers/service-and-support/Orange-Pi-5-plus.html)

## 2. 软件候选

- Ubuntu Server 24.04 arm64；
- ROS 2 Jazzy；
- Cyclone DDS；
- MAVROS；
- GStreamer、OpenCV 和 `image_pipeline`；
- MCAP；
- RKNN Runtime、librga 和 Rockchip MPP。

Ubuntu 24.04 与 ROS 2 Jazzy 的 arm64 用户态是候选基线，不等于 Orange Pi BSP 已经验证。正式发布必须同时锁定：

- 基础镜像 URL 与 SHA-256；
- bootloader；
- kernel 与 config；
- device tree；
- RKNN 内核驱动与用户态 runtime；
- RGA 驱动与 librga；
- MPP 驱动与用户态库。

## 3. 存储原则

NVMe 保存：

- 系统和只读软件版本；
- 容器/算法包；
- 有上限的运行日志与 MCAP；
- 可回滚的上一版本。

不得保存：

- 未限制增长的日志；
- 无清单的大型模型副本；
- 明文生产凭据；
- 唯一且不可恢复的实验数据。

## 4. 供电与散热门禁

实机验收至少记录：

- 空闲、视频、NPU推理和里程计负载下的输入电压与峰值功耗；
- CPU/NPU温度与降频状态；
- NVMe温度；
- 相机、网络和存储同时运行时的稳定性；
- 突然断电后的文件系统检查与自动恢复。

没有这些数据前，profile 保持 `candidate`。

## 5. 后续板型

未来增加 Orange Pi 5B、5 Pro 或其他 RK3588 板卡时，新建独立 profile。公共 ROS 接口不因板卡改变；bootloader、device tree、供电、网口、相机和加速器设备节点属于 profile。
