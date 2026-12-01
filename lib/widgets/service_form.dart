import 'dart:async';

import 'package:flutter/material.dart';

import '../models/service_item.dart';
import '../services/service_repository.dart';
import '../utils/messages.dart';
import '../utils/service_icons.dart';
import '../utils/validators.dart';
import 'loading_button.dart';

/// Bottom-sheet form used for both Create and Update.
class ServiceForm extends StatefulWidget {
  const ServiceForm({super.key, required this.repository, this.item});

  final ServiceRepository repository;
  final ServiceItem? item;

  @override
  State<ServiceForm> createState() => _ServiceFormState();
}

class _ServiceFormState extends State<ServiceForm> {
  final _formKey = GlobalKey<FormState>();
  late final _title = TextEditingController(text: widget.item?.title);
  late final _description = TextEditingController(
    text: widget.item?.description,
  );
  late String _icon = widget.item?.iconKey ?? 'repair';
  bool _saving = false;
  String? _error;

  bool get _isEditing => widget.item != null;

  @override
  void dispose() {
    _title.dispose();
    _description.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    if (!_formKey.currentState!.validate()) return;
    setState(() {
      _saving = true;
      _error = null;
    });
    final title = _title.text.trim();
    final description = _description.text.trim();
    try {
      final write = _isEditing
          ? widget.repository.update(widget.item!.id, title, description, _icon)
          : widget.repository.add(title, description, _icon);
      // Offline, a write only completes after reconnecting.
      await write.timeout(const Duration(seconds: 10));
      if (!mounted) return;
      showMessage(context, _isEditing ? 'Service updated' : 'Service added');
      Navigator.of(context).pop();
    } on TimeoutException {
      if (!mounted) return;
      showMessage(
        context,
        'No response yet. It will sync when online.',
        isError: true,
      );
      Navigator.of(context).pop();
    } catch (_) {
      if (!mounted) return;
      // Shown inside the sheet; a SnackBar would be hidden behind it.
      setState(() {
        _saving = false;
        _error = 'Could not save the service. Please try again.';
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      padding: EdgeInsets.fromLTRB(
        20,
        0,
        20,
        20 + MediaQuery.of(context).viewInsets.bottom,
      ),
      child: Form(
        key: _formKey,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(
              _isEditing ? 'Edit Service' : 'Add Service',
              style: Theme.of(context).textTheme.titleLarge,
            ),
            const SizedBox(height: 16),
            TextFormField(
              controller: _title,
              maxLength: 60,
              textCapitalization: TextCapitalization.words,
              validator: (v) => Validators.required(v, 'Title'),
              decoration: const InputDecoration(labelText: 'Service title'),
            ),
            const SizedBox(height: 8),
            TextFormField(
              controller: _description,
              maxLength: 300,
              minLines: 2,
              maxLines: 4,
              textCapitalization: TextCapitalization.sentences,
              validator: (v) => Validators.required(v, 'Description'),
              decoration: const InputDecoration(labelText: 'Description'),
            ),
            const SizedBox(height: 8),
            const Text('Choose an icon'),
            const SizedBox(height: 8),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: [
                for (final entry in serviceIcons.entries)
                  ChoiceChip(
                    label: Icon(entry.value),
                    tooltip: entry.key,
                    showCheckmark: false,
                    selected: _icon == entry.key,
                    onSelected: (_) => setState(() => _icon = entry.key),
                  ),
              ],
            ),
            const SizedBox(height: 20),
            if (_error != null) ...[
              Text(
                _error!,
                style: TextStyle(color: Theme.of(context).colorScheme.error),
              ),
              const SizedBox(height: 8),
            ],
            LoadingButton(
              loading: _saving,
              label: _isEditing ? 'Save Changes' : 'Add Service',
              onPressed: _save,
            ),
          ],
        ),
      ),
    );
  }
}
