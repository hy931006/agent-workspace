#!/bin/bash
# 通用配置文件

# GitHub 配置
GITHUB_TOKEN="${GITHUB_TOKEN:-}"
REPO_OWNER="${REPO_OWNER:-hy931006}"
REPO_NAME="${REPO_NAME:-indexing_rag}"

# Git 配置
GIT_EMAIL="${GIT_EMAIL:-agent@example.com}"
GIT_USERNAME="${GIT_USERNAME:-Agent}"

# 工作目录
WORKSPACE_ROOT="${WORKSPACE_ROOT:-/root}"

# Issue 标签定义
declare -A ISSUE_LABELS=(
  ["triage"]="triage"
  ["planned"]="planned"
  ["in_progress"]="in-progress"
  ["review"]="review"
  ["pending_confirm"]="pending-confirm"
  ["knowledge_captured"]="knowledge-captured"
)

# 颜色输出
RED='\033[0;31m'
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
BLUE='\033[0;34m'
NC='\033[0m' # No Color

# 日志函数
log_info() {
  echo -e "${BLUE}[INFO]${NC} $1"
}

log_success() {
  echo -e "${GREEN}[SUCCESS]${NC} $1"
}

log_warning() {
  echo -e "${YELLOW}[WARNING]${NC} $1"
}

log_error() {
  echo -e "${RED}[ERROR]${NC} $1"
}

# 检查依赖
check_dependencies() {
  local deps=("curl" "jq" "python3")
  for dep in "${deps[@]}"; do
    if ! command -v "$dep" &> /dev/null; then
      log_error "缺少依赖: $dep"
      exit 1
    fi
  done
  
  if [ -z "$GITHUB_TOKEN" ]; then
    log_error "未设置 GITHUB_TOKEN"
    echo "请设置: export GITHUB_TOKEN=your_token"
    exit 1
  fi
}

# GitHub API 封装
github_api() {
  local method="$1"
  local endpoint="$2"
  local data="$3"
  
  if [ -n "$data" ]; then
    curl -s -X "$method" \
      -H "Authorization: token $GITHUB_TOKEN" \
      -H "Content-Type: application/json" \
      -d "$data" \
      "https://api.github.com/$endpoint"
  else
    curl -s -X "$method" \
      -H "Authorization: token $GITHUB_TOKEN" \
      "https://api.github.com/$endpoint"
  fi
}

# 更新 Issue 标签
update_issue_labels() {
  local issue_num="$1"
  local labels_json="$2"
  
  github_api "PATCH" "repos/$REPO_OWNER/$REPO_NAME/issues/$issue_num" \
    "{\"labels\": $labels_json}" > /dev/null
}

# 添加 Issue 评论
add_issue_comment() {
  local issue_num="$1"
  local comment="$2"
  
  local escaped_comment=$(echo "$comment" | python3 -c "import json,sys; print(json.dumps(sys.stdin.read()))")
  
  github_api "POST" "repos/$REPO_OWNER/$REPO_NAME/issues/$issue_num/comments" \
    "{\"body\": $escaped_comment}" > /dev/null
}
