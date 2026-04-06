# Agent Team Workspace

幕僚长团队的 Agent 人格定义和脚本仓库，便于跨设备部署。

## 目录结构

```
agent-workspace/
├── README.md
├── cos/                    # 幕僚长
│   └── persona.md
├── cto/                    # CTO
│   ├── persona.md
│   └── scripts/
├── builder/                 # Builder
│   ├── persona.md
│   └── scripts/
├── ko/                      # KO (Knowledge Officer)
│   ├── persona.md
│   └── scripts/
├── code-reviewer/          # Code Reviewer
│   ├── persona.md
│   └── scripts/
└── scripts/               # 通用脚本
    └── shared/
```

## 部署步骤

1. 克隆仓库到本地
2. 配置 GitHub Token
3. 使用各 Agent 的脚本

## 快速开始

```bash
# 克隆仓库
git clone <repo-url> ~/agent-workspace

# 查看可用脚本
ls -la */scripts/
```

---

*版本: 1.0*
*创建: 2026-04-06*
