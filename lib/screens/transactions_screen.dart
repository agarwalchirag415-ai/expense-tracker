import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../models/transaction.dart';
import '../providers/transaction_provider.dart';
import '../utils/formatters.dart';
import '../widgets/empty_state.dart';
import '../widgets/filter_sheet.dart';
import '../widgets/summary_card.dart';
import '../widgets/transaction_tile.dart';
import 'add_edit_transaction_screen.dart';

class TransactionsScreen extends StatelessWidget {
  const TransactionsScreen({super.key});

  Map<DateTime, List<MoneyTransaction>> _groupByDay(
    List<MoneyTransaction> transactions,
  ) {
    final Map<DateTime, List<MoneyTransaction>> grouped = {};
    for (final t in transactions) {
      final day = DateTime(t.date.year, t.date.month, t.date.day);
      grouped.putIfAbsent(day, () => []).add(t);
    }
    return grouped;
  }

  Future<void> _confirmDelete(
    BuildContext context,
    MoneyTransaction transaction,
  ) async {
    final provider = context.read<TransactionProvider>();
    await provider.deleteTransaction(transaction.id);
    if (!context.mounted) return;

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text('Deleted "${transaction.title}"'),
        action: SnackBarAction(
          label: 'Undo',
          onPressed: () => provider.restoreTransaction(transaction),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<TransactionProvider>();

    if (provider.isLoading) {
      return const Center(child: CircularProgressIndicator());
    }

    final transactions = provider.filteredTransactions;
    final grouped = _groupByDay(transactions);
    final days = grouped.keys.toList()..sort((a, b) => b.compareTo(a));

    final hasActiveFilters =
        provider.categoryFilter != null ||
        provider.dateFilter != DateFilter.all;

    return RefreshIndicator(
      onRefresh: provider.loadTransactions,
      child: CustomScrollView(
        slivers: [
          SliverPadding(
            padding: const EdgeInsets.fromLTRB(20, 12, 20, 8),
            sliver: SliverToBoxAdapter(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  SummaryCard(
                    balance: provider.balance,
                    income: provider.totalIncome,
                    expense: provider.totalExpense,
                  ),
                  const SizedBox(height: 20),
                  Row(
                    children: [
                      Expanded(
                        child: TextField(
                          onChanged: provider.setSearchQuery,
                          decoration: const InputDecoration(
                            hintText: 'Search transactions',
                            prefixIcon: Icon(Icons.search_rounded),
                          ),
                        ),
                      ),
                      const SizedBox(width: 10),
                      Badge(
                        isLabelVisible: hasActiveFilters,
                        smallSize: 8,
                        child: IconButton.filledTonal(
                          onPressed: () => showFilterSheet(context),
                          icon: const Icon(Icons.tune_rounded),
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),
          if (transactions.isEmpty)
            SliverFillRemaining(
              hasScrollBody: false,
              child: EmptyState(
                icon: Icons.receipt_long_rounded,
                title: 'No transactions found',
                message: provider.allTransactions.isEmpty
                    ? 'Tap the + button to add your first transaction.'
                    : 'Try adjusting your search or filters.',
              ),
            )
          else
            SliverPadding(
              padding: const EdgeInsets.fromLTRB(20, 4, 20, 100),
              sliver: SliverList.builder(
                itemCount: days.length,
                itemBuilder: (context, index) {
                  final day = days[index];
                  final items = grouped[day]!;
                  return Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Padding(
                        padding: const EdgeInsets.only(top: 16, bottom: 4),
                        child: Text(
                          formatSectionDate(day),
                          style: Theme.of(context).textTheme.labelLarge
                              ?.copyWith(
                                color: Theme.of(
                                  context,
                                ).colorScheme.onSurface.withValues(alpha: 0.6),
                                fontWeight: FontWeight.w600,
                              ),
                        ),
                      ),
                      ...items.map(
                        (t) => Dismissible(
                          key: ValueKey(t.id),
                          direction: DismissDirection.endToStart,
                          background: Container(
                            alignment: Alignment.centerRight,
                            padding: const EdgeInsets.symmetric(horizontal: 16),
                            decoration: BoxDecoration(
                              color: const Color(0xFFE85757),
                              borderRadius: BorderRadius.circular(16),
                            ),
                            child: const Icon(
                              Icons.delete_rounded,
                              color: Colors.white,
                            ),
                          ),
                          onDismissed: (_) => _confirmDelete(context, t),
                          child: TransactionTile(
                            transaction: t,
                            onTap: () => Navigator.of(context).push(
                              MaterialPageRoute(
                                builder: (_) =>
                                    AddEditTransactionScreen(existing: t),
                              ),
                            ),
                          ),
                        ),
                      ),
                    ],
                  );
                },
              ),
            ),
        ],
      ),
    );
  }
}
