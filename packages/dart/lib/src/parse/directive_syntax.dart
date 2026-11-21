/// 拦截 MyST 形状的围栏（`​```{name} …`），交给注册表分发。
///
/// 排在默认语法之前（Document 的 blockSyntaxes 顺序），所以普通
/// `​```lang` 围栏仍走 CommonMark 的代码块，两边不打架。
library;

import 'package:markdown/markdown.dart';

import 'directive.dart';

class DirectiveSyntax extends BlockSyntax {
  final DirectiveRegistry registry;

  DirectiveSyntax(this.registry);

  /// 只认 MyST 形状：至多 3 空格缩进 + 围栏 + `{名字}`
  @override
  RegExp get pattern => RegExp(r'^\s{0,3}```\{([A-Za-z][A-Za-z0-9_-]*)\}');

  @override
  Node parse(BlockParser parser) {
    final match = pattern.firstMatch(parser.current.content)!;
    final name = match.group(1)!;
    // 参数行 = 首行 `}` 之后的部分
    final args = parser.current.content.substring(match.end).trim();
    parser.advance();

    final body = <String>[];
    while (!parser.isDone) {
      final line = parser.current.content;
      parser.advance();
      if (line.trimRight() == '```') break;
      body.add(line);
    }

    return registry.resolve(
      Directive(name: name, args: args, body: body),
    );
  }
}
