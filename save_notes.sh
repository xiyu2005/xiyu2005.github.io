#!/bin/bash
set -euo pipefail
export PATH="/usr/bin:/bin:/usr/sbin:/sbin:/opt/homebrew/bin:/usr/local/bin"
export GIT_TERMINAL_PROMPT=0
site="$(cd "$(dirname "$0")" && pwd -P)"
src="$(cd "$site/../.." && pwd -P)/大学资料.nosync"
dest="$site/content"
lock="$site/.git/notes-sync.lock"
stage=检查目录
finish() {
  result=$?
  if [[ $result != 0 ]]; then echo "$(date) 同步失败，阶段 ${stage}，退出码 $result" >&2; fi
  if [[ ${locked:-no} == yes ]]; then rmdir "$lock" || true; fi
}
trap finish EXIT
echo "$(date) 开始自动同步"
for repo in "$src" "$site"; do
  [[ -d "$repo/.git" && ! -L "$repo" && "$(git -C "$repo" symbolic-ref --short HEAD)" == main ]] || { echo "请检查 $repo 的路径和 main 分支"; exit 1; }
done
[[ -s "$src/index.md" && -d "$dest" && ! -L "$dest" && ! -e "$dest/.git" && -f "$site/quartz.config.ts" ]] || { echo "源首页或网站目录异常，停止镜像"; exit 1; }
mkdir "$lock" || { echo "同步正在运行或锁未释放 $lock"; exit 1; }
locked=yes
sync_repo() {
  cd "$1"
  git add -A -- .
  if git diff --cached --quiet HEAD --; then
    echo "$2 无新改动"
  else
    result=$?
    [[ $result == 1 ]] || exit "$result"
    git commit -m "$2: $(date)"
  fi
  git push origin HEAD:refs/heads/main
}
stage=备份笔记
sync_repo "$src" "Auto backup"
stage=镜像笔记
rsync -a --delete --exclude=.git --exclude=.github --exclude=.obsidian --exclude=.DS_Store "$src/" "$dest/"
stage=推送网站
sync_repo "$site" "Site Update"
echo "$(date) 备份及网站推送成功，网页部署结果请查看 GitHub Actions"
