import 'package:material_ui/material_ui.dart';

import '../../core/theme/app_theme.dart';
import '../../core/widgets/luxury_widgets.dart';
import '../../data/app_store.dart';
import '../../data/models.dart';
import 'wallet_screen.dart';

/// Filterable full transactions history screen.
class TransactionsScreen extends StatefulWidget {
  const TransactionsScreen({super.key});

  @override
  State<TransactionsScreen> createState() => _TransactionsScreenState();
}

class _TransactionsScreenState extends State<TransactionsScreen> {
  TxnKind? _filter;

  @override
  Widget build(BuildContext context) {
    final store = AppScope.of(context);
    final items = store.transactions
        .where((t) => _filter == null || t.kind == _filter)
        .toList();

    return Scaffold(
      backgroundColor: AppColors.ivory,
      appBar: AppBar(title: Text('Transactions', style: AppText.display(22))),
      body: Column(
        children: [
          SizedBox(
            height: 44,
            child: ListView(
              scrollDirection: Axis.horizontal,
              padding: const EdgeInsets.symmetric(horizontal: 16),
              children: [
                for (final entry in const [
                  (null, 'All'),
                  (TxnKind.digitalGold, 'Digital Gold'),
                  (TxnKind.sip, 'Gold SIP'),
                  (TxnKind.jewellery, 'Jewellery'),
                  (TxnKind.reward, 'Rewards'),
                  (TxnKind.giftCard, 'Gift Cards'),
                ])
                  Padding(
                    padding: const EdgeInsets.only(right: 8),
                    child: PressableScale(
                      onTap: () => setState(() => _filter = entry.$1),
                      child: AnimatedContainer(
                        duration: AppMotion.fast,
                        padding: const EdgeInsets.symmetric(horizontal: 14),
                        alignment: Alignment.center,
                        decoration: BoxDecoration(
                          color: _filter == entry.$1 ? AppColors.obsidian : AppColors.card,
                          borderRadius: BorderRadius.circular(20),
                          border: Border.all(
                            color: _filter == entry.$1 ? AppColors.gold : AppColors.sandBorder,
                          ),
                        ),
                        child: Text(
                          entry.$2,
                          style: AppText.body(
                            12,
                            color: _filter == entry.$1 ? AppColors.goldBright : AppColors.inkMuted,
                            weight: FontWeight.w600,
                          ),
                        ),
                      ),
                    ),
                  ),
              ],
            ),
          ),
          const SizedBox(height: 12),
          Expanded(
            child: items.isEmpty
                ? Center(
                    child: Text(
                      'No transactions in this category yet.',
                      style: AppText.body(13.5, color: AppColors.inkMuted),
                    ),
                  )
                : ListView.builder(
                    padding: const EdgeInsets.fromLTRB(16, 4, 16, 32),
                    itemCount: items.length,
                    itemBuilder: (_, i) => TransactionRowCard(tx: items[i]),
                  ),
          ),
        ],
      ),
    );
  }
}
