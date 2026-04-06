#!/bin/bash
# CTO/幕僚长: 创建 Issue
# 用法: ./create_issue.sh --title "Bug: 问题描述" --body "详细描述" --labels "bug,high-priority"
#
# 环境变量:
#   GITHUB_TOKEN - GitHub Personal Access Token (必需)

# GITHUB_TOKEN: Set via environment variable
REPO="hy931006/indexing_rag"

TITLE=""
BODY=""
LABELS="triage"

while [[ $# -gt 0 ]]; do
    case $1 in
        --title)
            TITLE="$2"
            shift 2
            ;;
        --body)
            BODY="$2"
            shift 2
            ;;
        --labels)
            LABELS="$2"
            shift 2
            ;;
        *)
            echo "未知参数: $1"
            exit 1
            ;;
    esac
done

if [ -z "$TITLE" ]; then
    echo "用法: $0 --title <title> [--body <body>] [--labels <labels>]"
    exit 1
fi

if [ -z "$GITHUB_TOKEN" ]; then
    echo "错误: 未设置 GITHUB_TOKEN"
    exit 1
fi

echo "=== 创建 Issue ==="
echo "Title: $TITLE"
echo ""

# 转换逗号分隔的 labels 为 JSON 数组
LABELS_JSON=$(echo "$LABELS" | python3 -c "import json,sys; print(json.dumps([l.strip() for l in sys.stdin.read().split(',')]))")

DATA=$(python3 -c "import json,sys; print(json.dumps({'title': '''$TITLE''', 'body': '''$BODY''', 'labels': $LABELS_JSON}))")

RESPONSE=$(curl -s -X POST \
  -H "Authorization: token $GITHUB_TOKEN" \
  -H "Content-Type: application/json" \
  -d "$DATA" \
  "https://api.github.com/repos/$REPO/issues")

ISSUE_NUM=$(echo "$RESPONSE" | python3 -c "import json,sys; data=json.load(sys.stdin); print(data.get('number', 'Error'))")
ISSUE_URL=$(echo "$RESPONSE" | python3 -c "import json,sys; data=json.load(sys.stdin); print(data.get('html_url', ''))")

if [ "$ISSUE_NUM" != "Error" ]; then
    echo "✅ Issue 创建成功: #$ISSUE_NUM"
    echo "   URL: $ISSUE_URL"
else
    echo "❌ 创建失败"
    echo "$RESPONSE"
fi

echo ""
echo "=== 完成 ==="
