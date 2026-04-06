#!/bin/bash
# Code Reviewer: 代码检视
# 用法: ./review.sh --issue 2 --result approved --comments "LGTM"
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
        --result)
            RESULT="$2"
            shift 2
            ;;
        --comments)
            COMMENTS="$2"
            shift 2
            ;;
        *)
            echo "未知参数: $1"
            exit 1
            ;;
    esac
done

if [ -z "$ISSUE_NUM" ] || [ -z "$RESULT" ]; then
    echo "用法: $0 --issue <number> --result <approved|changes-requested|comment> [--comments <text>]"
    exit 1
fi

if [ -z "$GITHUB_TOKEN" ]; then
    echo "错误: 未设置 GITHUB_TOKEN"
    exit 1
fi

echo "=== Code Reviewer: 检视 Issue #${ISSUE_NUM} ==="
echo "Result: $RESULT"
echo ""

case "$RESULT" in
    approved)
        EMOJI="✅"
        ;;
    changes-requested)
        EMOJI="❌"
        ;;
    comment)
        EMOJI="💬"
        ;;
    *)
        EMOJI="⚠️"
        ;;
esac

REVIEW_COMMENT="## Code Review 结果

$EMOJI **$RESULT**

**检视时间**: $(date '+%Y-%m-%d %H:%M:%S')
**检视人**: Code Reviewer

### 意见
$COMMENTS

---
*由 Code Reviewer 自动生成*"

curl -s -X POST -H "Authorization: token $GITHUB_TOKEN" \
  -H "Content-Type: application/json" \
  -d "$(python3 -c "import json,sys; print(json.dumps({'body': '''$REVIEW_COMMENT'''}))")" \
  "https://api.github.com/repos/$REPO/issues/$ISSUE_NUM/comments" > /dev/null

echo "✅ 检视结果已提交"
echo "   - Result: $RESULT"
echo ""
echo "=== 完成 ==="
