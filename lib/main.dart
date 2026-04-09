import 'package:flutter/material.dart';

void main() {
  runApp(const DiaryApp());
}

class DiaryApp extends StatelessWidget {
  const DiaryApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: '日記アプリ',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(
          seedColor: const Color(0xFF6A9C89),
          surface: const Color(0xFFF6F1E9),
        ),
        scaffoldBackgroundColor: const Color(0xFFF6F1E9),
        useMaterial3: true,
      ),
      home: const DiaryListScreen(),
    );
  }
}

enum Mood {
  happy('うれしい', Icons.sentiment_very_satisfied_rounded, Color(0xFFE9B949)),
  calm('おだやか', Icons.spa_rounded, Color(0xFF6A9C89)),
  normal('ふつう', Icons.sentiment_neutral_rounded, Color(0xFF7B8FA1)),
  tired('つかれた', Icons.hotel_rounded, Color(0xFF8D6E63)),
  sad('かなしい', Icons.sentiment_dissatisfied_rounded, Color(0xFF6C7A89));

  const Mood(this.label, this.icon, this.color);

  final String label;
  final IconData icon;
  final Color color;
}

class DiaryEntry {
  DiaryEntry({
    required this.id,
    required this.title,
    required this.body,
    required this.mood,
    required this.createdAt,
    required this.tags,
  });

  final String id;
  final String title;
  final String body;
  final Mood mood;
  final DateTime createdAt;
  final List<String> tags;

  DiaryEntry copyWith({
    String? id,
    String? title,
    String? body,
    Mood? mood,
    DateTime? createdAt,
    List<String>? tags,
  }) {
    return DiaryEntry(
      id: id ?? this.id,
      title: title ?? this.title,
      body: body ?? this.body,
      mood: mood ?? this.mood,
      createdAt: createdAt ?? this.createdAt,
      tags: tags ?? this.tags,
    );
  }
}

class DiaryListScreen extends StatefulWidget {
  const DiaryListScreen({super.key});

  @override
  State<DiaryListScreen> createState() => _DiaryListScreenState();
}

class _DiaryListScreenState extends State<DiaryListScreen> {
  final List<DiaryEntry> _entries = [
    DiaryEntry(
      id: 'seed-1',
      title: '春の散歩',
      body: '公園の桜がかなり咲いていた。\n風は少し強かったけど、空気が気持ちよかった。\n帰りにコーヒーを買って少し遠回りして帰宅。',
      mood: Mood.happy,
      createdAt: DateTime.now().subtract(const Duration(hours: 3)),
      tags: const ['散歩', '春', 'コーヒー'],
    ),
    DiaryEntry(
      id: 'seed-2',
      title: '作業に集中できた日',
      body: '午前中にやることを整理してから着手したら、思ったより早く終わった。\n明日も最初に優先順位を決めて進めたい。',
      mood: Mood.calm,
      createdAt: DateTime.now().subtract(const Duration(days: 1, hours: 1)),
      tags: const ['仕事', '振り返り'],
    ),
  ];
  String _query = '';

  List<DiaryEntry> get _filteredEntries {
    final sorted = [..._entries]
      ..sort((a, b) => b.createdAt.compareTo(a.createdAt));

    if (_query.trim().isEmpty) {
      return sorted;
    }

    final keyword = _query.trim().toLowerCase();
    return sorted.where((entry) {
      final haystack = [
        entry.title,
        entry.body,
        entry.mood.label,
        entry.tags.join(' '),
      ].join(' ').toLowerCase();
      return haystack.contains(keyword);
    }).toList();
  }

  Future<void> _createEntry() async {
    final entry = await Navigator.of(context).push<DiaryEntry>(
      MaterialPageRoute(builder: (context) => const DiaryEditorScreen()),
    );

    if (entry == null) {
      return;
    }

    setState(() {
      _entries.add(entry);
    });
  }

  Future<void> _openDetail(DiaryEntry entry) async {
    final result = await Navigator.of(context).push<_DiaryDetailResult>(
      MaterialPageRoute(builder: (context) => DiaryDetailScreen(entry: entry)),
    );

    if (result == null || !mounted) {
      return;
    }

    switch (result.action) {
      case DiaryDetailAction.updated:
        setState(() {
          final index = _entries.indexWhere(
            (item) => item.id == result.entry!.id,
          );
          if (index != -1) {
            _entries[index] = result.entry!;
          }
        });
      case DiaryDetailAction.deleted:
        setState(() {
          _entries.removeWhere((item) => item.id == result.entry!.id);
        });
    }
  }

  @override
  Widget build(BuildContext context) {
    final entries = _filteredEntries;

    return Scaffold(
      appBar: AppBar(title: const Text('日記一覧')),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: _createEntry,
        icon: const Icon(Icons.edit_note_rounded),
        label: const Text('新規作成'),
      ),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 16, 16, 8),
            child: TextField(
              onChanged: (value) => setState(() => _query = value),
              decoration: InputDecoration(
                hintText: 'タイトル・本文・タグで検索',
                prefixIcon: const Icon(Icons.search_rounded),
                filled: true,
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(18),
                  borderSide: BorderSide.none,
                ),
              ),
            ),
          ),
          Expanded(
            child: entries.isEmpty
                ? _EmptyState(query: _query)
                : ListView.separated(
                    padding: const EdgeInsets.fromLTRB(16, 8, 16, 120),
                    itemCount: entries.length,
                    separatorBuilder: (_, __) => const SizedBox(height: 12),
                    itemBuilder: (context, index) {
                      final entry = entries[index];
                      return _DiaryListCard(
                        entry: entry,
                        onTap: () => _openDetail(entry),
                      );
                    },
                  ),
          ),
        ],
      ),
    );
  }
}

class _DiaryListCard extends StatelessWidget {
  const _DiaryListCard({required this.entry, required this.onTap});

  final DiaryEntry entry;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final mood = entry.mood;

    return Card(
      elevation: 0,
      color: Colors.white,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24)),
      child: InkWell(
        borderRadius: BorderRadius.circular(24),
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.all(18),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Container(
                    decoration: BoxDecoration(
                      color: mood.color.withValues(alpha: 0.15),
                      borderRadius: BorderRadius.circular(14),
                    ),
                    padding: const EdgeInsets.all(10),
                    child: Icon(mood.icon, color: mood.color),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          entry.title,
                          style: Theme.of(context).textTheme.titleMedium
                              ?.copyWith(fontWeight: FontWeight.w700),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          _formatDate(entry.createdAt),
                          style: Theme.of(context).textTheme.bodySmall
                              ?.copyWith(color: Colors.black54),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 14),
              Text(
                entry.body,
                maxLines: 3,
                overflow: TextOverflow.ellipsis,
                style: Theme.of(
                  context,
                ).textTheme.bodyMedium?.copyWith(height: 1.5),
              ),
              if (entry.tags.isNotEmpty) ...[
                const SizedBox(height: 14),
                Wrap(
                  spacing: 8,
                  runSpacing: 8,
                  children: entry.tags
                      .map(
                        (tag) => Chip(
                          label: Text('#$tag'),
                          side: BorderSide.none,
                          backgroundColor: const Color(0xFFF1ECE4),
                        ),
                      )
                      .toList(),
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }
}

class DiaryDetailScreen extends StatefulWidget {
  const DiaryDetailScreen({super.key, required this.entry});

  final DiaryEntry entry;

  @override
  State<DiaryDetailScreen> createState() => _DiaryDetailScreenState();
}

class _DiaryDetailScreenState extends State<DiaryDetailScreen> {
  late DiaryEntry _entry;

  @override
  void initState() {
    super.initState();
    _entry = widget.entry;
  }

  Future<void> _editEntry() async {
    final updated = await Navigator.of(context).push<DiaryEntry>(
      MaterialPageRoute(builder: (context) => DiaryEditorScreen(entry: _entry)),
    );

    if (updated == null || !mounted) {
      return;
    }

    setState(() {
      _entry = updated;
    });
    Navigator.of(context).pop(_DiaryDetailResult.updated(updated));
  }

  Future<void> _deleteEntry() async {
    final confirmed =
        await showDialog<bool>(
          context: context,
          builder: (context) => AlertDialog(
            title: const Text('日記を削除しますか？'),
            content: const Text('この操作は元に戻せません。'),
            actions: [
              TextButton(
                onPressed: () => Navigator.of(context).pop(false),
                child: const Text('キャンセル'),
              ),
              FilledButton(
                onPressed: () => Navigator.of(context).pop(true),
                child: const Text('削除'),
              ),
            ],
          ),
        ) ??
        false;

    if (!confirmed || !mounted) {
      return;
    }

    Navigator.of(context).pop(_DiaryDetailResult.deleted(_entry));
  }

  @override
  Widget build(BuildContext context) {
    final mood = _entry.mood;

    return Scaffold(
      appBar: AppBar(
        title: const Text('日記詳細'),
        actions: [
          IconButton(
            onPressed: _editEntry,
            icon: const Icon(Icons.edit_rounded),
            tooltip: '編集',
          ),
          IconButton(
            onPressed: _deleteEntry,
            icon: const Icon(Icons.delete_outline_rounded),
            tooltip: '削除',
          ),
        ],
      ),
      body: ListView(
        padding: const EdgeInsets.all(20),
        children: [
          Container(
            padding: const EdgeInsets.all(20),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(28),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Container(
                      padding: const EdgeInsets.all(12),
                      decoration: BoxDecoration(
                        color: mood.color.withValues(alpha: 0.15),
                        borderRadius: BorderRadius.circular(16),
                      ),
                      child: Icon(mood.icon, color: mood.color),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            _entry.title,
                            style: Theme.of(context).textTheme.headlineSmall
                                ?.copyWith(fontWeight: FontWeight.w700),
                          ),
                          const SizedBox(height: 6),
                          Text(
                            '${_formatDate(_entry.createdAt)}  •  ${mood.label}',
                            style: Theme.of(context).textTheme.bodyMedium
                                ?.copyWith(color: Colors.black54),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
                if (_entry.tags.isNotEmpty) ...[
                  const SizedBox(height: 18),
                  Wrap(
                    spacing: 8,
                    runSpacing: 8,
                    children: _entry.tags
                        .map(
                          (tag) => Chip(
                            label: Text('#$tag'),
                            side: BorderSide.none,
                            backgroundColor: const Color(0xFFF1ECE4),
                          ),
                        )
                        .toList(),
                  ),
                ],
                const SizedBox(height: 24),
                Text(
                  _entry.body,
                  style: Theme.of(
                    context,
                  ).textTheme.bodyLarge?.copyWith(height: 1.75),
                ),
                const SizedBox(height: 24),
                Row(
                  children: [
                    Expanded(
                      child: OutlinedButton.icon(
                        onPressed: _editEntry,
                        icon: const Icon(Icons.edit_rounded),
                        label: const Text('編集'),
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: FilledButton.icon(
                        onPressed: _deleteEntry,
                        icon: const Icon(Icons.delete_outline_rounded),
                        label: const Text('削除'),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class DiaryEditorScreen extends StatefulWidget {
  const DiaryEditorScreen({super.key, this.entry});

  final DiaryEntry? entry;

  @override
  State<DiaryEditorScreen> createState() => _DiaryEditorScreenState();
}

class _DiaryEditorScreenState extends State<DiaryEditorScreen> {
  final _formKey = GlobalKey<FormState>();
  late final TextEditingController _titleController;
  late final TextEditingController _bodyController;
  late final TextEditingController _tagsController;
  late Mood _selectedMood;

  bool get _isEditing => widget.entry != null;

  @override
  void initState() {
    super.initState();
    final entry = widget.entry;
    _titleController = TextEditingController(text: entry?.title ?? '');
    _bodyController = TextEditingController(text: entry?.body ?? '');
    _tagsController = TextEditingController(text: entry?.tags.join(', ') ?? '');
    _selectedMood = entry?.mood ?? Mood.normal;
  }

  @override
  void dispose() {
    _titleController.dispose();
    _bodyController.dispose();
    _tagsController.dispose();
    super.dispose();
  }

  void _save() {
    if (!_formKey.currentState!.validate()) {
      return;
    }

    final entry = DiaryEntry(
      id: widget.entry?.id ?? DateTime.now().microsecondsSinceEpoch.toString(),
      title: _titleController.text.trim(),
      body: _bodyController.text.trim(),
      mood: _selectedMood,
      createdAt: widget.entry?.createdAt ?? DateTime.now(),
      tags: _parseTags(_tagsController.text),
    );

    Navigator.of(context).pop(entry);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text(_isEditing ? '日記を編集' : '新しい日記')),
      body: SafeArea(
        child: Form(
          key: _formKey,
          child: ListView(
            padding: const EdgeInsets.fromLTRB(16, 16, 16, 24),
            children: [
              TextFormField(
                controller: _titleController,
                textInputAction: TextInputAction.next,
                decoration: const InputDecoration(
                  labelText: 'タイトル',
                  border: OutlineInputBorder(),
                ),
                validator: (value) {
                  if (value == null || value.trim().isEmpty) {
                    return 'タイトルを入力してください';
                  }
                  return null;
                },
              ),
              const SizedBox(height: 16),
              TextFormField(
                controller: _bodyController,
                minLines: 8,
                maxLines: 12,
                decoration: const InputDecoration(
                  labelText: '本文',
                  alignLabelWithHint: true,
                  border: OutlineInputBorder(),
                ),
                validator: (value) {
                  if (value == null || value.trim().isEmpty) {
                    return '本文を入力してください';
                  }
                  return null;
                },
              ),
              const SizedBox(height: 16),
              TextFormField(
                controller: _tagsController,
                decoration: const InputDecoration(
                  labelText: 'タグ',
                  hintText: '例: 仕事, 家族, 旅行',
                  border: OutlineInputBorder(),
                ),
              ),
              const SizedBox(height: 20),
              Text(
                '気分を選ぶ',
                style: Theme.of(
                  context,
                ).textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w700),
              ),
              const SizedBox(height: 12),
              Wrap(
                spacing: 10,
                runSpacing: 10,
                children: Mood.values.map((mood) {
                  final isSelected = mood == _selectedMood;
                  return ChoiceChip(
                    label: Text(mood.label),
                    avatar: Icon(mood.icon, size: 18, color: mood.color),
                    selected: isSelected,
                    onSelected: (_) => setState(() => _selectedMood = mood),
                    selectedColor: mood.color.withValues(alpha: 0.20),
                    side: BorderSide(
                      color: isSelected ? mood.color : Colors.transparent,
                    ),
                  );
                }).toList(),
              ),
              const SizedBox(height: 28),
              FilledButton.icon(
                onPressed: _save,
                icon: const Icon(Icons.save_rounded),
                label: const Text('保存'),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _EmptyState extends StatelessWidget {
  const _EmptyState({required this.query});

  final String query;

  @override
  Widget build(BuildContext context) {
    final hasQuery = query.trim().isNotEmpty;

    return Center(
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Icon(
              Icons.menu_book_rounded,
              size: 64,
              color: Colors.black38,
            ),
            const SizedBox(height: 16),
            Text(
              hasQuery ? '検索結果がありません' : 'まだ日記がありません',
              style: Theme.of(
                context,
              ).textTheme.titleLarge?.copyWith(fontWeight: FontWeight.w700),
            ),
            const SizedBox(height: 8),
            Text(
              hasQuery ? '検索条件を変えてみてください。' : '右下の「新規作成」から最初の日記を書けます。',
              textAlign: TextAlign.center,
              style: Theme.of(
                context,
              ).textTheme.bodyMedium?.copyWith(color: Colors.black54),
            ),
          ],
        ),
      ),
    );
  }
}

enum DiaryDetailAction { updated, deleted }

class _DiaryDetailResult {
  _DiaryDetailResult.updated(this.entry) : action = DiaryDetailAction.updated;

  _DiaryDetailResult.deleted(this.entry) : action = DiaryDetailAction.deleted;

  final DiaryDetailAction action;
  final DiaryEntry? entry;
}

List<String> _parseTags(String raw) {
  return raw
      .split(',')
      .map((tag) => tag.trim())
      .where((tag) => tag.isNotEmpty)
      .toSet()
      .toList();
}

String _formatDate(DateTime dateTime) {
  final yyyy = dateTime.year.toString().padLeft(4, '0');
  final mm = dateTime.month.toString().padLeft(2, '0');
  final dd = dateTime.day.toString().padLeft(2, '0');
  final hh = dateTime.hour.toString().padLeft(2, '0');
  final min = dateTime.minute.toString().padLeft(2, '0');
  return '$yyyy/$mm/$dd $hh:$min';
}
