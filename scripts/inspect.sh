#!/bin/bash
# 巡检脚本：磁盘/内存/负载/关键服务，异常标警告
set -u
THRESH_DISK=80
THRESH_LOAD=2
SERVICES="nginx backend cron"

echo "===== 巡检 $(date '+%F %T') ====="

echo "--- 磁盘 ---"
df -hP | grep -vE 'tmpfs|udev|loop|vagrant-mounts' | tail -n +2 | while read -r fs size used avail pct mount; do
    num=${pct%\%}                                # 去掉百分号，留下数字
    if [ "$num" -ge "$THRESH_DISK" ]; then
        echo "  [警告] $mount 使用率 $num%"
    else
        echo "  正常  $mount $pct"
    fi
done

echo "--- 内存 ---"
free -m | awk '/Mem:/ {pct=int($3*100/$2); print "  使用率 " pct "%"; if (pct>=85) print "  [警告] 内存超 85%"}'

echo "--- 负载 ---"
load=$(awk '{print $1}' /proc/loadavg)
if awk "BEGIN{exit !($load >= $THRESH_LOAD)}"; then
    echo "  [警告] load=$load 超过 $THRESH_LOAD"
else
    echo "  正常  load=$load"
fi

echo "--- 服务 ---"
for svc in $SERVICES; do
    if systemctl is-active --quiet "$svc"; then
        echo "  正常  $svc"
    else
        echo "  [警告] $svc 未运行"
    fi
done

echo "===== 巡检结束 ====="
