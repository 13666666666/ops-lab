# 故障笔记（Troubleshooting Notes）

> 记录格式：日期 | 现象 | 排查命令与思路 | 根因 | 解决 | 预防
> 每次实验环境出问题都记一条，积累排障案例库。

| 日期 | 现象 | 排查命令与思路 | 根因 | 解决 | 预防 |
| - | - | - | - | - | - |
| 2026-12-24 | VMware 库中启动 Vagrant 虚拟机报 "Could not open virtual machine ... File not found"，提示是否从库中移除 | 1. 查目录 `E:\ops-lab\.vagrant\machines\default\vmware_desktop`，目录在但已空；2. 跑 `vagrant status` 显示 `not created (vmware_desktop)` → 判定虚拟机文件（.vmx 与磁盘）已被删除，VMware 库里只剩失效条目 | 清理 `.vagrant` 目录时把磁盘上的虚拟机文件一并删掉了。知识点：`git rm --cached` 只解除 Git 追踪，不代表删除本地文件；反之删本地文件也不影响 Git 仓库内容 | 弹窗点 Remove 清掉死条目（只清库记录，不动真实文件）→ `vagrant up` 重建虚拟机，镜像 box 有本地缓存，约 2 分钟恢复 | ① `.vagrant` 目录只做 Git 解除追踪，不删磁盘文件；② 虚拟机本身可随时重建，真正需要保留的状态用 VMware 快照；③ 删除任何目录前先确认"里面是否有唯一副本" |
| 2026-12-25 | 重启电脑后 vagrant up 报 "Failed to open TCP connection to 127.0.0.1:9922"；管理员重装服务报 "failed to create service"，重启后依旧 | 1. `Get-Service VagrantVMware` → Stopped；2. 直接 `certificate generate`（非提权）拿到真实报错：删除旧证书 Access is denied，且证书目录 `C:\ProgramData\hashicorp\vagrant-vmware-desktop` 存在 SYSTEM 生成的旧证书；3. 文件 ACL 正常、无进程占用 → 排查转向环境干扰 | ① 服务重启后未自启；② 重装时需重新生成证书，360 安全卫士静默拦截了对证书文件的删除/创建操作，导致安装流程卡死（表现为 "failed to create service"，极具误导性）；③ Windows 服务删除延迟生效（ERROR_SERVICE_MARKED_FOR_DELETE），卸载后立刻重装同名服务也会失败 | 退出 360 → 依次执行 `certificate generate` → `service install`（其报 "failed to start" 为超时假警报）→ `Start-Service VagrantVMware` → 端口 9922 恢复 → vagrant up 成功 | ① 服务类软件装在装有安全软件的机器上，创建/修改服务失败先排除拦截；② 报错文案常只报最后一步，用底层命令（如 certificate generate）拿真实错误；③ 服务卸载重装之间留出重启或等待句柄释放；④ 修复脚本把每步输出写入日志文件，便于回溯 |
