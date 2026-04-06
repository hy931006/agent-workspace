#!/bin/bash
# CTO: 分配任务给 Builder
# 用法: ./assign_task.sh --issue 2 --plan "修复 start_index > end_index"
#
# 环境变量:
#   GITHUB_TOKEN - GitHub Personal Access Token (必需)

# GITHUB_TOKEN: Set via environment variable
REPO="hy931006/indexing_rag"

# 解析参数
while [[ $# -gt 0 ]]; do
    case $1 in
        --issue)
            ISSUE_NUM="$2"
            shift 2
            ;;
        --plan)
            PLAN="$2"
            shift 2
            ;;
        *)
            echo "未知参数: $1"
            exit 1
            ;;
    esac
done

if [ -z "$ISSUE_NUM" ]; then
    echo "用法: $0 --issue <number> --plan <description>"
    exit 1
fi

if [ -z "$GITHUB_TOKEN" ]; then
    echo "错误: 未设置 GITHUB_TOKEN"
    echo "请设置: export GITHUB_TOKEN=your_token"
    exit 1
fi

echo "=== CTO: 分配任务 #${ISSUE_NUM} ==="
echo ""

ISSUE=$(curl -s -H "Authorization: token $GITHUB_TOKEN" \
  "https://api.github.com/repos/$REPO/issues/$ISSUE_NUM")

TITLE=$(echo "$ISSUE" | python3 -c "import json,sys; print(json.load(sys.stdin)['title'])")

echo "Issue: #$ISSUE_NUM - $TITLE"
echo ""

# 更新 Labels: 添加 planned, 移除 triage
curl -s -X PATCH -H "Authorization: token $GITHUB_TOKEN" \
  -H "Content-Type: application/json" \
  -d '{"labels": ["planned"]}' \
  "https://api.github.com/repos/$REPO/issues/$ISSUE_NUM" > /dev/null

COMMENT="## CTO 计划

### 分析
（CTO 在此添加问题分析）

### 解决方案
（CTO 在此添加解决方案）

### 分配
分配给: **Builder**

### 验收标准
（CTO 在此添加验收标准）

---
*由 CTO 自动分配*"

curl -s -X POST -H "Authorization: token $GITHUB_TOKEN" \
  -H "Content-Type: application/json" \
  -d "$(python3 -c "import json,sys; print(json.dumps({'body': '''$COMMENT'''}))")" \
  "https://api.github.com/repos/$REPO/issues/$ISSUE_NUM/comments" > /dev/null

echo "✅ 已分配"
echo "   - Labels 更新为: planned"
echo "   - 计划评论已添加"
echo ""
echo "=== 完成 ==="
