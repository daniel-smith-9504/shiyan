#!/bin/bash
# 等待 GitHub 设备授权完成，然后自动把本地所有提交推上去。
# 用法：bash tool/auto_push.sh
set -u
cd /workspace/kaiwu_lab

echo "[auto-push] 等待 GitHub 授权…"
for i in $(seq 1 90); do
  if gh auth status >/dev/null 2>&1; then
    echo "[auto-push] 授权成功，开始推送"
    git push -u origin main
    rc=$?
    if [ $rc -eq 0 ]; then
      echo "[auto-push] 推送完成"
      exit 0
    fi
    echo "[auto-push] 推送失败（rc=$rc），稍后重试"
    sleep 10
  fi
  sleep 10
done
echo "[auto-push] 等待超时，授权未完成"
exit 1
