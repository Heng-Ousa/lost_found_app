import 'dart:math';
import 'package:flutter/material.dart';
import 'ai_api.dart';

class ReportScreen extends StatefulWidget {
  const ReportScreen({super.key});
  @override
  State<ReportScreen> createState() => _ReportScreenState();
}

class _ReportScreenState extends State<ReportScreen> {
  final _api = AiApi();
  final _name = TextEditingController(),
      _description = TextEditingController(),
      _color = TextEditingController(),
      _brand = TextEditingController(),
      _reward = TextEditingController(),
      _storage = TextEditingController();
  final _form = GlobalKey<FormState>();
  final _requestId = _draftId();
  String _type = 'LOST';
  String? _category, _error, _busy, _review;
  List<Json> _categories = [];
  ItemPhoto? _photo;
  DateTime _date = DateTime.now();

  static String _draftId() {
    final random = Random.secure();
    final bytes = List.generate(16, (_) => random.nextInt(256));
    bytes[6] = (bytes[6] & 15) | 64;
    bytes[8] = (bytes[8] & 63) | 128;
    final hex = bytes.map((n) => n.toRadixString(16).padLeft(2, '0')).join();
    return '${hex.substring(0, 8)}-${hex.substring(8, 12)}-${hex.substring(12, 16)}-${hex.substring(16, 20)}-${hex.substring(20)}';
  }

  @override
  void initState() {
    super.initState();
    _loadCategories();
  }

  Future<void> _loadCategories() => _run('Loading categories', () async {
    final result = await _api.categories();
    if (mounted) setState(() => _categories = result);
  });

  Future<void> _run(String action, Future<void> Function() task) async {
    if (_busy != null) return;
    setState(() {
      _busy = action;
      _error = null;
    });
    try {
      await task();
    } catch (e) {
      if (mounted) setState(() => _error = aiError(e));
    } finally {
      if (mounted) setState(() => _busy = null);
    }
  }

  Future<void> _suggest() => _run('Reading photo', () async {
    final suggestion = await _api.suggest(_photo!, _categories);
    if (!mounted) return;
    final fields = {
      'name': _name,
      'description': _description,
      'color': _color,
      'brand': _brand,
    };
    var changed = false;
    for (final entry in fields.entries) {
      final value = suggestion[entry.key];
      if (entry.value.text.trim().isEmpty &&
          value is String &&
          value.isNotEmpty) {
        entry.value.text = value;
        changed = true;
      }
    }
    if (_category == null &&
        _categories.any((c) => c['id'] == suggestion['categoryId'])) {
      _category = suggestion['categoryId'];
      changed = true;
    }
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          changed
              ? 'Review the suggested details before submitting.'
              : 'No additional details found.',
        ),
      ),
    );
  });

  Future<void> _extract() => _run('Reading text', () async {
    final text = await _api.extract(_photo!);
    if (!mounted) return;
    final use = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Text from photo'),
        content: SingleChildScrollView(
          child: SelectableText(text.trim().isEmpty ? 'No text found.' : text),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: const Text('Close'),
          ),
          if (text.trim().isNotEmpty)
            FilledButton(
              onPressed: () => Navigator.pop(ctx, true),
              child: const Text('Add to description'),
            ),
        ],
      ),
    );
    if (use == true && mounted) {
      final combined = [
        _description.text.trim(),
        text.trim(),
      ].where((s) => s.isNotEmpty).join('\n');
      if (combined.length > 4000) {
        setState(
          () => _error = 'The combined description exceeds 4,000 characters.',
        );
        return;
      }
      _description.text = combined;
    }
  });

  Future<void> _checkText() => _run('Checking report', () async {
    final name = _name.text.trim(), description = _description.text.trim();
    if (name.isEmpty || description.isEmpty) {
      setState(
        () => _error = 'Enter a name and description to check the text.',
      );
      return;
    }
    final review = await _api.moderate(name, description);
    if (mounted) {
      setState(() => _review = '${review["decision"]}: ${review["reason"]}');
    }
  });

  Future<void> _submit() async {
    if (!_form.currentState!.validate()) return;
    await _run('Submitting report', () async {
      final name = _name.text.trim(), description = _description.text.trim();
      await _api.submit({
        'clientRequestId': _requestId,
        'type': _type,
        'name': name,
        'description': description,
        'categoryId': _category,
        if (_type == 'LOST' && _reward.text.trim().isNotEmpty)
          'rewardAmount': double.parse(_reward.text.trim()),
        if (_type == 'FOUND' && _storage.text.trim().isNotEmpty)
          'storageLocation': _storage.text.trim(),
        'dateTime': _date.toUtc().toIso8601String(),
        if (_color.text.trim().isNotEmpty) 'color': _color.text.trim(),
        if (_brand.text.trim().isNotEmpty) 'brand': _brand.text.trim(),
      }, _photo);
      if (mounted) Navigator.pop(context, true);
    });
  }

  @override
  void dispose() {
    for (final field in [
      _name,
      _description,
      _color,
      _brand,
      _reward,
      _storage,
    ]) {
      field.dispose();
    }
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    return Scaffold(
      appBar: AppBar(
        leading: const CloseButton(),
        title: const Text('REPORT AN ITEM'),
      ),
      body: SafeArea(
        child: Form(
          key: _form,
          child: ListView(
            padding: const EdgeInsets.all(20),
            children: [
              AbsorbPointer(
                absorbing: _busy != null,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    SegmentedButton<String>(
                      segments: const [
                        ButtonSegment(
                          value: 'LOST',
                          label: Text('I lost something'),
                        ),
                        ButtonSegment(
                          value: 'FOUND',
                          label: Text('I found something'),
                        ),
                      ],
                      selected: {_type},
                      showSelectedIcon: false,
                      onSelectionChanged: (value) =>
                          setState(() => _type = value.first),
                    ),
                    const SizedBox(height: 14),
                    Row(
                      children: [
                        OutlinedButton(
                          onPressed: () => _run('Opening photos', () async {
                            final photo = await ItemPhoto.pick();
                            if (mounted && photo != null) {
                              setState(() => _photo = photo);
                            }
                          }),
                          child: const SizedBox(
                            height: 78,
                            child: Column(
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: [
                                Icon(Icons.add_a_photo_outlined),
                                Text('Add photo'),
                              ],
                            ),
                          ),
                        ),
                        if (_photo != null) ...[
                          const SizedBox(width: 10),
                          ClipRRect(
                            borderRadius: BorderRadius.circular(12),
                            child: Image.memory(
                              _photo!.bytes,
                              width: 80,
                              height: 80,
                              fit: BoxFit.cover,
                              cacheWidth: 200,
                            ),
                          ),
                          IconButton(
                            tooltip: 'Remove photo',
                            onPressed: () => setState(() => _photo = null),
                            icon: const Icon(Icons.close),
                          ),
                        ],
                      ],
                    ),
                    if (_photo != null)
                      Wrap(
                        spacing: 8,
                        children: [
                          TextButton.icon(
                            onPressed: _suggest,
                            icon: const Icon(Icons.auto_awesome_outlined),
                            label: const Text('Photo autofill'),
                          ),
                          TextButton.icon(
                            onPressed: _extract,
                            icon: const Icon(Icons.text_snippet_outlined),
                            label: const Text('Extract text'),
                          ),
                        ],
                      ),
                    const SizedBox(height: 16),
                    TextFormField(
                      controller: _name,
                      maxLength: 200,
                      decoration: const InputDecoration(
                        labelText: 'Item name',
                        counterText: '',
                      ),
                      validator: (v) => v == null || v.trim().isEmpty
                          ? 'Enter the item name.'
                          : null,
                    ),
                    const SizedBox(height: 14),
                    Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Expanded(
                          child: DropdownButtonFormField<String>(
                            key: ValueKey(_category),
                            initialValue: _category,
                            isExpanded: true,
                            decoration: const InputDecoration(
                              labelText: 'Category',
                            ),
                            items: _categories
                                .map(
                                  (c) => DropdownMenuItem(
                                    value: c['id'] as String,
                                    child: Text(
                                      c['name'],
                                      overflow: TextOverflow.ellipsis,
                                    ),
                                  ),
                                )
                                .toList(),
                            onChanged: (v) => setState(() => _category = v),
                            validator: (v) =>
                                v == null ? 'Select a category.' : null,
                          ),
                        ),
                        const SizedBox(width: 8),
                        Expanded(
                          child: TextFormField(
                            controller: _color,
                            maxLength: 50,
                            decoration: const InputDecoration(
                              labelText: 'Color',
                              counterText: '',
                            ),
                          ),
                        ),
                      ],
                    ),
                    if (_categories.isEmpty && _busy == null)
                      TextButton(
                        onPressed: _loadCategories,
                        child: const Text('Reload categories'),
                      ),
                    const SizedBox(height: 14),
                    TextFormField(
                      controller: _brand,
                      maxLength: 100,
                      decoration: const InputDecoration(
                        labelText: 'Brand (optional)',
                        counterText: '',
                      ),
                    ),
                    const SizedBox(height: 14),
                    TextFormField(
                      controller: _description,
                      maxLines: 4,
                      maxLength: 4000,
                      decoration: const InputDecoration(
                        labelText: 'Description',
                        hintText:
                            'Marks, contents, or details only the owner would know.',
                      ),
                      onChanged: (_) {
                        if (_review != null) setState(() => _review = null);
                      },
                    ),
                    Align(
                      alignment: Alignment.centerLeft,
                      child: TextButton.icon(
                        onPressed: _checkText,
                        icon: const Icon(Icons.fact_check_outlined),
                        label: const Text('Check report text'),
                      ),
                    ),
                    if (_review != null) Text(_review!),
                    if (_type == 'FOUND')
                      TextFormField(
                        controller: _storage,
                        maxLength: 255,
                        decoration: const InputDecoration(
                          labelText: 'Storage location (optional)',
                          counterText: '',
                        ),
                      )
                    else
                      TextFormField(
                        controller: _reward,
                        keyboardType: const TextInputType.numberWithOptions(
                          decimal: true,
                        ),
                        decoration: const InputDecoration(
                          labelText: 'Reward (optional)',
                        ),
                        validator: (value) {
                          if (value == null || value.trim().isEmpty) {
                            return null;
                          }
                          final amount = double.tryParse(value.trim());
                          return amount == null ||
                                  !amount.isFinite ||
                                  amount < 0 ||
                                  amount >= 1e10
                              ? 'Enter a valid reward amount.'
                              : null;
                        },
                      ),
                    ListTile(
                      contentPadding: EdgeInsets.zero,
                      title: const Text('Date'),
                      subtitle: Text(
                        MaterialLocalizations.of(
                          context,
                        ).formatMediumDate(_date),
                      ),
                      trailing: const Icon(Icons.calendar_today_outlined),
                      onTap: () async {
                        final value = await showDatePicker(
                          context: context,
                          firstDate: DateTime(2000),
                          lastDate: DateTime.now(),
                          initialDate: _date,
                        );
                        if (mounted && value != null) {
                          setState(() => _date = value);
                        }
                      },
                    ),
                  ],
                ),
              ),
              if (_error != null)
                Padding(
                  padding: const EdgeInsets.symmetric(vertical: 8),
                  child: Text(_error!, style: TextStyle(color: colors.error)),
                ),
              if (_busy != null) const LinearProgressIndicator(),
              const SizedBox(height: 10),
              FilledButton(
                onPressed: _busy == null ? _submit : null,
                child: Text(_busy ?? 'Submit report'),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
