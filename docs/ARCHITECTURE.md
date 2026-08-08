# 系统架构

## 1. 设计目标

本仓库生成的镜像是水下机器人“板载计算层”，目标是让视觉、状态估计和运动规划可以在仿真与真机之间复用，同时不侵入 Pixhawk 的实时控制边界。

系统优先级依次为：

1. 接口稳定；
2. 故障可隔离；
3. 构建可复现；
4. 数据可追溯；
5. 算法可替换；
6. 性能优化。

## 2. 三层控制结构

```text
Pixhawk / ArduSub
├── 实时姿态、深度和推进器闭环
├── 解锁、模式和失效保护
└── 最终安全边界

Raspberry Pi / BlueOS
├── Pixhawk 串口唯一所有者
├── MAVLink 路由、QGC、日志和视频入口
└── OrangePi 网络接入点

Orange Pi / 本仓库镜像
├── 直连相机和其他计算传感器
├── 视觉检测与图像处理
├── 视觉/融合里程计
├── 运动规划与轨迹跟踪
└── 经过约束的 MAVROS 控制适配
```

OrangePi 下线不应破坏 BlueOS 到 Pixhawk/QGC 的基础链路。

## 3. OrangePi 内部分层

```text
设备驱动层
  ├── V4L2 / GStreamer
  ├── RKNN / RGA / MPP
  └── 网络与时间同步
          ↓
适配层
  ├── BlueOS MAVLink → MAVROS
  ├── 相机 → sensor_msgs
  └── 硬件状态 → diagnostics
          ↓
算法层
  ├── 视觉检测
  ├── 双目与视觉里程计
  └── 状态估计
          ↓
决策层
  ├── 任务目标
  ├── 路径/轨迹规划
  └── 轨迹跟踪
          ↓
安全控制适配器
          ↓
MAVROS → BlueOS → Pixhawk
```

规划器不得了解 MAVLink 字段和飞控端口；硬件驱动不得包含任务逻辑。

## 4. 数据与控制边界

- 连续传感器和状态使用 ROS topic。
- 短时配置查询使用 ROS service。
- 可取消的长时任务使用 ROS action。
- 路径和轨迹是规划输出，不是飞控命令。
- 只有安全控制适配器可以写 MAVROS setpoint。
- 所有控制输入都必须有时间戳、新鲜度检查和失效行为。

## 5. 仿真与真机

仿真和真机共享：

- 相同 ROS 消息类型；
- 相同 topic、frame 和单位；
- 相同 OrangePi bringup；
- 相同算法配置结构；
- 相同 MCAP 记录清单；
- 相同控制适配器。

只替换两类入口：

- `BlueOS MAVLink Endpoint` 在仿真中由等价网关提供；
- 真实相机驱动在仿真中由 Gazebo 传感器适配器提供。

## 6. 当前不做的内容

- 不把 Gazebo、ArduSub SITL 或 UWSIM 打入板载镜像。
- 不在基础镜像中固化任务专用模型权重。
- 不实现成像声呐与声呐里程计。
- 不让 OrangePi 自动解锁飞控。
- 不用 x86 仿真性能替代 RK3588 实机性能结论。
