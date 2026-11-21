/// 文档解析入口：普通 Markdown 照 CommonMark 走，
/// MyST 形状的 directive 围栏交给 [DirectiveRegistry] 分发。
library;

import 'package:markdown/markdown.dart';

import 'directive.dart';
import 'directive_syntax.dart';

/// 解析文档。
///
/// [directives] 不给时用空注册表——此时出现任何 directive 都会报
/// 「未知的 directive」，要宽松渲染就自己带兜底：
/// `DirectiveRegistry(onUnknown: 按代码块渲染)`。
List<Node> parseDocument(String source, {DirectiveRegistry? directives}) {
  final registry = directives ?? DirectiveRegistry();
  final document = Document(
    blockSyntaxes: [DirectiveSyntax(registry)],
  );
  return document.parse(source);
}
