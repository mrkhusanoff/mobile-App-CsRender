import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

import '../data/article_parser.dart';
import '../data/news.dart';
import '../l10n/generated/app_localizations.dart';

/// News tab, laid out like the web news page (frontend/src/NewsPage.tsx):
/// header, featured first card, a "show more" button, and an article view.
class NewsTab extends StatefulWidget {
  const NewsTab({super.key, required this.source});

  final NewsSource source;

  @override
  State<NewsTab> createState() => _NewsTabState();
}

class _NewsTabState extends State<NewsTab> {
  static const _initialCount = 5;

  Future<List<NewsItem>>? _news;
  String? _language;
  bool _showAll = false;

  Future<List<NewsItem>> _load(String language) =>
      widget.source.fetchNews(language);

  void _reload() {
    setState(() {
      _showAll = false;
      _news = _load(_language!);
    });
  }

  @override
  Widget build(BuildContext context) {
    final t = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final language = Localizations.localeOf(context).languageCode;
    if (language != _language) {
      // Reload the list when the app language changes, as the web page does.
      _language = language;
      _news = _load(language);
    }
    return ListView(
      padding: const EdgeInsets.fromLTRB(16, 16, 16, 24),
      children: [
        Row(
          children: [
            Container(
              width: 44,
              height: 44,
              decoration: BoxDecoration(
                color: const Color(0xFF1A1030),
                borderRadius: BorderRadius.circular(12),
                border: Border.all(color: const Color(0xFF3B2360)),
              ),
              child: Icon(Icons.newspaper, color: theme.colorScheme.primary),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    t.newsTitle,
                    style: const TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.w900,
                      letterSpacing: 0.8,
                    ),
                  ),
                  const SizedBox(height: 2),
                  Row(
                    children: [
                      const Icon(Icons.rss_feed,
                          size: 12, color: Color(0xFF9198A7)),
                      const SizedBox(width: 4),
                      Flexible(
                        child: Text(
                          t.newsSubtitle,
                          style: const TextStyle(
                              color: Color(0xFF9198A7), fontSize: 12),
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ],
        ),
        const SizedBox(height: 18),
        FutureBuilder<List<NewsItem>>(
          future: _news,
          builder: (context, snapshot) {
            if (snapshot.connectionState != ConnectionState.done) {
              return _NewsState(loading: true, message: t.newsLoading);
            }
            if (snapshot.hasError) {
              return _NewsState(
                  message: t.newsError, onRetry: _reload, retry: t.newsRetry);
            }
            final items = snapshot.data ?? const <NewsItem>[];
            if (items.isEmpty) {
              return _NewsState(message: t.newsEmpty);
            }
            final visible =
                _showAll ? items : items.take(_initialCount).toList();
            return Column(
              children: [
                for (var i = 0; i < visible.length; i++)
                  _NewsCard(
                    item: visible[i],
                    featured: i == 0,
                    source: widget.source,
                  ),
                if (!_showAll && items.length > _initialCount)
                  Padding(
                    padding: const EdgeInsets.only(top: 4),
                    child: OutlinedButton.icon(
                      onPressed: () => setState(() => _showAll = true),
                      icon: const Icon(Icons.chevron_right, size: 18),
                      label: Text(t.newsShowMore),
                    ),
                  ),
              ],
            );
          },
        ),
      ],
    );
  }
}

class _NewsCard extends StatelessWidget {
  const _NewsCard({
    required this.item,
    required this.featured,
    required this.source,
  });

  final NewsItem item;
  final bool featured;
  final NewsSource source;

  @override
  Widget build(BuildContext context) {
    final locale = Localizations.localeOf(context).toLanguageTag();
    final date = DateFormat.yMMMd(locale).format(item.date);
    return Padding(
      padding: const EdgeInsets.only(bottom: 10),
      child: Material(
        color: featured ? const Color(0xFF14101E) : const Color(0xFF0E1420),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(14),
          side: BorderSide(
            color: featured ? const Color(0xFF5B3A8F) : const Color(0xFF202833),
          ),
        ),
        child: InkWell(
          borderRadius: BorderRadius.circular(14),
          onTap: () => Navigator.of(context).push(
            MaterialPageRoute<void>(
              builder: (_) => NewsArticlePage(
                item: item,
                source: source,
                languageCode: Localizations.localeOf(context).languageCode,
              ),
            ),
          ),
          child: Padding(
            padding: const EdgeInsets.all(14),
            child: Row(
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          _FeedLabel(text: item.feedLabel),
                          const Spacer(),
                          Text(
                            date,
                            style: const TextStyle(
                                color: Color(0xFF9198A7), fontSize: 11),
                          ),
                        ],
                      ),
                      const SizedBox(height: 8),
                      Text(
                        item.title,
                        style: TextStyle(
                          fontSize: featured ? 17 : 15,
                          fontWeight: FontWeight.w800,
                          height: 1.3,
                        ),
                      ),
                      if (item.excerpt != null) ...[
                        const SizedBox(height: 6),
                        Text(
                          item.excerpt!,
                          maxLines: 3,
                          overflow: TextOverflow.ellipsis,
                          style: const TextStyle(
                              color: Color(0xFF9198A7),
                              fontSize: 13,
                              height: 1.5),
                        ),
                      ],
                    ],
                  ),
                ),
                const Icon(Icons.chevron_right, color: Color(0xFF667283)),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _FeedLabel extends StatelessWidget {
  const _FeedLabel({required this.text});

  final String text;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
      decoration: BoxDecoration(
        color: const Color(0xFF1A1030),
        borderRadius: BorderRadius.circular(6),
      ),
      child: Text(
        text.isEmpty ? 'CS2' : text,
        style: TextStyle(
          color: Theme.of(context).colorScheme.primary,
          fontSize: 10,
          fontWeight: FontWeight.w800,
          letterSpacing: 0.8,
        ),
      ),
    );
  }
}

class _NewsState extends StatelessWidget {
  const _NewsState({
    this.loading = false,
    required this.message,
    this.onRetry,
    this.retry,
  });

  final bool loading;
  final String message;
  final VoidCallback? onRetry;
  final String? retry;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: const Color(0xFF0E1420),
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: const Color(0xFF202833)),
      ),
      child: Column(
        children: [
          if (loading)
            const CircularProgressIndicator()
          else
            const Icon(Icons.newspaper, size: 28, color: Color(0xFF667283)),
          const SizedBox(height: 12),
          Text(
            message,
            textAlign: TextAlign.center,
            style: const TextStyle(color: Color(0xFF9198A7), height: 1.5),
          ),
          if (onRetry != null && retry != null) ...[
            const SizedBox(height: 12),
            OutlinedButton(onPressed: onRetry, child: Text(retry!)),
          ],
        ],
      ),
    );
  }
}

/// Full article view, opened from a news card.
class NewsArticlePage extends StatefulWidget {
  const NewsArticlePage({
    super.key,
    required this.item,
    required this.source,
    required this.languageCode,
  });

  final NewsItem item;
  final NewsSource source;
  final String languageCode;

  @override
  State<NewsArticlePage> createState() => _NewsArticlePageState();
}

class _NewsArticlePageState extends State<NewsArticlePage> {
  late Future<List<ArticleBlock>> _blocks = _load();

  Future<List<ArticleBlock>> _load() async {
    final raw = await widget.source.fetchArticleText(
      widget.item.gid,
      widget.languageCode,
    );
    return parseArticle(raw);
  }

  void _retry() => setState(() => _blocks = _load());

  @override
  Widget build(BuildContext context) {
    final t = AppLocalizations.of(context);
    final locale = Localizations.localeOf(context).toLanguageTag();
    final date = DateFormat.yMMMd(locale).format(widget.item.date);
    return Scaffold(
      appBar: AppBar(
        leading: IconButton(
          tooltip: t.newsBack,
          icon: const Icon(Icons.arrow_back),
          onPressed: () => Navigator.of(context).pop(),
        ),
        title: Text(t.newsTitle),
      ),
      body: FutureBuilder<List<ArticleBlock>>(
        future: _blocks,
        builder: (context, snapshot) {
          final loading = snapshot.connectionState != ConnectionState.done;
          final blocks = snapshot.data ?? const <ArticleBlock>[];
          final readMinutes = (_wordCount(blocks) / 200).ceil().clamp(1, 999);
          return ListView(
            padding: const EdgeInsets.fromLTRB(20, 12, 20, 32),
            children: [
              Row(
                children: [
                  _FeedLabel(text: widget.item.feedLabel),
                  const SizedBox(width: 10),
                  Text(date,
                      style: const TextStyle(
                          color: Color(0xFF9198A7), fontSize: 12)),
                  const Spacer(),
                  if (snapshot.hasData)
                    Text(
                      '~$readMinutes ${t.newsReadTime}',
                      style: const TextStyle(
                          color: Color(0xFF9198A7), fontSize: 12),
                    ),
                ],
              ),
              const SizedBox(height: 12),
              Text(
                widget.item.title,
                style: const TextStyle(
                  fontSize: 22,
                  fontWeight: FontWeight.w900,
                  height: 1.25,
                ),
              ),
              const SizedBox(height: 8),
              Text(
                '${t.newsBy} ${widget.item.author}',
                style: const TextStyle(color: Color(0xFF9198A7), fontSize: 13),
              ),
              const SizedBox(height: 16),
              if (loading)
                _CenteredMessage(
                  loading: true,
                  message: t.newsArticleLoading,
                )
              else if (snapshot.hasError)
                _CenteredMessage(
                  message: t.newsError,
                  retry: t.newsRetry,
                  onRetry: _retry,
                )
              else
                for (final block in blocks) _BlockView(block: block),
            ],
          );
        },
      ),
    );
  }

  static int _wordCount(List<ArticleBlock> blocks) {
    var words = 0;
    for (final block in blocks) {
      final text = switch (block) {
        ParagraphBlock(:final spans) || HeadingBlock(:final spans) =>
          spans.map((s) => s.text).join(' '),
        ListBlock(:final items) =>
          items.expand((spans) => spans.map((s) => s.text)).join(' '),
        ImageBlock() => '',
      };
      words += text.split(RegExp(r'\s+')).where((w) => w.isNotEmpty).length;
    }
    return words;
  }
}

/// Renders one parsed article block.
class _BlockView extends StatelessWidget {
  const _BlockView({required this.block});

  final ArticleBlock block;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 14),
      child: switch (block) {
        ParagraphBlock(:final spans) => _rich(spans, 15, height: 1.6),
        HeadingBlock(:final level, :final spans) =>
          _rich(spans, level == 1 ? 20 : (level == 2 ? 18 : 16),
              bold: true, height: 1.3),
        ImageBlock(:final url) => ClipRRect(
            borderRadius: BorderRadius.circular(10),
            child: Image.network(
              url,
              width: double.infinity,
              fit: BoxFit.fitWidth,
              loadingBuilder: (context, child, progress) => progress == null
                  ? child
                  : const SizedBox(
                      height: 160,
                      child: Center(child: CircularProgressIndicator()),
                    ),
              errorBuilder: (context, error, stack) => const SizedBox(
                height: 80,
                child: Center(
                  child: Icon(Icons.broken_image_outlined,
                      color: Color(0xFF667283)),
                ),
              ),
            ),
          ),
        ListBlock(:final items) => Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              for (final item in items)
                Padding(
                  padding: const EdgeInsets.only(bottom: 6),
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Padding(
                        padding: EdgeInsets.only(right: 8, top: 2),
                        child: Text('•',
                            style: TextStyle(color: Color(0xFF9198A7))),
                      ),
                      Expanded(child: _rich(item, 15, height: 1.5)),
                    ],
                  ),
                ),
            ],
          ),
      },
    );
  }

  static Widget _rich(List<ArticleSpan> spans, double size,
      {bool bold = false, double height = 1.5}) {
    return Text.rich(
      TextSpan(
        children: [
          for (final span in spans)
            TextSpan(
              text: span.text,
              style: TextStyle(
                fontWeight: bold || span.bold ? FontWeight.w800 : FontWeight.w400,
                fontStyle: span.italic ? FontStyle.italic : FontStyle.normal,
                decoration: span.href != null ? TextDecoration.underline : null,
                color: span.href != null ? const Color(0xFFB34CFF) : const Color(0xFFD5DAE3),
              ),
            ),
        ],
        style: TextStyle(fontSize: size, height: height, color: const Color(0xFFD5DAE3)),
      ),
    );
  }
}

class _CenteredMessage extends StatelessWidget {
  const _CenteredMessage({
    this.loading = false,
    required this.message,
    this.retry,
    this.onRetry,
  });

  final bool loading;
  final String message;
  final String? retry;
  final VoidCallback? onRetry;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 24),
      child: Column(
        children: [
          if (loading) const CircularProgressIndicator(),
          if (loading) const SizedBox(height: 10),
          Text(
            message,
            textAlign: TextAlign.center,
            style: const TextStyle(color: Color(0xFF9198A7), height: 1.5),
          ),
          if (onRetry != null && retry != null) ...[
            const SizedBox(height: 12),
            OutlinedButton(onPressed: onRetry, child: Text(retry!)),
          ],
        ],
      ),
    );
  }
}
