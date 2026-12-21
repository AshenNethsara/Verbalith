import 'package:flutter/material.dart';
import '../../core/theme.dart';
import '../../data/dictionary_autofill_service.dart';
import '../../domain/vault_word.dart';

class WordEditorSheet extends StatefulWidget {
  final VaultWord? existing;
  const WordEditorSheet({super.key, this.existing});

  @override
  State<WordEditorSheet> createState() => _WordEditorSheetState();
}

class _WordEditorSheetState extends State<WordEditorSheet> {
  final _formKey = GlobalKey<FormState>();
  late final TextEditingController _wordCtrl;
  late final TextEditingController _ipaCtrl;
  late final TextEditingController _tagsCtrl;
  late final TextEditingController _meaningCtrl;
  late final TextEditingController _exampleCtrl;
  late final TextEditingController _synonymsCtrl;
  late final TextEditingController _antonymsCtrl;
  late final TextEditingController _collocationsCtrl;
  late final TextEditingController _familyCtrl;
  late final TextEditingController _sinhalaCtrl;
  late final TextEditingController _noteCtrl;

  String _pos = 'Verb';
  bool _loadingAutoFill = false;
  String? _autoFillStatus;

  @override
  void initState() {
    super.initState();
    final w = widget.existing;
    _pos = w?.pos ?? 'Verb';
    _wordCtrl = TextEditingController(text: w?.word ?? '');
    _ipaCtrl = TextEditingController(text: w?.ipa ?? '');
    _tagsCtrl = TextEditingController(text: w?.tags.join(', ') ?? '');
    _meaningCtrl = TextEditingController(text: w?.meaning ?? '');
    _exampleCtrl = TextEditingController(text: w?.example ?? '');
    _synonymsCtrl = TextEditingController(text: w?.synonyms.join(', ') ?? '');
    _antonymsCtrl = TextEditingController(text: w?.antonyms.join(', ') ?? '');
    _collocationsCtrl = TextEditingController(text: w?.collocations.join(', ') ?? '');
    _familyCtrl = TextEditingController(text: w?.wordFamily.join(', ') ?? '');
    _sinhalaCtrl = TextEditingController(text: w?.sinhalaHint ?? '');
    _noteCtrl = TextEditingController(text: w?.personalNote ?? '');
  }

  @override
  void dispose() {
    _wordCtrl.dispose();
    _ipaCtrl.dispose();
    _tagsCtrl.dispose();
    _meaningCtrl.dispose();
    _exampleCtrl.dispose();
    _synonymsCtrl.dispose();
    _antonymsCtrl.dispose();
    _collocationsCtrl.dispose();
    _familyCtrl.dispose();
    _sinhalaCtrl.dispose();
    _noteCtrl.dispose();
    super.dispose();
  }

  List<String> _parseCsv(String raw) =>
      raw.split(',').map((e) => e.trim()).where((e) => e.isNotEmpty).toList();

  Future<void> _runAutoFill() async {
    final query = _wordCtrl.text.trim();
    if (query.isEmpty) {
      setState(() => _autoFillStatus = 'Type a word first to auto-fill.');
      return;
    }
    setState(() {
      _loadingAutoFill = true;
      _autoFillStatus = 'Looking up online dictionary...';
    });
    final res = await DictionaryAutoFillService.lookup(query);
    if (!mounted) return;
    if (res == null) {
      setState(() {
        _loadingAutoFill = false;
        _autoFillStatus = 'Offline or not found — fill manually below.';
      });
      return;
    }
    setState(() {
      _loadingAutoFill = false;
      _pos = res.pos;
      if (res.ipa.isNotEmpty) _ipaCtrl.text = res.ipa;
      if (res.meaning.isNotEmpty) _meaningCtrl.text = res.meaning;
      if (res.example.isNotEmpty) _exampleCtrl.text = res.example;
      if (res.synonyms.isNotEmpty) _synonymsCtrl.text = res.synonyms.join(', ');
      if (res.antonyms.isNotEmpty) _antonymsCtrl.text = res.antonyms.join(', ');
      _autoFillStatus = 'Auto-filled — edit freely before saving.';
    });
  }

  void _submit() {
    if (!_formKey.currentState!.validate()) return;
    final now = DateTime.now().millisecondsSinceEpoch;
    final old = widget.existing;
    final word = VaultWord(
      id: old?.id ?? 'v_$now',
      word: _wordCtrl.text.trim(),
      pos: _pos,
      ipa: _ipaCtrl.text.trim(),
      meaning: _meaningCtrl.text.trim(),
      example: _exampleCtrl.text.trim(),
      synonyms: _parseCsv(_synonymsCtrl.text),
      antonyms: _parseCsv(_antonymsCtrl.text),
      collocations: _parseCsv(_collocationsCtrl.text),
      wordFamily: _parseCsv(_familyCtrl.text),
      sinhalaHint: _sinhalaCtrl.text.trim(),
      personalNote: _noteCtrl.text.trim(),
      tags: _parseCsv(_tagsCtrl.text),
      starred: old?.starred ?? false,
      status: old?.status ?? WordStatus.newWord,
      reviews: old?.reviews ?? 0,
      lapses: old?.lapses ?? 0,
      stability: old?.stability ?? 0.0,
      difficulty: old?.difficulty ?? 5.0,
      intervalDays: old?.intervalDays ?? 0,
      dueAt: old?.dueAt ?? 0,
      userSentences: old?.userSentences ?? const [],
      createdAt: old?.createdAt ?? now,
    );
    Navigator.of(context).pop(word);
  }

  @override
  Widget build(BuildContext context) {
    final bottomInset = MediaQuery.of(context).viewInsets.bottom;
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Container(
      decoration: BoxDecoration(
        color: isDark ? VerbalithColors.surfaceDark : VerbalithColors.surfaceLight,
        borderRadius: const BorderRadius.vertical(top: Radius.circular(28)),
      ),
      padding: EdgeInsets.fromLTRB(20, 16, 20, 20 + bottomInset),
      child: SingleChildScrollView(
        child: Form(
          key: _formKey,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    widget.existing == null ? 'Add Word to Vault' : 'Edit Word',
                    style: const TextStyle(fontSize: 18, fontWeight: FontWeight.w700),
                  ),
                  IconButton(
                    onPressed: () => Navigator.of(context).pop(),
                    icon: const Icon(Icons.close_rounded, size: 20),
                  ),
                ],
              ),
              const SizedBox(height: 8),
              Row(
                children: [
                  Expanded(
                    child: TextFormField(
                      controller: _wordCtrl,
                      textInputAction: TextInputAction.next,
                      decoration: const InputDecoration(
                        labelText: 'Word *',
                        hintText: 'e.g., lucid, pragmatic',
                      ),
                      validator: (v) =>
                          (v == null || v.trim().isEmpty) ? 'Required' : null,
                    ),
                  ),
                  const SizedBox(width: 8),
                  FilledButton.tonalIcon(
                    onPressed: _loadingAutoFill ? null : _runAutoFill,
                    icon: _loadingAutoFill
                        ? const SizedBox(
                            width: 14,
                            height: 14,
                            child: CircularProgressIndicator(strokeWidth: 2),
                          )
                        : const Icon(Icons.auto_fix_high_rounded, size: 16),
                    label: const Text('Auto-fill'),
                    style: FilledButton.styleFrom(
                      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 14),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(14),
                      ),
                    ),
                  ),
                ],
              ),
              if (_autoFillStatus != null) ...[
                const SizedBox(height: 6),
                Text(
                  _autoFillStatus!,
                  style: TextStyle(
                    fontSize: 11,
                    color: isDark ? Colors.white60 : Colors.black54,
                  ),
                ),
              ],
              const SizedBox(height: 12),
              Row(
                children: [
                  Expanded(
                    child: DropdownButtonFormField<String>(
                      value: _pos,
                      decoration: const InputDecoration(labelText: 'POS'),
                      items: const ['Verb', 'Noun', 'Adjective', 'Adverb']
                          .map((p) => DropdownMenuItem(value: p, child: Text(p)))
                          .toList(),
                      onChanged: (v) {
                        if (v != null) setState(() => _pos = v);
                      },
                    ),
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: TextFormField(
                      controller: _ipaCtrl,
                      decoration: const InputDecoration(
                        labelText: 'IPA',
                        hintText: '/ˈluː.sɪd/',
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 12),
              TextFormField(
                controller: _tagsCtrl,
                decoration: const InputDecoration(
                  labelText: 'Custom Tags (comma separated)',
                  hintText: 'Books, Work, Podcasts',
                ),
              ),
              const SizedBox(height: 12),
              TextFormField(
                controller: _meaningCtrl,
                decoration: const InputDecoration(
                  labelText: 'Meaning *',
                  hintText: 'Clear, concise definition',
                ),
                validator: (v) =>
                    (v == null || v.trim().isEmpty) ? 'Required' : null,
              ),
              const SizedBox(height: 12),
              TextFormField(
                controller: _exampleCtrl,
                maxLines: 2,
                decoration: const InputDecoration(
                  labelText: 'Example Sentence',
                  hintText: 'Used in Context Cloze drill',
                ),
              ),
              const SizedBox(height: 12),
              Theme(
                data: Theme.of(context).copyWith(dividerColor: Colors.transparent),
                child: ExpansionTile(
                  tilePadding: EdgeInsets.zero,
                  initiallyExpanded: widget.existing?.hasDeepDetails ?? false,
                  title: const Text(
                    'Deep Vocab Fields (Optional)',
                    style: TextStyle(fontSize: 13, fontWeight: FontWeight.w600),
                  ),
                  children: [
                    TextFormField(
                      controller: _synonymsCtrl,
                      decoration: const InputDecoration(
                        labelText: 'Synonyms',
                        hintText: 'clear, articulate, coherent',
                      ),
                    ),
                    const SizedBox(height: 10),
                    TextFormField(
                      controller: _antonymsCtrl,
                      decoration: const InputDecoration(
                        labelText: 'Antonyms',
                        hintText: 'obscure, muddled',
                      ),
                    ),
                    const SizedBox(height: 10),
                    TextFormField(
                      controller: _collocationsCtrl,
                      decoration: const InputDecoration(
                        labelText: 'Collocations',
                        hintText: 'lucid explanation, lucid prose',
                      ),
                    ),
                    const SizedBox(height: 10),
                    TextFormField(
                      controller: _familyCtrl,
                      decoration: const InputDecoration(
                        labelText: 'Word Family',
                        hintText: 'lucidity (n), lucidly (adv)',
                      ),
                    ),
                    const SizedBox(height: 10),
                    TextFormField(
                      controller: _sinhalaCtrl,
                      decoration: const InputDecoration(
                        labelText: 'Sinhala Hint',
                        hintText: 'පැහැදිලි / නිරවුල්',
                      ),
                    ),
                    const SizedBox(height: 10),
                    TextFormField(
                      controller: _noteCtrl,
                      decoration: const InputDecoration(
                        labelText: 'Personal Note / Source',
                        hintText: 'Where you encountered this word',
                      ),
                    ),
                    const SizedBox(height: 8),
                  ],
                ),
              ),
              const SizedBox(height: 14),
              SizedBox(
                width: double.infinity,
                child: FilledButton(
                  onPressed: _submit,
                  style: FilledButton.styleFrom(
                    backgroundColor: VerbalithColors.indigo,
                    foregroundColor: Colors.white,
                    padding: const EdgeInsets.symmetric(vertical: 14),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(16),
                    ),
                  ),
                  child: Text(
                    widget.existing == null ? 'Save to Vault' : 'Update Word',
                    style: const TextStyle(fontWeight: FontWeight.w600),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
