import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_markdown/flutter_markdown.dart';
import 'package:image_picker/image_picker.dart';
import 'package:uuid/uuid.dart';
import '../../../core/models/journal_category.dart';
import '../../../core/models/journal_entry.dart';
import '../../../core/models/mood_type.dart';
import '../../../core/utils/word_counter.dart';
import '../../../providers/journal_providers.dart';
import '../../../widgets/glass_card.dart';
import '../widgets/markdown_toolbar.dart';
import '../widgets/mood_picker_widget.dart';
import '../widgets/journal_template_selector.dart';

class FocusEditorScreen extends ConsumerStatefulWidget {
  final JournalEntry? initialEntry;

  const FocusEditorScreen({super.key, this.initialEntry});

  @override
  ConsumerState<FocusEditorScreen> createState() => _FocusEditorScreenState();
}

class _FocusEditorScreenState extends ConsumerState<FocusEditorScreen> with SingleTickerProviderStateMixin {
  late TextEditingController _titleController;
  late TextEditingController _contentController;
  late TextEditingController _tagsController;

  MoodType _selectedMood = MoodType.happy;
  String _selectedCategoryId = 'daily';
  List<String> _imagePaths = [];
  List<String> _tags = [];
  bool _isPreviewMode = false;
  bool _isSaving = false;
  bool _hasUnsavedChanges = false;

  @override
  void initState() {
    super.initState();
    final entry = widget.initialEntry;
    _titleController = TextEditingController(text: entry?.title ?? '');
    _contentController = TextEditingController(text: entry?.content ?? '');
    _tags = List<String>.from(entry?.tags ?? []);
    _tagsController = TextEditingController(text: _tags.join(', '));
    _selectedMood = entry?.mood ?? MoodType.happy;
    _selectedCategoryId = entry?.categoryId ?? 'daily';
    _imagePaths = List<String>.from(entry?.imagePaths ?? []);

    _titleController.addListener(_onTextChanged);
    _contentController.addListener(_onTextChanged);
  }

  void _onTextChanged() {
    if (!_hasUnsavedChanges) {
      setState(() => _hasUnsavedChanges = true);
    }
  }

  Future<void> _pickImage() async {
    final picker = ImagePicker();
    final image = await picker.pickImage(source: ImageSource.gallery);
    if (image != null) {
      setState(() {
        _imagePaths.add(image.path);
        _hasUnsavedChanges = true;
      });
    }
  }

  Future<void> _saveJournalEntry() async {
    if (_titleController.text.trim().isEmpty && _contentController.text.trim().isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Please enter a title or content before saving.')),
      );
      return;
    }

    setState(() => _isSaving = true);

    final content = _contentController.text;
    final wordCount = WordCounter.countWords(content);
    final readingTime = WordCounter.calculateReadingTimeMinutes(content);

    final parsedTags = _tagsController.text
        .split(',')
        .map((t) => t.trim().replaceAll('#', ''))
        .where((t) => t.isNotEmpty)
        .toList();

    final entry = JournalEntry(
      id: widget.initialEntry?.id ?? const Uuid().v4(),
      title: _titleController.text.trim(),
      content: content,
      createdAt: widget.initialEntry?.createdAt ?? DateTime.now(),
      updatedAt: DateTime.now(),
      mood: _selectedMood,
      categoryId: _selectedCategoryId,
      tags: parsedTags,
      imagePaths: _imagePaths,
      isFavorite: widget.initialEntry?.isFavorite ?? false,
      isPinned: widget.initialEntry?.isPinned ?? false,
      isArchived: widget.initialEntry?.isArchived ?? false,
      wordCount: wordCount,
      readingTimeMinutes: readingTime,
    );

    await ref.read(journalListProvider.notifier).saveEntry(entry);

    if (mounted) {
      setState(() {
        _isSaving = false;
        _hasUnsavedChanges = false;
      });
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Journal saved successfully! ✨')),
      );
    }
  }

  @override
  void dispose() {
    _titleController.dispose();
    _contentController.dispose();
    _tagsController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final wordCount = WordCounter.countWords(_contentController.text);
    final charCount = WordCounter.countCharacters(_contentController.text);
    final readingTime = WordCounter.calculateReadingTimeMinutes(_contentController.text);

    return Scaffold(
      appBar: AppBar(
        title: Text(widget.initialEntry != null ? 'Edit Entry' : 'Focus Mode'),
        actions: [
          IconButton(
            icon: Icon(_isPreviewMode ? Icons.edit_note : Icons.visibility_outlined),
            tooltip: _isPreviewMode ? 'Edit Mode' : 'Markdown Preview',
            onPressed: () => setState(() => _isPreviewMode = !_isPreviewMode),
          ),
          JournalTemplateSelector(
            onSelect: (template) {
              setState(() {
                _titleController.text = template.title;
                _contentController.text = template.templateContent;
                _selectedCategoryId = template.categoryId;
                _hasUnsavedChanges = true;
              });
            },
          ),
          IconButton(
            icon: const Icon(Icons.add_a_photo_outlined),
            tooltip: 'Attach Image',
            onPressed: _pickImage,
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: _isSaving ? null : _saveJournalEntry,
        backgroundColor: theme.primaryColor,
        icon: _isSaving
            ? const SizedBox(
                width: 20,
                height: 20,
                child: CircularProgressIndicator(color: Colors.white, strokeWidth: 2),
              )
            : Icon(_hasUnsavedChanges ? Icons.save_rounded : Icons.check_circle_outline),
        label: Text(_hasUnsavedChanges ? 'Save Entry' : 'Saved'),
      ),
      body: SafeArea(
        child: Column(
          children: [
            // Top Options Bar: Mood & Category
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16.0, vertical: 8.0),
              child: Column(
                children: [
                  MoodPickerWidget(
                    selectedMood: _selectedMood,
                    onMoodSelected: (mood) {
                      setState(() {
                        _selectedMood = mood;
                        _hasUnsavedChanges = true;
                      });
                    },
                  ),
                  const SizedBox(height: 12),
                  Row(
                    children: [
                      Expanded(
                        child: DropdownButtonFormField<String>(
                          initialValue: _selectedCategoryId,
                          decoration: InputDecoration(
                            contentPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
                            border: OutlineInputBorder(borderRadius: BorderRadius.circular(14)),
                            labelText: 'Category',
                          ),
                          items: JournalCategory.defaultCategories.map((c) {
                            return DropdownMenuItem(
                              value: c.id,
                              child: Row(
                                children: [
                                  Icon(c.icon, size: 18, color: c.color),
                                  const SizedBox(width: 8),
                                  Text(c.name),
                                ],
                              ),
                            );
                          }).toList(),
                          onChanged: (val) {
                            if (val != null) {
                              setState(() {
                                _selectedCategoryId = val;
                                _hasUnsavedChanges = true;
                              });
                            }
                          },
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: TextField(
                          controller: _tagsController,
                          decoration: InputDecoration(
                            contentPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
                            border: OutlineInputBorder(borderRadius: BorderRadius.circular(14)),
                            labelText: 'Tags (comma separated)',
                            hintText: 'life, reflection',
                          ),
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),

            // Live Markdown Toolbar
            if (!_isPreviewMode)
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 16.0, vertical: 4.0),
                child: MarkdownToolbar(controller: _contentController),
              ),

            // Editor or Preview Box
            Expanded(
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 16.0, vertical: 8.0),
                child: GlassCard(
                  padding: const EdgeInsets.all(20),
                  child: _isPreviewMode
                      ? Markdown(
                          data: '# ${_titleController.text}\n\n${_contentController.text}',
                        )
                      : Column(
                          children: [
                            TextField(
                              controller: _titleController,
                              style: theme.textTheme.headlineMedium,
                              decoration: const InputDecoration(
                                hintText: 'Title your thoughts...',
                                border: InputBorder.none,
                              ),
                            ),
                            const Divider(height: 24),
                            Expanded(
                              child: TextField(
                                controller: _contentController,
                                maxLines: null,
                                keyboardType: TextInputType.multiline,
                                style: theme.textTheme.bodyLarge,
                                decoration: const InputDecoration(
                                  hintText: 'Start writing distraction-free...',
                                  border: InputBorder.none,
                                ),
                              ),
                            ),
                          ],
                        ),
                ),
              ),
            ),

            // Bottom Metadata Bar: Words, Reading Time, Status
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
              decoration: BoxDecoration(
                color: theme.colorScheme.surface,
                border: Border(top: BorderSide(color: theme.dividerColor.withAlpha(50))),
              ),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Row(
                    children: [
                      const Icon(Icons.timer_outlined, size: 16, color: Colors.grey),
                      const SizedBox(width: 4),
                      Text('$readingTime min read', style: theme.textTheme.bodySmall),
                      const SizedBox(width: 16),
                      Text('$wordCount words', style: theme.textTheme.bodySmall),
                      const SizedBox(width: 16),
                      Text('$charCount chars', style: theme.textTheme.bodySmall),
                    ],
                  ),
                  Text(
                    _hasUnsavedChanges ? 'Unsaved changes' : 'All changes saved',
                    style: TextStyle(
                      fontSize: 12,
                      color: _hasUnsavedChanges ? Colors.orange : Colors.green,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
