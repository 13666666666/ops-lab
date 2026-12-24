# 故障笔记（Troubleshooting Notes）

> 记录格式：日期 | 现象 | 排查命令与思路 | 根因 | 解决 | 预防
> 每次实验环境出问题都记一条，积累排障案例库。

| 日期 | 现象 | 排查命令与思路 | 根因 | 解决 | 预防 |
| - | - | - | - | - | - |
| 2026-12-24 | VMware 库中启动 Vagrant 虚拟机报 "Could not open virtual machine ... File not found"，提示是否从库中移除 | 1. 查目录 `E:\ops-lab\.vagrant\machines\default\vmware_desktop`，目录在但已空；2. 跑 `vagrant status` 显示 `not created (vmware_desktop)` → 判定虚拟机文件（.vmx 与磁盘）已被删除，VMware 库里只剩失效条目 | 清理 `.vagrant` 目录时把磁盘上的虚拟机文件一并删掉了。知识点：`git rm --cached` 只解除 Git 追踪，不代表删除本地文件；反之删本地文件也不影响 Git 仓库内容 | 弹窗点 Remove 清掉死条目（只清库记录，不动真实文件）→ `vagrant up` 重建虚拟机，镜像 box 有本地缓存，约 2 分钟恢复 | ① `.vagrant` 目录只做 Git 解除追踪，不删磁盘文件；② 虚拟机本身可随时重建，真正需要保留的状态用 VMware 快照；③ 删除任何目录前先确认"里面是否有唯一副本" |
