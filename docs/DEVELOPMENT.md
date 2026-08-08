# 开发方法

## 1. 环境

文档、profile和脚本可以在 WSL 或普通 Linux 主机开发。镜像构建和硬件测试必须在 Linux 环境完成；RKNN/RGA/MPP验收必须在目标 Orange Pi 上完成。

## 2. 本地检查

```bash
make validate
shellcheck scripts/*.sh
```

在目标板上运行：

```bash
./scripts/doctor.sh
./scripts/doctor.sh --strict
```

自检脚本不会安装软件、修改配置或加载内核模块。

## 3. 分支和提交

- 从 `main` 创建 `agent/<task>` 或开发者命名的功能分支；
- 一个提交只完成一个逻辑目的；
- 不把镜像、模型、MCAP、凭据和构建缓存加入 Git；
- PR明确列出实际执行的检查；
- 没有实机测试时必须写明 `hardware not tested`。

## 4. 第三方依赖

引入依赖前记录：

- 项目主页和源码仓库；
- 版本、tag或commit；
- 许可证；
- arm64与ROS版本支持；
- 是否依赖特定kernel/BSP；
- 构建或下载摘要；
- CPU参考后端；
- 卸载和回滚方法。

禁止在镜像构建过程中使用未固定的 `main`、`master` 或 `latest`。

## 5. 完成标准

任何镜像层变更至少应回答：

1. 改变了哪个层？
2. 是否改变板级驱动、公共接口或数据格式？
3. 如何验证？
4. 如何回滚？
5. 对现有发布的存储、内存、启动时间和安全有什么影响？
