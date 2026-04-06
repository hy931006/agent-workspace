#!/bin/bash
# CTO: 获取 GitHub Open Issues
# 用法: ./fetch_issues.sh
#
# 环境变量:
#   GITHUB_TOKEN - GitHub Personal Access Token (必需)

# GITHUB_TOKEN: Set via environment variable
REPO="hy931006/indexing_rag"

echo "=== CTO: 获取 Open Issues ==="
echo ""

if [ -z "$GITHUB_TOKEN" ]; then
    echo "错误: 未设置 GITHUB_TOKEN"
    exit 1
fi

RESPONSE=$(curl -s -H "Authorization: token $GITHUB_TOKEN" \
  "https://api.github.com/repos/$REPO/issues?state=open&per_page=100")

ISSUE_COUNT=$(echo "$RESPONSE" | python3 -c "import json,sys; data=json.load(sys.stdin); print(len([i for i in data if 'pull_request' not in i]))" 2>/dev/null || echo "0")

echo "发现 $ISSUE_COUNT 个 Open Issues:"
echo ""

if [ "$ISSUE_COUNT" -gt 0 ]; then
    echo "$RESPONSE" | python3 -c "
import json, sys
data = json.load(sys.stdin)
issues = [i for i in data if 'pull_request' not in i]
for issue in issues:
    labels = ', '.join([l['name'] for l in issue.get('labels', [])])
    print(f\"  #{issue['number']}: {issue['title']}\")
    print(f\"     Labels: {labels}\")
    print(f\"     URL: {issue['html_url']}\")
    print()
"
else
    echo "  没有 open issues"
fi

echo ""
echo "=== 完成 ==="
