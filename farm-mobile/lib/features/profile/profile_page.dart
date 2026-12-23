import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';

import '../../core/l10n/farm_language.dart';
import '../../core/demo/demo_store.dart';
import '../../shared/widgets/kaksekar_brand.dart';
import 'profile_widgets.dart';

class ProfilePage extends StatelessWidget {
  const ProfilePage({super.key, required this.store, required this.onOrders});
  final DemoStore store;
  final VoidCallback onOrders;
  @override
  Widget build(BuildContext context) => ListView(
    padding: const EdgeInsets.fromLTRB(20, 12, 20, 20),
    children: [
      KaksekarHeading(
        context.tr('My profile'),
        context.tr('DEMO MODE • Sample data'),
      ),
      const SizedBox(height: 12),
      KaksekarProfileCover(
        name: context.tr('Demo account'),
        farmer: store.activeRole == DemoRole.farmer,
        detail: context.tr(
          store.activeRole == DemoRole.farmer ? 'Farmer' : 'Buyer',
        ),
      ),
      const SizedBox(height: 12),
      ListenableBuilder(
        listenable: store,
        builder: (context, _) => ProfileStatistics(
          items: [
            (
              label: context.tr('Total orders'),
              value: store.orders.length,
              onTap: onOrders,
            ),
            (
              label: context.tr('Active orders'),
              value: store.orders
                  .where(
                    (order) =>
                        order.status != DemoOrderStatus.completed &&
                        order.status != DemoOrderStatus.cancelled &&
                        order.status != DemoOrderStatus.declined,
                  )
                  .length,
              onTap: onOrders,
            ),
            (
              label: context.tr('Completed orders'),
              value: store.orders
                  .where((order) => order.status == DemoOrderStatus.completed)
                  .length,
              onTap: onOrders,
            ),
          ],
        ),
      ),
      ProfileSection(
        title: context.tr('Account settings'),
        child: Card(
          child: Column(
            children: [
              const FarmLanguageTile(),
              const Divider(height: 1, indent: 64),
              ProfileActionTile(
                icon: CupertinoIcons.arrow_counterclockwise,
                title: context.tr('Reset DEMO data'),
                onTap: () {
                  store.reset();
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(content: Text(context.tr('Demo data reset'))),
                  );
                },
              ),
            ],
          ),
        ),
      ),
      ProfileSection(
        title: context.tr('Support and information'),
        child: const Card(child: MarketHelpTile()),
      ),
    ],
  );
}
