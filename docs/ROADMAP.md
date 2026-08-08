# 路线图

路线图按“先底层契约，再算法，最后优化”推进。

## Phase 0：仓库与基线

- [x] 确定仓库边界和三层系统职责；
- [x] 建立 Orange Pi 5 Plus 候选 profile；
- [x] 建立 ROS、TF、规划和控制接口契约；
- [x] 建立只读硬件自检和 CI 骨架；
- [x] 建立不预填结果的实机验收模板；
- [ ] 固定基础镜像、kernel、BSP URL 和 SHA-256；
- [ ] 生成第一份可重复的 `base` 镜像；
- [ ] 完成网络、NVMe、断电恢复和温度基础验收。

## Phase 1：BlueOS与数据记录

- [ ] MAVROS通过 BlueOS MAVLink Endpoint 连接；
- [ ] OrangePi不直连Pixhawk串口；
- [ ] Cyclone DDS配置与网络隔离；
- [ ] MCAP记录和版本manifest；
- [ ] BlueOS网络断开与恢复测试。

## Phase 2：视觉输入

- [ ] 单目UVC/V4L2驱动和标定；
- [ ] 双目同步、左右CameraInfo和TF；
- [ ] `image_proc`校正与CPU参考管线；
- [ ] 丢帧、时间戳和带宽统计；
- [ ] UWSIM相同接口回放。

## Phase 3：硬件加速与检测

- [ ] 固定 RKNN、RGA、MPP 版本；
- [ ] CPU与RKNN推理后端使用相同输出契约；
- [ ] 模型包、许可证、SHA和正确性样例；
- [ ] 温度、功耗、吞吐和延迟报告；
- [ ] 检测节点默认关闭，可按profile启用。

## Phase 4：里程计

- [ ] 双目匹配CPU基线；
- [ ] 视觉里程计CPU基线；
- [ ] IMU与视觉状态估计；
- [ ] 协方差、超时和重定位行为；
- [ ] 恢复并验证当前精简MAVROS缺失的odometry插件；
- [ ] 仿真真值只用于评价；
- [ ] 真机数据集回放与水池验证。

## Phase 5：运动规划

- [ ] 简单航点和直线路径；
- [ ] `nav_msgs/Path`到时间化六自由度轨迹；
- [ ] 轨迹跟踪与安全控制适配器；
- [ ] 指令限幅、超时和里程计失效测试；
- [ ] 再评估障碍物规划和复杂巡检。

## Phase 6：发布与维护

- [ ] `base`、`perception`、`research`变体；
- [ ] GitHub Release、SHA-256、SBOM和恢复说明；
- [ ] A/B或等价应用层回滚；
- [ ] Orange Pi 5B/5 Pro等新profile；
- [ ] 长期运行与定期安全更新。

成像声呐和声呐里程计不在当前路线图中。
