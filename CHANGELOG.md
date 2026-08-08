# Changelog

本项目遵循语义化版本。未通过硬件验收的仓库状态不创建稳定镜像版本。

## Unreleased

### Added

- Orange Pi 5 Plus / RK3588 候选 profile；
- BlueOS、相机、视觉里程计、规划和控制边界；
- 分层镜像设计与阶段路线图；
- 只读硬件自检和仓库CI；
- UWSIM接口兼容约束；
- 实机验收手册与空白结果模板。

### Known limitations

- 尚未固定可再分发的基础镜像、kernel、BSP和SHA-256；
- 尚未生成可烧写镜像；
- 尚未在 Orange Pi 5 Plus 上运行；
- RKNN、RGA、MPP、相机、NVMe和BlueOS链路均未实机验证；
- 当前精简MAVROS基线未包含外部odometry插件；
- 视觉、里程计和规划算法尚未实现。
