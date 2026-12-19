/// Parses Steam BBCode article bodies into blocks the app can render.
///
/// Supported: [p], [h1]-[h3], [img], [list] with [*], and inline [b], [i],
/// [url=...]. Unknown tags are dropped and their text is kept.
sealed class ArticleBlock {
  const ArticleBlock();
}

class ParagraphBlock extends ArticleBlock {
  const ParagraphBlock(this.spans);

  final List<ArticleSpan> spans;
}

class HeadingBlock extends ArticleBlock {
  const HeadingBlock(this.level, this.spans);

  final int level;
  final List<ArticleSpan> spans;
}

class ImageBlock extends ArticleBlock {
  const ImageBlock(this.url);

  final String url;
}

class ListBlock extends ArticleBlock {
  const ListBlock(this.items);

  final List<List<ArticleSpan>> items;
}

/// A run of text with the styles that apply to it.
class ArticleSpan {
  const ArticleSpan(this.text, {this.bold = false, this.italic = false, this.href});

  final String text;
  final bool bold;
  final bool italic;
  final String? href;
}

const _blockTags = {'p', 'h1', 'h2', 'h3', 'img', 'list'};
final _tagPattern = RegExp(r'\[(/?)(\*|[a-zA-Z0-9]+)((?:=[^\]]*)?)\]');
final _httpPattern = RegExp(r'^https?://', caseSensitive: false);

class _Token {
  const _Token.text(this.text)
      : tag = null,
        closing = false,
        attr = '';

  const _Token.tag(this.tag, this.closing, this.attr) : text = '';

  final String text;
  final String? tag;
  final bool closing;
  final String attr;

  bool get isTag => tag != null;
}

List<_Token> _tokenize(String raw) {
  final tokens = <_Token>[];
  var position = 0;
  for (final match in _tagPattern.allMatches(raw)) {
    if (match.start > position) {
      tokens.add(_Token.text(raw.substring(position, match.start)));
    }
    final attr = match.group(3)!;
    tokens.add(_Token.tag(
      match.group(2)!.toLowerCase(),
      match.group(1) == '/',
      attr.isEmpty ? '' : attr.substring(1),
    ));
    position = match.end;
  }
  if (position < raw.length) {
    tokens.add(_Token.text(raw.substring(position)));
  }
  return tokens;
}

/// Index of the closing tag matching the opening tag at [start], honouring nesting.
int _closingIndex(List<_Token> tokens, int start) {
  final name = tokens[start].tag;
  var depth = 0;
  for (var j = start + 1; j < tokens.length; j++) {
    final token = tokens[j];
    if (!token.isTag || token.tag != name) continue;
    if (!token.closing) {
      depth++;
    } else if (depth == 0) {
      return j;
    } else {
      depth--;
    }
  }
  return tokens.length;
}

List<ArticleSpan> _inline(List<_Token> tokens) {
  final spans = <ArticleSpan>[];
  var bold = false;
  var italic = false;
  String? href;
  for (final token in tokens) {
    if (!token.isTag) {
      final text = token.text.replaceAll(RegExp(r'\s+'), ' ');
      if (text.isNotEmpty) {
        spans.add(ArticleSpan(text, bold: bold, italic: italic, href: href));
      }
      continue;
    }
    switch (token.tag) {
      case 'b':
      case 'strong':
        bold = !token.closing;
      case 'i':
        italic = !token.closing;
      case 'url':
        href = token.closing ? null : (token.attr.isEmpty ? null : token.attr.trim());
    }
  }
  return _trimmed(spans);
}

/// Removes leading and trailing whitespace from a list of spans.
List<ArticleSpan> _trimmed(List<ArticleSpan> spans) {
  if (spans.isEmpty) return spans;
  final result = List<ArticleSpan>.of(spans);
  final first = result.first;
  result[0] = ArticleSpan(first.text.trimLeft(),
      bold: first.bold, italic: first.italic, href: first.href);
  final last = result.last;
  result[result.length - 1] = ArticleSpan(last.text.trimRight(),
      bold: last.bold, italic: last.italic, href: last.href);
  return result.where((s) => s.text.isNotEmpty).toList();
}

bool _hasText(List<ArticleSpan> spans) => spans.any((s) => s.text.trim().isNotEmpty);

List<List<ArticleSpan>> _listItems(List<_Token> inner) {
  final items = <List<ArticleSpan>>[];
  var current = <_Token>[];
  for (final token in inner) {
    if (token.isTag && token.tag == '*' && !token.closing) {
      items.add(_inline(current));
      current = <_Token>[];
    } else {
      current.add(token);
    }
  }
  items.add(_inline(current));
  return items.where(_hasText).toList();
}

String _plain(List<_Token> tokens) =>
    tokens.where((t) => !t.isTag).map((t) => t.text).join();

/// Parses the BBCode [raw] text of an article into blocks.
List<ArticleBlock> parseArticle(String raw) {
  final tokens = _tokenize(raw);
  final blocks = <ArticleBlock>[];
  final loose = <_Token>[];

  void flushLoose() {
    final spans = _inline(loose);
    loose.clear();
    if (_hasText(spans)) blocks.add(ParagraphBlock(spans));
  }

  var i = 0;
  while (i < tokens.length) {
    final token = tokens[i];
    if (token.isTag && !token.closing && _blockTags.contains(token.tag)) {
      final end = _closingIndex(tokens, i);
      final inner = tokens.sublist(i + 1, end);
      flushLoose();
      switch (token.tag) {
        case 'img':
          final url = _plain(inner).trim();
          if (_httpPattern.hasMatch(url)) blocks.add(ImageBlock(url));
        case 'list':
          final items = _listItems(inner);
          if (items.isNotEmpty) blocks.add(ListBlock(items));
        case 'p':
          final spans = _inline(inner);
          if (_hasText(spans)) blocks.add(ParagraphBlock(spans));
        case 'h1':
        case 'h2':
        case 'h3':
          final spans = _inline(inner);
          if (_hasText(spans)) {
            blocks.add(HeadingBlock(int.parse(token.tag![1]), spans));
          }
      }
      i = end + 1;
      continue;
    }
    loose.add(token);
    i++;
  }
  flushLoose();
  return blocks;
}
