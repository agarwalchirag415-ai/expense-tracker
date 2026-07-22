import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../models/category.dart';
import '../providers/transaction_provider.dart';

Future<void> showFilterSheet(BuildContext context) {
  return showModalBottomSheet(
    context: context,
    isScrollControlled: true,
    shape: const RoundedRectangleBorder(
      borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
    ),
    builder: (context) => const _FilterSheet(),
  );
}

class _FilterSheet extends StatelessWidget {
  const _FilterSheet();

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<TransactionProvider>();

    return SafeArea(
      child: Padding(
        padding: const EdgeInsets.fromLTRB(20, 16, 20, 20),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Text(
                  'Filters',
                  style: Theme.of(
                    context,
                  ).textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w700),
                ),
                const Spacer(),
                TextButton(
                  onPressed: () {
                    provider.clearFilters();
                    Navigator.of(context).pop();
                  },
                  child: const Text('Reset'),
                ),
              ],
            ),
            const SizedBox(height: 8),
            Text(
              'Date range',
              style: Theme.of(context).textTheme.labelLarge,
            ),
            const SizedBox(height: 8),
            Wrap(
              spacing: 8,
              children: DateFilter.values.map((filter) {
                return ChoiceChip(
                  label: Text(_dateFilterLabel(filter)),
                  selected: provider.dateFilter == filter,
                  onSelected: (_) => provider.setDateFilter(filter),
                );
              }).toList(),
            ),
            const SizedBox(height: 20),
            Text('Category', style: Theme.of(context).textTheme.labelLarge),
            const SizedBox(height: 8),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: [
                ChoiceChip(
                  label: const Text('All'),
                  selected: provider.categoryFilter == null,
                  onSelected: (_) => provider.setCategoryFilter(null),
                ),
                ...Categories.all.map(
                  (category) => ChoiceChip(
                    avatar: Icon(category.icon, size: 16),
                    label: Text(category.name),
                    selected: provider.categoryFilter == category.id,
                    onSelected: (_) => provider.setCategoryFilter(category.id),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 16),
            SizedBox(
              width: double.infinity,
              child: FilledButton(
                onPressed: () => Navigator.of(context).pop(),
                child: const Text('Apply'),
              ),
            ),
          ],
        ),
      ),
    );
  }

  String _dateFilterLabel(DateFilter filter) {
    return switch (filter) {
      DateFilter.all => 'All time',
      DateFilter.thisWeek => 'This week',
      DateFilter.thisMonth => 'This month',
      DateFilter.thisYear => 'This year',
    };
  }
}
