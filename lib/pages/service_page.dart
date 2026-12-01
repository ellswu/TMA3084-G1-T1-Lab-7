import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';

import '../models/service_item.dart';
import '../services/auth_service.dart';
import '../services/service_repository.dart';
import '../theme/app_theme.dart';
import '../utils/messages.dart';
import '../widgets/service_card.dart';
import '../widgets/service_form.dart';

class ServicePage extends StatefulWidget {
  const ServicePage({
    super.key,
    required this.user,
    this.repository,
    this.auth,
  });

  final ServiceRepository? repository;
  final AuthService? auth;

  final User user;

  @override
  State<ServicePage> createState() => _ServicePageState();
}

class _ServicePageState extends State<ServicePage> {
  late final _repository =
      widget.repository ?? ServiceRepository(widget.user.uid);
  late final Stream<List<ServiceItem>> _services = _repository.watchAll();

  String _query = '';

  void _openForm([ServiceItem? item]) {
    showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      useSafeArea: true,
      showDragHandle: true,
      builder: (_) => ServiceForm(repository: _repository, item: item),
    );
  }

  Future<void> _confirmDelete(ServiceItem item) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        icon: const Icon(Icons.warning_amber_rounded),
        title: const Text('Delete service?'),
        content: Text('"${item.title}" will be permanently removed.'),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(dialogContext).pop(false),
            child: const Text('Cancel'),
          ),
          FilledButton(
            style: FilledButton.styleFrom(backgroundColor: Colors.red.shade700),
            onPressed: () => Navigator.of(dialogContext).pop(true),
            child: const Text('Delete'),
          ),
        ],
      ),
    );
    if (confirmed != true) return;
    try {
      await _repository.delete(item.id);
      if (!mounted) return;
      showMessage(context, 'Service deleted');
    } catch (_) {
      if (!mounted) return;
      showMessage(context, 'Could not delete the service.', isError: true);
    }
  }

  Future<void> _logout() async {
    try {
      // AuthGate returns to the Home page automatically.
      await (widget.auth ?? AuthService()).logout();
    } catch (_) {
      if (!mounted) return;
      showMessage(context, 'Logout failed. Try again.', isError: true);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('My Services'),
        actions: [
          IconButton(
            tooltip: 'Logout',
            icon: const Icon(Icons.logout),
            onPressed: _logout,
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => _openForm(),
        icon: const Icon(Icons.add),
        label: const Text('Add Service'),
      ),
      body: StreamBuilder<List<ServiceItem>>(
        stream: _services,
        builder: (context, snapshot) {
          if (snapshot.hasError) {
            return const Center(
              child: Padding(
                padding: EdgeInsets.all(24),
                child: Text(
                  'Could not load services. Check your connection '
                  'and Firestore rules.',
                  textAlign: TextAlign.center,
                ),
              ),
            );
          }
          if (!snapshot.hasData) {
            return const Center(child: CircularProgressIndicator());
          }
          return _buildList(snapshot.data!);
        },
      ),
    );
  }

  Widget _buildBanner(int count) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          colors: [AppTheme.forest, Color(0xFF2A7A68)],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(20),
      ),
      child: Row(
        children: [
          const Icon(Icons.hive, size: 44, color: AppTheme.honey),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  'Welcome back!',
                  style: TextStyle(
                    color: Colors.white,
                    fontSize: 20,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                Text(
                  widget.user.email ?? '',
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(color: Colors.white70),
                ),
              ],
            ),
          ),
          const SizedBox(width: 12),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
            decoration: BoxDecoration(
              color: AppTheme.honey,
              borderRadius: BorderRadius.circular(14),
            ),
            child: Column(
              children: [
                Text(
                  '$count',
                  style: const TextStyle(
                    color: AppTheme.forest,
                    fontSize: 20,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const Text('Total', style: TextStyle(color: AppTheme.forest)),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildMessage(IconData icon, String text) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.only(top: 48),
        child: Column(
          children: [
            Icon(icon, size: 72, color: AppTheme.forest),
            const SizedBox(height: 12),
            Text(text, textAlign: TextAlign.center),
          ],
        ),
      ),
    );
  }

  Widget _buildList(List<ServiceItem> items) {
    final query = _query.trim().toLowerCase();
    final visible = items
        .where(
          (item) =>
              item.title.toLowerCase().contains(query) ||
              item.description.toLowerCase().contains(query),
        )
        .toList();

    return LayoutBuilder(
      builder: (context, constraints) {
        // 1 column on phones, 2 on tablets, 3 on wide screens.
        final width = constraints.maxWidth;
        final columns = width >= 1000 ? 3 : (width >= 650 ? 2 : 1);
        final cardWidth = (width - 32 - 12 * (columns - 1)) / columns;

        return SingleChildScrollView(
          padding: const EdgeInsets.fromLTRB(16, 12, 16, 96),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              _buildBanner(items.length),
              const SizedBox(height: 12),
              TextField(
                onChanged: (value) => setState(() => _query = value),
                decoration: const InputDecoration(
                  hintText: 'Search your services',
                  prefixIcon: Icon(Icons.search),
                  isDense: true,
                ),
              ),
              const SizedBox(height: 12),
              if (items.isEmpty)
                _buildMessage(
                  Icons.hive_outlined,
                  'Your hive is empty. Add your first service.',
                )
              else if (visible.isEmpty)
                _buildMessage(Icons.search_off, 'No matching services.')
              else
                Wrap(
                  spacing: 12,
                  runSpacing: 12,
                  children: [
                    for (final item in visible)
                      SizedBox(
                        key: ValueKey(item.id),
                        width: cardWidth,
                        child: ServiceCard(
                          item: item,
                          onEdit: () => _openForm(item),
                          onDelete: () => _confirmDelete(item),
                        ),
                      ),
                  ],
                ),
            ],
          ),
        );
      },
    );
  }
}
