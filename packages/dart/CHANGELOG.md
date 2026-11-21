# Changelog

## 未发布

- 初始化项目结构
- `packages/dart`：新增自定义语法层——MyST directive 形状（`​```{name} 参数`）的 `DirectiveRegistry` 注册表 + `parseDocument` 入口；库只认形状不认语义，未注册且无兜底时报「未知的 directive」；依赖加 `markdown`
