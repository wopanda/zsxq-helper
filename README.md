# zsxq-helper

OpenClaw skill —— 知识星球发布助手。

把信息源整理成适合知识星球的内容，在用户确认后发布。默认场景是收录别人的 skills，以「精选商店 + 社区贡献」的方式呈现。

## 功能

- 从 skill 仓库、SKILL.md、链接等来源抽取发布字段
- 生成适合阅读的星球文案（短帖格式）
- 通过 opencli browser 在星球发帖（`.ql-editor` 编辑器）
- 登录需要扫码，其余操作全自动

## 安装

```bash
npx skills add wopanda/zsxq-helper
```

或从源码安装：

```bash
git clone https://github.com/wopanda/zsxq-helper.git
cp -r zsxq-helper ~/.openclaw/workspace/skills/
```

## 使用

在 OpenClaw 对话中触发：

- "帮我发到知识星球"
- "发布这个 skill 到星球"
- "zsxq"

触发后 skill 会引导你完成文案确认和发布。

## 依赖

- [opencli](https://www.npmjs.com/package/opencli) (`npx opencli browser`)
- 微信扫码登录知识星球

## 文件结构

```
├── SKILL.md                                   # Skill 定义
├── assets/skill-listing-post.md               # 发帖模板
├── references/
│   ├── skill-listing-schema.md                # 发布字段规范
│   ├── skill-marketplace-presentation.md      # 呈现策略
│   └── skill-posting-workflow.md              # 发帖流程
└── scripts/
    ├── post-skill-to-zsxq.ps1                 # 发帖脚本
    ├── login.sh / goto.sh / view.sh / post.sh # 备用脚本
```

## 发布历史

- `1.1.0` - 完善发帖验收逻辑，支持复用 opencli browser tab
- `1.0.0` - 初始版本，支持扫码登录和基础发帖