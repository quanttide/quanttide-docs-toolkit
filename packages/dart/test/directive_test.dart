import 'package:markdown/markdown.dart';
import 'package:quanttide_docs/quanttide_docs.dart';
import 'package:test/test.dart';

void main() {
  group('自定义语法（MyST directive 形状）', () {
    test('注册的 directive 被分发，名字、参数行、正文都到手', () {
      Directive? got;
      final registry = DirectiveRegistry()
        ..register('copy', (directive) {
          got = directive;
          return Element.text('div', directive.bodyText)
            ..attributes['data-directive'] = directive.name
            ..attributes['data-args'] = directive.args;
        });

      final nodes = parseDocument(
        '# 标题\n\n```{copy} 点按钮一键复制\n第一行\n第二行\n```\n',
        directives: registry,
      );

      expect(got, isNotNull);
      expect(got!.name, 'copy');
      expect(got!.args, '点按钮一键复制');
      expect(got!.body, ['第一行', '第二行']);

      final div = nodes.whereType<Element>().firstWhere((e) => e.tag == 'div');
      expect(div.attributes['data-directive'], 'copy');
      expect(div.attributes['data-args'], '点按钮一键复制');
      expect(div.textContent, '第一行\n第二行');
    });

    test('无参数的 directive 参数行为空串', () {
      Directive? got;
      final registry = DirectiveRegistry()
        ..register('note', (directive) {
          got = directive;
          return Element.text('div', directive.bodyText);
        });

      parseDocument('```{note}\n只有一行\n```\n', directives: registry);

      expect(got!.args, '');
      expect(got!.body, ['只有一行']);
    });

    test('未注册且没有兜底：解析期报错，不悄悄走样', () {
      expect(
        () => parseDocument('```{video} clip\n看这个\n```\n'),
        throwsFormatException,
      );
    });

    test('给了兜底就走兜底', () {
      final registry = DirectiveRegistry(
        onUnknown: (directive) => Element.text('pre', directive.bodyText)
          ..attributes['data-unknown'] = directive.name,
      );

      final nodes = parseDocument('```{video} clip\n看这个\n```\n', directives: registry);

      final pre = nodes.whereType<Element>().firstWhere((e) => e.tag == 'pre');
      expect(pre.attributes['data-unknown'], 'video');
      expect(pre.textContent, '看这个');
    });

    test('普通 Markdown 不受影响：标题、段落、普通围栏照常', () {
      final nodes = parseDocument(
        '# 标题\n\n一段话。\n\n```dart\nfinal a = 1;\n```\n',
        directives: DirectiveRegistry(),
      );

      final elements = nodes.whereType<Element>().toList();
      expect(elements.any((e) => e.tag == 'h1'), isTrue);
      expect(elements.any((e) => e.tag == 'p'), isTrue);
      final pre = elements.firstWhere((e) => e.tag == 'pre');
      expect(pre.children!.first, isA<Element>());
      expect(
        (pre.children!.first as Element).attributes['class'],
        'language-dart',
      );
    });

    test('多个 directive 与段落交错，各自分发', () {
      final seen = <String>[];
      final registry = DirectiveRegistry()
        ..register('note', (d) {
          seen.add('note:${d.args}');
          return Element.text('div', d.bodyText);
        })
        ..register('foot', (d) {
          seen.add('foot:${d.bodyText}');
          return Element.text('p', d.bodyText);
        });

      parseDocument(
        '```{note} 做完你会看到\n成功了\n```\n\n中间一段。\n\n```{foot}\n收尾\n```\n',
        directives: registry,
      );

      expect(seen, ['note:做完你会看到', 'foot:收尾']);
    });

    test('注册表拒绝非法名字', () {
      final registry = DirectiveRegistry();
      expect(() => registry.register('bad name', (d) => Element.text('p', '')),
          throwsArgumentError);
      expect(() => registry.register('bad}', (d) => Element.text('p', '')),
          throwsArgumentError);
    });
  });
}
