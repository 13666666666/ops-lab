#!/bin/bash
# 备份网站目录与 Nginx 配置，按日期命名，保留最近 7 份
set -u                                   # 用到未定义变量立刻报错

BACKUP_DIR=/data/backup                  # 备份放你的数据盘
SRC="/var/www/html /etc/nginx"
KEEP=7

mkdir -p "$BACKUP_DIR"
TARGET="$BACKUP_DIR/backup-$(date +%F).tar.gz"

if tar -czf "$TARGET" $SRC; then
    echo "[$(date '+%F %T')] OK: $TARGET ($(du -h "$TARGET" | cut -f1))"
else
    echo "[$(date '+%F %T')] FAIL: tar 打包失败"
    exit 1
fi

# 清理：列出所有备份按时间排序，跳过前 7 个，剩下的删掉
ls -1t "$BACKUP_DIR"/backup-*.tar.gz | tail -n +$((KEEP + 1)) | xargs -r rm -v
echo "[$(date '+%F %T')] cleanup done, keep $KEEP"
