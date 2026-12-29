# 命令速查表（Cheatsheet）

> 收录原则：只记亲手敲过、出过结果的命令。备注栏写踩过的坑。
> 维护规则：每完成一个大阶段，同步更新本表并推送仓库。

## Vagrant / 环境（阶段 0）

| 想干什么 | 命令 | 备注 |
|---|---|---|
| 启动虚拟机 | `vagrant up` | 首次会下载镜像；报 9922 连接拒绝 = VagrantVMware 服务没跑 |
| 进入虚拟机 | `vagrant ssh` | 进去后提示符变 `vagrant@vagrant`，vagrant 命令只能在宿主机用 |
| 挂起 / 恢复 | `vagrant suspend` / `vagrant resume` | 秒级恢复，内存状态冻结 |
| 关机 / 看状态 | `vagrant halt` / `vagrant status` | status 显示 not created = 虚拟机文件没了，up 重建 |
| 删除虚拟机 | `vagrant destroy` | 放心重建，Vagrantfile 就是图纸 |

## 文件与权限（阶段 1）

| 想干什么 | 命令 | 备注 |
|---|---|---|
| 看文件详细信息 | `ls -l 文件` | `-rw-r--r--` 读法：类型1位 + 属主/组/其他各3位；r=4 w=2 x=1 |
| 改权限（数字式） | `chmod 700 文件` / `chmod 755 文件` | 700=仅属主全权；755=可执行文件/目录标配 |
| 改权限（符号式） | `chmod u+x 文件` | "+" 是确保有，已有时不变化 |
| 创建多级目录 | `mkdir -p ~/practice/docs` | -p 连父目录一起建 |
| 写入一行文本 | `echo "内容" > 文件` | > 是覆盖，>> 是追加 |
| 比较文件差异 | `diff a文件 b文件` | sed -i 修改前后用它核对 |
| 查目录内文件数 | `wc -l 文件` | 也可数日志行数 |

## 用户与组（阶段 1）

| 想干什么 | 命令 | 备注 |
|---|---|---|
| 看所有用户 | `cat /etc/passwd` | 格式：名:x:UID:GID:描述:家目录:shell；x=密码在shadow |
| 看加密密码 | `sudo cat /etc/shadow \| grep 用户` | $6$=SHA-512；每行9个字段管密码策略 |
| 建用户带家目录 | `sudo useradd -m -s /bin/bash opsuser` | 忘了 -m 就没有家目录，新手高频坑 |
| 切换用户 | `sudo su - opsuser` | 带 - 才加载完整环境（换家目录）；whoami 验证 |
| 看 sudo 审计 | `sudo grep "COMMAND" /var/log/auth.log` | 每次 sudo 都留痕：谁在哪执行了什么 |

## 进程管理（阶段 1）

| 想干什么 | 命令 | 备注 |
|---|---|---|
| 看所有进程 | `ps aux` | 关键列：PID、%CPU、%MEM、RSS(真实内存)、STAT |
| 树状看父子关系 | `ps -ef --forest` / `pstree` | sshd 模型：root 主进程 fork 子进程处理连接 |
| 找指定进程 | `pgrep -a sleep` | 比 ps+grep 干净，不会匹配到自己 |
| 礼貌终止 | `kill PID` | 默认 SIGTERM，进程可清理现场；生产永远先 TERM |
| 强杀 | `kill -9 PID` | 只在 TERM 无效时用 |
| 冻结 / 解冻 | `kill -STOP PID` / `kill -CONT PID` | STAT 变 T 再变回 S；PID 不变，冻结≠死亡 |
| 实时监控 | `top` | 1=分核显示 M=内存排序 P=CPU排序 q=退出 |
| 看负载 | `uptime` / top 顶栏 | load ≈ 核数为满载；2核机器长期>2 要排查 |

**STAT 状态速记**：R运行 S睡眠(日常) D不可中断(等IO，kill -9也没用) T停止 Z僵尸(锅在父进程，杀父进程才解决)

## 文本三剑客（阶段 1）

| 想干什么 | 命令 | 备注 |
|---|---|---|
| 按关键词找行 | `grep "404" access.log` | grep 不理解语义，奇怪的命中先想"这行谁写的" |
| 只看命中行数 | `grep -c "401" 文件` | 量化问题最快路径 |
| 反向排除 | `grep -v " 200 " 文件` | **引号和文件名之间必须有空格**，否则拼成新参数卡住等输入（Ctrl+C 救） |
| 多条件正则 | `grep -E " (401\|403\|500) " 文件` | -E 支持扩展正则 |
| 排除自身 | `ps aux \| grep [s]leep` | [s]leep 不匹配 "[s]leep"，grep 不会扫到自己 |
| 取某列 | `awk '{print $1}' 文件` | $1第一列 $9第九列 $0整行；默认按空白切列 |
| 按列精确过滤 | `awk '$9 == 401' 文件` | 比按字符串 grep 精确 |
| 累加某列 | `awk '{s+=$10} END {print s}' 文件` | END 块最后执行，算总量的标准姿势 |
| 按列分组计数 | `awk '{c[$1]++} END {for(i in c) print i, c[i]}' 文件` | 日志分析核心命令：按IP统计请求数 |
| 替换（显示层） | `sed 's/旧/新/g' 文件` | 不加 g 只换每行第一个；不写文件 |
| 截取行 | `sed -n '5,10p' 文件` | -n 关闭默认输出，p 才打印 |
| 删除匹配行 | `sed '/ 200 /d' 文件` | 同样只改显示 |
| 真改文件 | `cp 文件 文件.bak && sed -i 's/旧/新/' 文件` | -i 前必备份，diff 核对 |
| 【巡检管道】按IP统计异常请求 | `grep -v " 200 " 文件 \| awk '{c[$1]++} END {for(i in c) print i,c[i]}' \| sort -k2 -rn` | grep筛行→awk聚合→sort排序，排最前的优先查 |
| 按第2列排序 | `sort -k2 -rn` | **坑**：直接 `sort -rn` 会拿行首的 IP 前缀数字（192/172/10）排序而不是次数！-k2 指定按第2列 |

## 磁盘与挂载（阶段 1）

| 想干什么 | 命令 | 备注 |
|---|---|---|
| 看磁盘/分区/挂载树 | `lsblk` | sda/sdb 是盘，TYPE=lvm 是逻辑卷，MOUNTPOINTS 空的=没挂载 |
| 看文件系统类型和UUID | `lsblk -f` / `sudo blkid /dev/sdb1` | fstab 必须用 UUID，设备名可能变 |
| 交互式分区 | `sudo fdisk /dev/sdb` | n新建 p主分区 1号 回车×2 w写入；完成后出现 sdb1 |
| 格式化 | `sudo mkfs.ext4 /dev/sdb1` | **顺序死规定：分区→格式化→挂载**；跳过格式化直接 mount 报 bad superblock |
| 临时挂载 | `sudo mount /dev/sdb1 /data` | 重启即失效 |
| 写开机自动挂载 | `echo 'UUID=xxx /data ext4 defaults 0 2' \| sudo tee -a /etc/fstab` | 写错 fstab 会导致开机卡死，必须先验证再重启 |
| 安全验证 fstab | `sudo umount /data && sudo mount -a && df -h /data` | mount -a 模拟开机挂载，不用重启；findmnt --verify 做官方校验 |
| 看空间 | `df -h /data` | inode 概念：每个文件占一个，文件数上限 |

## systemd 服务管理（阶段 1）

| 想干什么 | 命令 | 备注 |
|---|---|---|
| 看服务体检报告 | `systemctl status 服务名` | Loaded(enabled=自启) / Active(活着?) / Main PID / CGroup 进程树 |
| 只问活着吗 | `systemctl is-active 服务名` | 脚本里判断服务状态的轻量方式 |
| 列出运行中的服务 | `systemctl list-units --type=service --state=running` | 现代排障第一步先看谁在跑 |
| 造服务三件套 | 脚本 → /etc/systemd/system/xxx.service → daemon-reload → enable --now | enable=建符号链接进 target.wants/，--now=顺便启动 |
| 改了 unit 文件 | `sudo systemctl daemon-reload` | 不重载 systemd 用的还是内存旧配置 |
| 启动/停止/重启 | `systemctl start/stop/restart 服务名` | stop 会把 CGroup 里全部子进程干净收掉 |
| 看服务日志 | `sudo journalctl -u 服务名 -n 10 --no-pager` | -f 实时跟踪；排障第二件套 |
| 自愈重启语义 | `Restart=on-failure` | **坑**：SIGTERM/INT/HUP/PIPE 算"体面死亡"不触发重启；SIGKILL 才算意外会拉起。要永远活着用 Restart=always |
| 服务杀不死？ | `sudo kill -9 主PID` | 普通用户 kill root 的进程报 Operation not permitted；只杀 Main PID 才是杀服务，杀 sleep 子进程服务无恙 |

**unit 文件三段结构**：[Unit] 描述+依赖（After=network.target）→ [Service] 启动方式（ExecStart/Restart）→ [Install] 装到哪（WantedBy=multi-user.target）

## Nginx 与反向代理（阶段 2）

| 想干什么 | 命令 | 备注 |
|---|---|---|
| 安装 | `sudo apt update && sudo apt install nginx -y` | update 只刷新软件索引不升级；install 才装 |
| 验证监听 | `sudo ss -tlnp \| grep :80` | 不加 sudo 看不到进程名；0.0.0.0=IPv4所有网卡，[::]=IPv6 |
| 改配置 | `/etc/nginx/sites-available/default`（sites-enabled 里是指向它的软链） | available 放配置、enabled 放链接，声明与生效分离 |
| 改后必查 | `sudo nginx -t` | 语法检查，相当于 fstab 的 mount -a，不通过绝不全 reload |
| 平滑生效 | `sudo systemctl reload nginx` | master 重读配置新老 worker 平滑交接零中断；restart 会断流，日常用 reload |
| 配置反向代理 | `proxy_pass http://127.0.0.1:8080;` + 三行 proxy_set_header | X-Real-IP/X-Forwarded-For 把真实访客 IP 捎给后端，多级代理取真实 IP 的标准答案 |
| 实时看日志 | `tail -f /var/log/nginx/access.log` | -f 跟随；favicon.ico 404 是正常噪音 |
| 统计访客 | `awk '{print $1, $9}' access.log \| sort \| uniq -c` | uniq -c 只对相邻行去重，sort 必须在前 |
| 配负载均衡池 | `upstream 池名 { server 127.0.0.1:8080; server 127.0.0.1:8081; }` + `proxy_pass http://池名;` | 默认 round-robin 轮询；同一份代码跑两个实例=两个 systemd 服务(端口不同) |
| 节点挂了会怎样 | 无需配置，Nginx 自动摘除 | 连接失败→标记节点→请求自动重试到健康节点(用户无感)；max_fails/fail_timeout 控制标记策略；恢复后自动回归 |
| 单后端 vs 多后端 | 单个挂=502，多个挂一个=无感 | 502 和无感知的差别就是"有没有冗余"——单点是事故，冗余是自愈 |

**Nginx 架构**：1 master(root，读配置管 worker) + N worker(www-data，N=CPU核数，真正处理请求) —— 权限最小化 + 热加载

## 日志轮转 logrotate（阶段 2）

| 想干什么 | 命令 | 备注 |
|---|---|---|
| 看现有轮转配置 | `cat /etc/logrotate.d/nginx` | daily/rotate 14/compress/missingok/notifempty；postrotate 里 kill -USR1 是灵魂 |
| 干跑预览 | `sudo logrotate -d 配置文件` | 只打印打算做的事不真做，高危操作先看剧本 |
| 强制轮转一次 | `sudo logrotate -f 配置文件` | 轮转后 ls 看产物：access.log.1 + 新空日志 |
| 验证轮转后还在写 | `curl localhost` 后 `tail access.log` | 新请求进新日志 = postrotate 的 USR1 生效 |

**USR1 的作用**：Nginx 会一直往旧文件描述符写，必须发 USR1 让它重开日志文件，否则轮转了它还写进改名后的旧文件。`delaycompress` = 最近一份旧日志先不压缩，方便直接排查。

## Shell 脚本与定时任务（阶段 2）

| 想干什么 | 命令 | 备注 |
|---|---|---|
| 打包目录 | `tar -czf 目标.tar.gz 目录1 目录2` | "Removing leading '/'" 提示无害（解包时不覆盖绝对路径）|
| 保留最近 N 份 | `ls -1t 目录/backup-*.tar.gz \| tail -n +$((N+1)) \| xargs -r rm -v` | tail -n +8 = 从第8行开始取；**文件总数必须 > N 才会触发删除**；-r = 空输入不执行 |
| 造假数据测试 | `touch -d "10 days ago" 文件` | 不敢测的清理逻辑等于没写 |
| 写 crontab | `echo "0 2 * * * 命令 >> /var/log/xx.log 2>&1" \| sudo crontab -` | **crontab - 是整体替换**，喂空输入=清空全部任务（事故教训）；追加用 `(sudo crontab -l; echo 行) \| sudo crontab -`，读写同身份 |
| crontab 五字段 | `分 时 日 月 周` | 0 2 * * * = 每天 02:00；* * * * * = 每分钟 |
| 验证 cron 触发 | 临时改 `* * * * *` → sleep 70 → tail 日志 → 改回 | 不用真等到凌晨；**定时任务必须重定向留痕**，cron 没有屏幕，输出不收就丢 |
| 脚本防呆 | `set -u` 开头 | 用到未定义变量立刻报错，避免静默跑歪 |
| 用到哪个盘 | 备份放 `/data/backup` | 数据盘和系统盘分离，重装系统备份还在 |

## 排障与习惯

| 场景 | 要点 |
|---|---|
| No such file or directory | 先 `pwd` 看自己在哪，再 `ls` 看目标路径——高频第一原因 |
| 命令不报错但卡住 | 在等你输入，Ctrl+C 退出；检查是否漏了文件参数 |
| 尖括号占位符 | 文档里的 `<PID>`、`<文件>` 是填空题，别连括号敲 |
| Git 清追踪不删文件 | `git rm -r --cached 目录`；直接删磁盘文件会坏环境（血的教训） |
| 安全软件拦服务 | 服务创建/证书删除报 Access denied，先退 360 再试（血泪教训） |
| 服务卸载后立刻重装失败 | Windows 服务删除延迟生效，重启再装 |
| 查文档 | `命令 --help` 快查；`man 命令` 看全；忘了就查，不丢人 |
