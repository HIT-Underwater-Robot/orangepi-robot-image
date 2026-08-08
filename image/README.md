# 镜像构建区

当前目录只保存构建输入清单，不提供尚未验证的“一键烧写”脚本。

在增加构建脚本前必须先完成：

1. 确认 Orange Pi 5 Plus 基础镜像的长期可访问来源；
2. 下载后记录文件大小和 SHA-256；
3. 记录 bootloader、kernel、device tree 和 firmware 来源；
4. 确认再分发许可证；
5. 在专用测试介质上完成启动与恢复测试。

构建脚本必须接收明确的源镜像路径与摘要，禁止下载或使用 `latest`。

## Manifest

- `manifests/base-packages.txt`：主机基础工具；
- `manifests/ros-jazzy-packages.txt`：ROS 2 公共运行时。

这些清单目前是功能清单，不是带版本的发布锁。第一个可烧写版本必须生成最终包版本、容器 digest 和 SBOM。
