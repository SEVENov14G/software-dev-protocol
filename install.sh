#!/usr/bin/env bash
# software-dev-protocol installer (macOS / Linux / WSL / Git Bash)
# Usage:
#   curl -fsSL https://raw.githubusercontent.com/SEVENov14G/software-dev-protocol/main/install.sh | bash
#   curl -fsSL ... | bash -s -- --tool claude
#   bash install.sh [--tool workbuddy|claude|project|auto] [--dir <target-dir>]
set -eu

REPO="SEVENov14G/software-dev-protocol"
NAME="software-dev-protocol"
# 下载基址：环境变量 SDP_BASE_URL 可覆盖；默认先试 Release 资产，失败自动回退到仓库内 dist 目录（raw）
BASE_URL="${SDP_BASE_URL:-https://github.com/${REPO}/releases/latest/download}"
FALLBACK_URL="${SDP_FALLBACK_URL:-https://raw.githubusercontent.com/${REPO}/main/dist}"
# 附加时间戳查询参数，避免中间代理/缓存返回过期的 404
CACHE_BUST="$(date +%s 2>/dev/null || echo 1)"
ZIP_URL="${BASE_URL}/${NAME}.zip?ts=${CACHE_BUST}"
SUMS_URL="${BASE_URL}/SHA256SUMS.txt?ts=${CACHE_BUST}"

TOOL="auto"
TARGET_OPT=""

usage() {
  cat <<EOF
用法: install.sh [--tool workbuddy|claude|project|auto] [--dir <目标目录>]
  --tool workbuddy  安装到 ~/.workbuddy/skills/${NAME}/（auto 时若存在 ~/.workbuddy 则选它）
  --tool claude     安装到 ~/.claude/skills/${NAME}/（auto 时若存在 ~/.claude 则选它）
  --tool project    安装到当前项目 ./.skills/${NAME}/（其它工具或沙箱兜底）
  --dir <目录>      直接指定技能目录（优先级最高）
EOF
}

while [ $# -gt 0 ]; do
  case "$1" in
    --tool)
      [ $# -ge 2 ] || { echo "--tool 缺少参数" >&2; usage; exit 2; }
      TOOL="$2"; shift 2 ;;
    --tool=*) TOOL="${1#*=}"; shift ;;
    --dir)
      [ $# -ge 2 ] || { echo "--dir 缺少参数" >&2; usage; exit 2; }
      TARGET_OPT="$2"; shift 2 ;;
    --dir=*) TARGET_OPT="${1#*=}"; shift ;;
    -h|--help) usage; exit 0 ;;
    *) echo "未知参数: $1" >&2; usage; exit 2 ;;
  esac
done

if [ -z "${HOME:-}" ]; then HOME="${USERPROFILE:-}"; fi
if [ -z "${HOME:-}" ] && [ -z "$TARGET_OPT" ]; then
  echo "无法确定主目录，请用 --dir 指定目标目录" >&2
  exit 1
fi

case "$TOOL" in
  workbuddy) TARGET="$HOME/.workbuddy/skills/$NAME" ;;
  claude)    TARGET="$HOME/.claude/skills/$NAME" ;;
  project)   TARGET="$PWD/.skills/$NAME" ;;
  auto)
    if [ -d "$HOME/.workbuddy" ]; then TARGET="$HOME/.workbuddy/skills/$NAME"
    elif [ -d "$HOME/.claude" ]; then TARGET="$HOME/.claude/skills/$NAME"
    else TARGET="$PWD/.skills/$NAME"; fi ;;
  *) echo "未知 --tool: $TOOL" >&2; usage; exit 2 ;;
esac
if [ -n "$TARGET_OPT" ]; then TARGET="$TARGET_OPT"; fi

case "$TARGET" in
  ""|"/"|"."|"..") echo "目标目录不合法: $TARGET" >&2; exit 2 ;;
esac

if command -v curl >/dev/null 2>&1; then
  CURL="curl -fsSL --retry 3 --connect-timeout 20"
  case "$(uname -s 2>/dev/null || echo unknown)" in
    MINGW*|MSYS*|CYGWIN*)
      if curl --ssl-no-revoke --version >/dev/null 2>&1; then CURL="$CURL --ssl-no-revoke"; fi ;;
  esac
  dl() { $CURL -o "$2" "$1"; }
elif command -v wget >/dev/null 2>&1; then
  dl() { wget -q -O "$2" "$1"; }
else
  echo "需要 curl 或 wget 才能下载；也可按 INSTALL.md 手动安装" >&2
  exit 1
fi

TMP="$(mktemp -d /tmp/sdp-install.XXXXXX 2>/dev/null || mktemp -d 2>/dev/null || mktemp -d -t sdp-install)"
trap 'rm -rf "$TMP"' EXIT INT TERM

echo "下载 ${ZIP_URL}"
if ! dl "$ZIP_URL" "$TMP/$NAME.zip" 2>/dev/null; then
  if [ -n "$FALLBACK_URL" ] && [ "$FALLBACK_URL" != "$BASE_URL" ]; then
    FALLBACK_ZIP_URL="${FALLBACK_URL}/${NAME}.zip?ts=${CACHE_BUST}"
    echo "Release 下载不可用，改用仓库内离线包：${FALLBACK_ZIP_URL}"
    dl "$FALLBACK_ZIP_URL" "$TMP/$NAME.zip"
    SUMS_URL="${FALLBACK_URL}/SHA256SUMS.txt?ts=${CACHE_BUST}"
  else
    echo "下载失败：${ZIP_URL}" >&2
    exit 1
  fi
fi

if dl "$SUMS_URL" "$TMP/SHA256SUMS.txt" 2>/dev/null; then
  EXPECT="$(awk -v f="$NAME.zip" '{n=$2; sub(/^\*/,"",n); if (n==f) {print tolower($1); exit}}' "$TMP/SHA256SUMS.txt" | tr -d '\\\r')"
  if [ -n "$EXPECT" ]; then
    ACTUAL=""
    if command -v sha256sum >/dev/null 2>&1; then
      ACTUAL="$(sha256sum "$TMP/$NAME.zip" | awk '{print tolower($1)}' | tr -d '\\\r')"
    elif command -v shasum >/dev/null 2>&1; then
      ACTUAL="$(shasum -a 256 "$TMP/$NAME.zip" | awk '{print tolower($1)}' | tr -d '\\\r')"
    fi
    if [ -n "$ACTUAL" ]; then
      if [ "$ACTUAL" != "$EXPECT" ]; then
        echo "SHA-256 校验失败：期望 $EXPECT，实际 $ACTUAL" >&2
        exit 1
      fi
      echo "SHA-256 校验通过"
    fi
  fi
else
  echo "提示：未取到 SHA256SUMS.txt，跳过校验" >&2
fi

mkdir -p "$TMP/extract"
if command -v unzip >/dev/null 2>&1; then
  unzip -q "$TMP/$NAME.zip" -d "$TMP/extract"
elif command -v python3 >/dev/null 2>&1; then
  python3 -m zipfile -e "$TMP/$NAME.zip" "$TMP/extract"
elif command -v python >/dev/null 2>&1; then
  python -m zipfile -e "$TMP/$NAME.zip" "$TMP/extract"
else
  echo "需要 unzip 或 python 来解压压缩包" >&2
  exit 1
fi

SRC="$TMP/extract/$NAME"
[ -d "$SRC" ] || SRC="$TMP/extract"
if [ ! -f "$SRC/SKILL.md" ]; then
  echo "压缩包内容不符合预期（缺少 SKILL.md）" >&2
  exit 1
fi

mkdir -p "$(dirname "$TARGET")"
if [ -e "$TARGET" ]; then
  echo "检测到已安装，覆盖更新：$TARGET"
  rm -rf "$TARGET"
fi
cp -R "$SRC" "$TARGET"

for f in SKILL.md VERSION references/plan-template.md references/release-checklist.md references/bugfix-and-postmortem.md references/liquid-glass.md assets/project-profile-template.md; do
  if [ ! -f "$TARGET/$f" ]; then
    echo "安装不完整：缺少 $f" >&2
    exit 1
  fi
done

VER="$(cat "$TARGET/VERSION" 2>/dev/null || echo unknown)"
echo ""
echo "已安装 ${NAME} v${VER}"
echo "位置：${TARGET}"
echo "下一步：新开会话（或重启当前工具）后，让智能体按「软件交付协作规范 / ${NAME}」工作，或直接提开发任务即可。"
