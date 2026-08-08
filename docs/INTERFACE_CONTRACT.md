# 软件接口契约

机器可读版本见 [`contracts/companion-v1.yaml`](../contracts/companion-v1.yaml)。

## 1. 约定

- ROS 算法层使用 ENU 世界坐标和 FLU 机体坐标。
- 长度为米，时间为秒，角度在消息中使用弧度。
- 所有传感器、里程计、路径和轨迹必须携带时间戳与 frame。
- NED/FRD 只在 MAVROS/飞控边界出现。
- OrangePi 不拥有 Pixhawk 串口。

## 2. TF 树

```text
map
└── odom
    └── base_link
        ├── imu_link
        ├── camera_left_link
        │   └── camera_left_optical_frame
        └── camera_right_link
            └── camera_right_optical_frame
```

`odom → base_link` 同一时刻只能有一个最终状态估计发布者。

## 3. 输入接口

| Topic | 类型 | 来源 |
| --- | --- | --- |
| `/mavros/state` | `mavros_msgs/msg/State` | BlueOS → MAVROS |
| `/mavros/local_position/pose` | `geometry_msgs/msg/PoseStamped` | Pixhawk估计状态 |
| `/sensors/camera/left/image_raw` | `sensor_msgs/msg/Image` | 左相机驱动 |
| `/sensors/camera/left/camera_info` | `sensor_msgs/msg/CameraInfo` | 左相机标定 |
| `/sensors/camera/right/image_raw` | `sensor_msgs/msg/Image` | 右相机驱动 |
| `/sensors/camera/right/camera_info` | `sensor_msgs/msg/CameraInfo` | 右相机标定 |
| `/sensors/imu/data` | `sensor_msgs/msg/Imu` | 直连IMU或经验证的适配器 |

相机和IMU使用 SensorDataQoS：Best Effort、Volatile、Keep Last 5。

## 4. 算法输出

| Topic | 类型 | 唯一职责 |
| --- | --- | --- |
| `/perception/detections` | `vision_msgs/msg/Detection2DArray` | 图像检测结果 |
| `/localization/visual_odometry` | `nav_msgs/msg/Odometry` | 视觉里程计候选 |
| `/localization/odometry` | `nav_msgs/msg/Odometry` | 最终融合状态 |
| `/planning/path` | `nav_msgs/msg/Path` | 几何路径 |
| `/planning/trajectory` | `trajectory_msgs/msg/MultiDOFJointTrajectory` | 时间化轨迹 |

## 5. 控制输出

只有安全控制适配器可以发布：

| Topic | 类型 |
| --- | --- |
| `/mavros/setpoint_raw/local` | `mavros_msgs/msg/PositionTarget` |

安全控制适配器至少检查：

- MAVROS连接与飞控模式；
- 状态估计新鲜度；
- 轨迹时间戳和连续性；
- 深度、速度、加速度和偏航速度上限；
- 上游规划节点失联；
- 输出频率不足或过高。

适配器不负责绕过飞控检查或自动解锁。

## 6. 外部里程计写入

当前组织固定的 MAVROS 2.14.0 精简基线没有包含 odometry 插件，因此现行契约中不存在“OrangePi里程计写回Pixhawk”的可用 topic。

`/mavros/odometry/out` 只作为恢复官方 odometry 插件后的候选入口，不能在当前系统中使用。Phase 4 必须先完成以下工作：

1. 对照固定的 MAVROS 源码恢复或实现 odometry 插件；
2. 确认 ROS topic 与 MAVLink `ODOMETRY` 的字段映射；
3. 验证 ENU/FLU 与 NED/FRD 转换；
4. 验证 `frame_id`、`child_frame_id`、时间戳和协方差；
5. 通过 SITL、实际 BlueOS 链路和 Pixhawk 实机测试；
6. 再把候选接口升级为现行契约。

## 7. 版本管理

不兼容修改必须升级 `contract_id`。新增可选 topic 可以保持主版本，但必须提供默认关闭行为和记录迁移说明。
