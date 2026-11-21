/// 自定义语法（MyST directive 形状）：`​```{name} 参数` + 正文 + `​```​````。
///
/// 库只认形状，不认语义——每种 name 干什么由调用方注册，
/// 注册表就是这个库的扩展点。
library;

import 'package:markdown/markdown.dart';

/// 一个 directive 实例：名字、参数行、正文行
class Directive {
  /// directive 名，如 `copy`
  final String name;

  /// 围栏首行 `}` 之后的参数，如 `点按钮一键复制`；无参数为空串
  final String args;

  /// 围栏正文，逐行保留
  final List<String> body;

  const Directive({
    required this.name,
    required this.args,
    required this.body,
  });

  /// 正文拼成一段文本
  String get bodyText => body.join('\n');

  @override
  String toString() => 'Directive($name, args: $args, ${body.length} 行)';
}

/// 处理一个 directive，产出 markdown AST 节点
typedef DirectiveHandler = Node Function(Directive directive);

/// directive 注册表：名字 → 处理函数。
///
/// [onUnknown] 是兜底（如按普通代码块渲染）；不给兜底时，
/// 未注册的名字在解析期报错，不让内容悄悄走样。
class DirectiveRegistry {
  final Map<String, DirectiveHandler> _handlers = {};
  final DirectiveHandler? onUnknown;

  DirectiveRegistry({this.onUnknown});

  /// 注册一种 directive；同名后注册覆盖先注册
  void register(String name, DirectiveHandler handler) {
    if (name.isEmpty || name.contains(' ') || name.contains('}')) {
      throw ArgumentError('非法 directive 名：$name');
    }
    _handlers[name] = handler;
  }

  bool supports(String name) => _handlers.containsKey(name);

  Iterable<String> get names => _handlers.keys;

  /// 解析一个 directive；未注册时交给兜底，没有兜底就报错
  Node resolve(Directive directive) {
    final handler = _handlers[directive.name];
    if (handler != null) return handler(directive);
    final fallback = onUnknown;
    if (fallback != null) return fallback(directive);
    throw FormatException('未知的 directive：{${directive.name}}');
  }
}
