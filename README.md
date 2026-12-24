# ops-lab

运维求职练习项目：从零搭建 Linux → Docker → Kubernetes → CI/CD → 监控的完整实验环境。

## 环境

- 宿主机：Windows + VMware Workstation + Vagrant 2.4.9
- 虚拟机：Ubuntu 22.04（bento/ubuntu-22.04），2核2G，私有网络 192.168.56.10

## 使用方法

```bash
vagrant up      # 启动虚拟机
vagrant ssh     # 进入虚拟机
vagrant halt    # 关机
```

## 目录结构

- `Vagrantfile` — 虚拟机定义文件

## 学习路线

1. [x] 阶段 0：环境搭建
2. [ ] 阶段 1：Linux 基础 + 系统管理
3. [ ] 阶段 2：部署服务 + Shell 脚本
4. [ ] 阶段 3：Docker 化
5. [ ] 阶段 4：Kubernetes 集群
6. [ ] 阶段 5：CI/CD + 监控
7. [ ] 阶段 6：故障演练与沉淀
