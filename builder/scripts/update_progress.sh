#!/bin/bash
# Builder: 更新任务进度
# 用法: ./update_progress.sh --issue 2 --status in-progress --comment "正在修复..."
#
# 环境变量:
#   GITHUB_TOKEN - GitHub Personal Access Token (必需)

# GITHUB_TOKEN: Set via environment variable
REPO="hy931006/indexing_rag"

while [[ $# -gt 0 ]]; do
    case $1 in
        --issue)
            ISSUE_NUM="$2"
            shift 2
            ;;
        --status)
            STATUS="$2"
            shift 2
            ;;
        --comment)
            COMMENT="$2"
            shift 2
            ;;
        *)
            echo "未知参数: $1"
            exit 1
            ;;
    esac
done

if [ -z "$ISSUE_NUM" ] || [ -z "$STATUS" ]; then
    echo "用法: $0 --issue <number> --status <status> [--comment <text>]"
    exit 1
fi

if [ -z "$GITHUB_TOKEN" ]; then
    echo "错误: 未设置 GITHUB_TOKEN"
    exit 1
fi

case "$STATUS" in
    in-progress)
        LABEL="in-progress"
        ;;
    review)
        LABEL="review"
        ;;
    pending-confirm)
        LABEL="pending-confirm"
        ;;
    *)
        LABEL="$STATUS"
        ;;
esac

echo "=== Builder: 更新 Issue #${ISSUE_NUM} ==="
echo "Status: $STATUS"
echo ""

ISSUE=$(curl -s -H "Authorization: token $GITHUB_TOKEN" \
  "https://api.github.com/repos/$REPO/issues/$ISSUE_NUM")
CURRENT_LABELS=$(echo "$ISSUE" | python3 -c "import json,sys; print([l['name'] for l in json.load(sys.stdin).get('labels', [])])")

NEW_LABELS=$(echo "$CURRENT_LABELS" | python3 -c "
import json, sys
labels = json.load(sys.stdin)
exclude = ['triage', 'planned', 'in-progress', 'review', 'pending-confirm', 'knowledge-captured']
result = [l for l in labels if l not in exclude]
result.append('$LABEL')
print(result)
")

curl -s -X PATCH -H "Authorization: token $GITHUB_TOKEN" \
  -H "Content-Type: application/json" \
  -d "$(python3 -c "import json,sys; print(json.dumps({'labels': $NEW_LABELS}))")" \
  "https://api.github.com/repos/$REPO/issues/$ISSUE_NUM" > /dev/null

if [ -n "$COMMENT" ]; then
    BUILDER_COMMENT="## Builder 更新

**状态**: $STATUS
**时间**: $(date '+%Y-%m-%d %H:%M:%S')

$COMMENT

---
*由 Builder 自动更新*"

    curl -s -X POST -H "Authorization: token $GITHUB_TOKEN" \
      -H "Content-Type: application/json" \
      -d "$(python3 -c "import json,sys; print(json.dumps({'body': '''$BUILDER_COMMENT'''}))")" \
      "https://api.github.com/repos/$REPO/issues/$ISSUE_NUM/comments" > /dev/null
fi

echo "✅ 已更新"
echo "   - Labels: $NEW_LABELS"
[ -n "$COMMENT" ] && echo "   - 评论已添加"
echo ""
echo "=== 完成 ==="
