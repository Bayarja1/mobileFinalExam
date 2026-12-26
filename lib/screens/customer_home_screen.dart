import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';

import '../core/format.dart';
import '../providers/auth_provider.dart';
import '../providers/shipments_provider.dart';
import '../widgets/async_list.dart';
import '../widgets/home_layout.dart';
import '../widgets/shipment_tile.dart';
import '../widgets/status_filter.dart';
import '../widgets/sync_notice.dart';

class CustomerHomeScreen extends StatelessWidget {
  const CustomerHomeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final user = context.watch<AuthProvider>().user;
    if (user == null) return const SizedBox.shrink();
    final shipments = context.watch<ShipmentsProvider>();
    return HomeLayout(
      user: user,
      summaryLabel: 'Олгогдоогүй ачааны төлбөр',
      summaryValue: formatPrice(shipments.outstanding),
      children: [
        const StatusFilter(),
        if (shipments.syncNotice case final notice?) SyncNotice(notice),
        Expanded(
          child: AsyncList(
            items: shipments.items,
            isLoading: shipments.isLoading,
            error: shipments.error,
            emptyMessage: shipments.isSearching
                ? 'Энэ төлөвт ачаа алга'
                : 'Бүртгүүлсэн ачаа алга. Доорх + товчоор нэмээрэй.',
            onRefresh: shipments.refresh,
            itemBuilder: (s) =>
                ShipmentTile(shipment: s, onTap: () => context.go('/home/shipment/${s.id}')),
          ),
        ),
      ],
    );
  }
}
