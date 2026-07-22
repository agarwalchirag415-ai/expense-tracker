import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../providers/theme_provider.dart';
import '../providers/transaction_provider.dart';

class SettingsScreen extends StatelessWidget {
  const SettingsScreen({super.key});

  Future<void> _confirmClearData(BuildContext context) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Clear all data?'),
        content: const Text(
          'This will permanently delete every transaction. This action '
          'cannot be undone.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(false),
            child: const Text('Cancel'),
          ),
          FilledButton.tonal(
            onPressed: () => Navigator.of(context).pop(true),
            child: const Text('Clear'),
          ),
        ],
      ),
    );

    if (confirmed != true || !context.mounted) return;

    final provider = context.read<TransactionProvider>();
    for (final t in List.of(provider.allTransactions)) {
      await provider.deleteTransaction(t.id);
    }

    if (context.mounted) {
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(const SnackBar(content: Text('All data cleared')));
    }
  }

  @override
  Widget build(BuildContext context) {
    final themeProvider = context.watch<ThemeProvider>();

    return ListView(
      padding: const EdgeInsets.symmetric(vertical: 12),
      children: [
        const _SectionHeader('Appearance'),
        SwitchListTile(
          secondary: const Icon(Icons.dark_mode_rounded),
          title: const Text('Dark mode'),
          value: themeProvider.isDarkMode,
          onChanged: (_) => themeProvider.toggleTheme(),
        ),
        const _SectionHeader('Data'),
        ListTile(
          leading: const Icon(Icons.delete_forever_rounded),
          title: const Text('Clear all data'),
          subtitle: const Text('Permanently delete every transaction'),
          onTap: () => _confirmClearData(context),
        ),
        const _SectionHeader('About'),
        const ListTile(
          leading: Icon(Icons.info_outline_rounded),
          title: Text('Expense Tracker'),
          subtitle: Text('Version 1.0.0'),
        ),
        const ListTile(
          leading: Icon(Icons.code_rounded),
          title: Text('Built with Flutter'),
          subtitle: Text('Provider · SQLite · fl_chart'),
        ),
      ],
    );
  }
}

class _SectionHeader extends StatelessWidget {
  const _SectionHeader(this.title);
  final String title;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(20, 20, 20, 8),
      child: Text(
        title.toUpperCase(),
        style: TextStyle(
          fontSize: 12,
          fontWeight: FontWeight.bold,
          letterSpacing: 0.5,
          color: Theme.of(context).colorScheme.primary,
        ),
      ),
    );
  }
}
