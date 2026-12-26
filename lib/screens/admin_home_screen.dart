import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';

import '../providers/auth_provider.dart';
import '../providers/shipments_provider.dart';
import '../widgets/async_list.dart';
import '../widgets/home_layout.dart';
import '../widgets/shipment_tile.dart';
import '../widgets/status_filter.dart';
import '../widgets/sync_notice.dart';

class AdminHomeScreen extends StatefulWidget {
  const AdminHomeScreen({super.key});

  @override
  State<AdminHomeScreen> createState() => _AdminHomeScreenState();
}

class _AdminHomeScreenState extends State<AdminHomeScreen> {
  final _search = TextEditingController();

  @override
  void dispose() {
    _search.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final user = context.watch<AuthProvider>().user;
    if (user == null) return const SizedBox.shrink();
    final shipments = context.watch<ShipmentsProvider>();
    return HomeLayout(
      user: user,
      summaryLabel: 'Нийт ачаа',
      summaryValue: '${shipments.totalCount}',
      children: [
        const StatusFilter(),
        Padding(
          padding: const EdgeInsets.fromLTRB(20, 4, 20, 8),
          child: TextField(
            controller: _search,
            onChanged: shipments.setQuery,
            onTapOutside: (_) => FocusManager.instance.primaryFocus?.unfocus(),
            decoration: InputDecoration(
              hintText: 'Трак код эсвэл утас',
              prefixIcon: const Icon(Icons.search),
              suffixIcon: _search.text.isEmpty
                  ? null
                  : IconButton(
                      tooltip: 'Цэвэрлэх',
                      icon: const Icon(Icons.close),
                      onPressed: () {
                        _search.clear();
                        shipments.setQuery('');
                      },
                    ),
            ),
          ),
        ),
        if (shipments.syncNotice case final notice?) SyncNotice(notice),
        Expanded(
          child: AsyncList(
            items: shipments.items,
            isLoading: shipments.isLoading,
            error: shipments.error,
            emptyMessage: shipments.isSearching ? 'Тохирох ачаа олдсонгүй' : 'Ачаа алга',
            onRefresh: shipments.refresh,
            itemBuilder: (s) => ShipmentTile(
              shipment: s,
              showOwner: true,
              onTap: () => context.go('/admin/shipment/${s.id}'),
            ),
          ),
        ),
      ],
    );
  }
}
