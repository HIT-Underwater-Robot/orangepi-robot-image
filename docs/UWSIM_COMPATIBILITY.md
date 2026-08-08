# UWSIM 兼容约束

UWSIM 仓库由其维护者独立演进。本仓库只维护 OrangePi 侧必须遵守的接口。

## 1. 仿真入口

仿真必须提供与真机等价的两类入口：

1. BlueOS 等价 MAVLink 网络端点；
2. 与真实驱动相同消息、topic、frame、QoS和时间语义的传感器端点。

OrangePi bringup 不得识别 Gazebo、SITL 专用端口或 `/sim/truth/*`。

## 2. 真值

Gazebo真值只用于评价。OrangePi算法域禁止出现：

```text
/sim/truth/*
/rov/ground_truth/*
```

仿真维护者应使用独立 ROS domain 或显式白名单桥接，防止算法意外订阅真值。

## 3. 相同构件

仿真应运行与目标镜像相同版本的 OrangePi ROS overlay 或相同容器 digest，不能在 UWSIM 中复制一份算法源码。

允许变化的只有：

- `use_sim_time`；
- BlueOS/MAVLink网络地址；
- 传感器驱动后端；
- 硬件加速后端；
- 记录和调试开关。

## 4. 性能边界

x86 UWSIM 验证接口、算法正确性和故障行为；RK3588 实机验证：

- RKNN/RGA/MPP正确性；
- 推理和里程计延迟；
- CPU/NPU/内存占用；
- 温度、降频和功耗；
- 相机同步、丢帧和长期稳定性。

仿真实时因子不能替代板载性能结论。

## 5. 最小联调场景

- OrangePi连接/断开时，BlueOS到QGC和Pixhawk链路保持工作；
- BlueOS网络丢包或断开时，安全控制适配器停止发送陈旧目标；
- 左/右相机丢帧时，双目和里程计输出变为无效而非继续伪造；
- 里程计超时后，规划与控制链停止；
- MCAP同时记录原始输入、算法输出、飞控状态和版本清单；
- 评价程序使用真值比较误差，但算法不能访问真值。
