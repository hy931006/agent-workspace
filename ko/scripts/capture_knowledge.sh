#!/bin/bash
# KO: 经验总结并关闭 Issue
# 用法: ./capture_knowledge.sh --issue 2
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
        *)
            echo "未知参数: $1"
            exit 1
            ;;
    esac
done

if [ -z "$ISSUE_NUM" ]; then
    echo "用法: $0 --issue <number>"
    exit 1
fi

if [ -z "$GITHUB_TOKEN" ]; then
    echo "错误: 未设置 GITHUB_TOKEN"
    exit 1
fi

echo "=== KO: 捕获经验 Issue #${ISSUE_NUM} ==="
echo ""

ISSUE=$(curl -s -H "Authorization: token $GITHUB_TOKEN" \
  "https://api.github.com/repos/$REPO/issues/$ISSUE_NUM")

TITLE=$(echo "$ISSUE" | python3 -c "import json,sys; print(json.load(sys.stdin)['title'])")

echo "Issue: #$ISSUE_NUM - $TITLE"
echo ""

# 添加 knowledge-captured 标签
curl -s -X PATCH -H "Authorization: token $GITHUB_TOKEN" \
  -H "Content-Type: application/json" \
  -d '{"labels": ["knowledge-captured"]}' \
  "https://api.github.com/repos/$REPO/issues/$ISSUE_NUM" > /dev/null

# 添加 KO 总结评论
KO_COMMENT="## KO 经验总结

**总结时间**: $(date '+%Y-%m-%d %H:%M:%S')
**总结人**: Knowledge Officer

### 经验文档
请创建并保存经验文档到知识库。

---
*由 KO 自动生成*"

curl -s -X POST -H "Authorization: token $GITHUB_TOKEN" \
  -H "Content-Type: application/json" \
  -d "$(python3 -c "import json,sys; print(json.dumps({'body': '''$KO_COMMENT'''}))")" \
  "https://api.github.com/repos/$REPO/issues/$ISSUE_NUM/comments" > /dev/null

echo "✅ KO 评论已添加"
echo ""
echo "=== 完成 ==="
