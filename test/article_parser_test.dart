import 'package:csrender/data/article_parser.dart';
import 'package:csrender/data/news.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('image URL is trimmed and only http(s) images are kept', () {
    final blocks = parseArticle('[img]   https://cdn.example/a.png  [/img][img]javascript:x[/img]');
    expect(blocks, hasLength(1));
    expect((blocks.single as ImageBlock).url, 'https://cdn.example/a.png');
  });

  test('lists split on [*] and skip empty items', () {
    final blocks = parseArticle('[list][*] First [b]bold[/b] [*] [*]Second[/list]');
    final list = blocks.single as ListBlock;
    expect(list.items, hasLength(2));
    expect(list.items.first.map((s) => s.text).join(), contains('First'));
    expect(list.items.first.any((s) => s.bold && s.text == 'bold'), isTrue);
  });

  test('headings and paragraphs keep their level and text', () {
    final blocks = parseArticle('[h2]Title[/h2][p]Body text[/p]');
    expect((blocks[0] as HeadingBlock).level, 2);
    expect((blocks[1] as ParagraphBlock).spans.single.text, 'Body text');
  });

  test('url attribute becomes a link and unknown tags are dropped', () {
    final blocks = parseArticle('[p]See [url=https://csrender.uz]site[/url] [spoiler]hidden[/spoiler][/p]');
    final spans = (blocks.single as ParagraphBlock).spans;
    expect(spans.any((s) => s.href == 'https://csrender.uz' && s.text == 'site'), isTrue);
    expect(spans.map((s) => s.text).join(), contains('hidden'));
    expect(spans.map((s) => s.text).join(), isNot(contains('[')));
  });

  test('excerpt removes words that start with http(s)', () {
    expect(cleanExcerpt('https://a.b/x.png Real text http://c.d here'), 'Real text here');
  });
}
