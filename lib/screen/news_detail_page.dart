import 'package:flutter/material.dart';
import 'package:flutter_quill/flutter_quill.dart';

import '../data/news_content.dart';
import '../data/news_repository.dart';

const _newsGreen = Color(0xFF22722B);
const _newsText = Color(0xFF202124);
const _newsGrey = Color(0xFF777D82);

class NewsDetailPage extends StatelessWidget {
  const NewsDetailPage({required this.article, super.key});

  final NewsItem article;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF6F8F6),
      appBar: AppBar(
        title: const Text('Berita'),
        backgroundColor: Colors.white,
        foregroundColor: _newsText,
        elevation: 0,
      ),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(18, 18, 18, 28),
        children: [
          Row(
            children: [
              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 10,
                  vertical: 5,
                ),
                decoration: BoxDecoration(
                  color: const Color(0xFFE7F3E8),
                  borderRadius: BorderRadius.circular(20),
                ),
                child: Text(
                  article.category,
                  style: const TextStyle(
                    color: _newsGreen,
                    fontSize: 11,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
              if (article.hot) ...[
                const SizedBox(width: 8),
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 10,
                    vertical: 5,
                  ),
                  decoration: BoxDecoration(
                    color: const Color(0xFFFDEBEB),
                    borderRadius: BorderRadius.circular(20),
                  ),
                  child: const Text(
                    'HOT',
                    style: TextStyle(
                      color: Color(0xFFE02B2B),
                      fontSize: 10,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ),
              ],
            ],
          ),
          const SizedBox(height: 12),
          Text(
            article.title,
            style: const TextStyle(
              color: _newsText,
              fontSize: 23,
              fontWeight: FontWeight.bold,
              height: 1.25,
            ),
          ),
          const SizedBox(height: 12),
          Text(
            '${article.source} • ${article.date}',
            style: const TextStyle(fontSize: 12, color: _newsGrey),
          ),
          const SizedBox(height: 18),
          ClipRRect(
            borderRadius: BorderRadius.circular(16),
            child: AspectRatio(
              aspectRatio: 16 / 9,
              child: _image(article.imageUrl),
            ),
          ),
          if (article.photoCaption.trim().isNotEmpty) ...[
            const SizedBox(height: 7),
            Text(
              article.photoCaption,
              style: const TextStyle(
                fontSize: 11,
                color: _newsGrey,
                fontStyle: FontStyle.italic,
              ),
            ),
          ],
          const SizedBox(height: 18),
          const Divider(height: 1),
          const SizedBox(height: 16),
          _RichNewsBody(body: article.body),
          const SizedBox(height: 28),
          ValueListenableBuilder<List<NewsItem>>(
            valueListenable: NewsRepository.instance.items,
            builder: (context, items, _) {
              final related = items
                  .where((item) => !identical(item, article))
                  .take(3)
                  .toList();
              if (related.isEmpty) return const SizedBox.shrink();
              return Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    'Berita terkait',
                    style: TextStyle(
                      color: _newsText,
                      fontSize: 17,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const SizedBox(height: 10),
                  for (final item in related)
                    _RelatedNewsCard(
                      article: item,
                      onTap: () => Navigator.of(context).push(
                        MaterialPageRoute<void>(
                          builder: (_) => NewsDetailPage(article: item),
                        ),
                      ),
                    ),
                ],
              );
            },
          ),
        ],
      ),
    );
  }

  Widget _image(String imageUrl) {
    if (imageUrl.trim().isEmpty) {
      return Image.asset('assets/img/cabai_bg.jpeg', fit: BoxFit.cover);
    }
    return Image.network(
      imageUrl,
      fit: BoxFit.cover,
      errorBuilder: (context, error, stack) =>
          Image.asset('assets/img/cabai_bg.jpeg', fit: BoxFit.cover),
    );
  }
}

class _RichNewsBody extends StatefulWidget {
  const _RichNewsBody({required this.body});

  final String body;

  @override
  State<_RichNewsBody> createState() => _RichNewsBodyState();
}

class _RichNewsBodyState extends State<_RichNewsBody> {
  late final QuillController _controller;

  @override
  void initState() {
    super.initState();
    _controller = QuillController.basic()
      ..document = newsDocumentFromBody(widget.body)
      ..readOnly = true;
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return QuillEditor.basic(
      controller: _controller,
      config: const QuillEditorConfig(
        scrollable: false,
        padding: EdgeInsets.zero,
        showCursor: false,
        enableInteractiveSelection: false,
      ),
    );
  }
}

class _RelatedNewsCard extends StatelessWidget {
  const _RelatedNewsCard({required this.article, required this.onTap});

  final NewsItem article;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Card(
      margin: const EdgeInsets.only(bottom: 10),
      color: Colors.white,
      elevation: 1,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(14),
        child: Padding(
          padding: const EdgeInsets.all(10),
          child: Row(
            children: [
              ClipRRect(
                borderRadius: BorderRadius.circular(8),
                child: SizedBox(
                  width: 68,
                  height: 60,
                  child: article.imageUrl.trim().isEmpty
                      ? Image.asset(
                          'assets/img/cabai_bg.jpeg',
                          fit: BoxFit.cover,
                        )
                      : Image.network(
                          article.imageUrl,
                          fit: BoxFit.cover,
                          errorBuilder: (context, error, stack) => Image.asset(
                            'assets/img/cabai_bg.jpeg',
                            fit: BoxFit.cover,
                          ),
                        ),
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      article.title,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                        color: _newsText,
                        fontSize: 12,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      '${article.source} • ${article.date}',
                      style: const TextStyle(fontSize: 10, color: _newsGrey),
                    ),
                  ],
                ),
              ),
              const Icon(Icons.chevron_right, color: _newsGrey),
            ],
          ),
        ),
      ),
    );
  }
}
