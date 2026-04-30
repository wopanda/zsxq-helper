# 知识星球 Skill 发帖流程

这份流程用于把整理好的 skill 推荐短帖发布到 SKILL星球。目标是稳定、可复用、少打扰用户。

## 硬规则：正式发帖只走网页编辑器

- 正式中文帖一律走 `opencli browser` + 知识星球网页编辑器 `.ql-editor`。
- 不要临时改用知识星球 API 发布正式帖；API 中文编码风险高，之前已导致 Huashu Design 帖子乱码。
- API 只能用于只读核查、调试或用户明确要求的实验；不能作为正式发布路径。
- 发布前必须在页面 state 里确认正文正常显示，不乱码、不出现转义反斜杠、不丢失中文标点。
- 发布后必须用新帖时间 + 正文关键词 + 原文链接 + 标签共同验收，不能只凭 `/tags/` 或返回成功判断。

## 复用浏览器优先

发布前必须先检查当前 opencli browser 状态：

```powershell
opencli browser tab list
opencli browser state
```

判断规则：

1. 如果当前页已经是目标星球页，直接复用当前页。
2. 如果当前页是知识星球其他页面，优先在当前 tab 导航到目标星球，不新开 tab。
3. 如果当前页是 `about:blank`、无可交互内容、或自动化窗口丢失，才打开目标星球 URL。
4. 不要因为“想保险”就重复 `open` 新页面。
5. 如果用户明确说浏览器已打开，必须先 `state` 检查，不要先 `open`。

目标星球：

- 名称：SKILL星球
- group_id：`88882145588452`
- URL：`https://wx.zsxq.com/group/88882145588452`

## 内容规则

Skill 推荐帖默认用短帖，不写厚重评审稿。

必须满足：

- 面向普通用户，少讲内部机制。
- 先讲一个用户能懂的问题，再讲 skill 的作用。
- 不默认写“备份 / commit / 回退”这类程序员提醒。
- 最后一行只放一个知识星球标签，格式为 `#分类名`。
- 标签必须来自归档分类框架，不临时发明。

例：

```text
#AI项目整理
```

## 发布步骤

1. 生成最终短帖，并保存到 `tmp/zsxq-*.txt`。
2. 检查 opencli browser 当前状态。
3. 复用当前页进入 SKILL星球。
4. 点击“点击发表主题...”打开编辑器。
5. 把文本写入 `.ql-editor`。
6. 发布前再读一次页面 state，确认：
   - 正文不乱码
   - 最后一行是 `#分类名`
   - 没有不该出现的风险提示
7. 点击“发布”。
8. 发布后验收页面中出现：
   - 新帖时间
   - 正文关键词，例如 skill 名称或命令名
   - 原文链接
   - 标签链接，如 `/tags/AI...`
   - 中文正文没有乱码、转义或字体编码异常

## opencli browser 注意事项

- `opencli browser type` 对 Quill 编辑器可能失败，优先用脚本写 `.ql-editor`。
- Windows PowerShell 直接拼中文到 JS 容易乱码，必须用 Node 读取 UTF-8 文件并转 base64，再在页面里 `TextDecoder('utf-8')` 解码。
- 如果页面 state 里出现 `about:blank`，说明 automation tab 已经丢失或被重置，需要重新打开目标星球页。

## Playwright CLI 何时使用

opencli browser 适合临时发一条。

当出现以下需求时，应该升级为 Playwright 脚本：

- 批量发帖
- 需要编辑/删除已发内容
- 需要稳定获取 topic_id / topic URL
- 需要拦截发布接口并校验返回值
- 需要长期无人值守执行

Playwright 更强，但不要为了单次发帖过度工程化。
