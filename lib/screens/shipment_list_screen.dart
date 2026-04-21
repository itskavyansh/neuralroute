import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter/foundation.dart' show kIsWeb;
import 'package:shimmer/shimmer.dart';
import '../models/shipment_model.dart';
import '../services/firestore_service.dart';
import '../widgets/shipment_card.dart';
import '../theme/colors.dart';

class ShipmentListScreen extends StatefulWidget {
  const ShipmentListScreen({Key? key}) : super(key: key);

  @override
  State<ShipmentListScreen> createState() => _ShipmentListScreenState();
}

class _ShipmentListScreenState extends State<ShipmentListScreen> {
  final FirestoreService _firestoreService = FirestoreService();
  String _filterStatus = 'All';

  final List<String> _filterOptions = ['All', 'HIGH', 'MEDIUM', 'LOW'];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.bgDeep,
      body: SafeArea(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _buildHeader(),
            _buildFilterRow(),
            Expanded(child: _buildShipmentList()),
          ],
        ),
      ),
    );
  }

  Widget _buildHeader() {
    return Padding(
      padding: const EdgeInsets.fromLTRB(24, 24, 24, 8),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'Live Shipments',
            style: TextStyle(
              color: AppColors.textPrimary,
              fontSize: 28,
              fontWeight: FontWeight.bold,
              letterSpacing: -0.5,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            'Real-time risk monitoring',
            style: TextStyle(
              color: AppColors.textMuted,
              fontSize: 14,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildFilterRow() {
    return SizedBox(
      height: 44,
      child: ListView.separated(
        scrollDirection: Axis.horizontal,
        padding: const EdgeInsets.symmetric(horizontal: 24),
        itemCount: _filterOptions.length,
        separatorBuilder: (_, __) => const SizedBox(width: 8),
        itemBuilder: (context, i) {
          final opt = _filterOptions[i];
          final selected = _filterStatus == opt;
          Color chipColor = AppColors.primaryLight;
          if (opt == 'HIGH') chipColor = AppColors.riskHigh;
          if (opt == 'MEDIUM') chipColor = AppColors.riskMedium;
          if (opt == 'LOW') chipColor = AppColors.riskSafe;

          return GestureDetector(
            onTap: () {
              if (!kIsWeb) HapticFeedback.selectionClick();
              setState(() => _filterStatus = opt);
            },
            child: AnimatedContainer(
              duration: const Duration(milliseconds: 200),
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
              decoration: BoxDecoration(
                color: selected
                    ? chipColor.withOpacity(0.2)
                    : AppColors.bgCard,
                borderRadius: BorderRadius.circular(20),
                border: Border.all(
                  color: selected ? chipColor : AppColors.border,
                  width: 1,
                ),
              ),
              child: Text(
                opt,
                style: TextStyle(
                  color: selected ? chipColor : AppColors.textMuted,
                  fontWeight:
                      selected ? FontWeight.bold : FontWeight.normal,
                  fontSize: 13,
                ),
              ),
            ),
          );
        },
      ),
    );
  }

  Widget _buildShipmentList() {
    return StreamBuilder<List<ShipmentModel>>(
      stream: _firestoreService.getShipmentsStream(),
      builder: (context, snapshot) {
        if (snapshot.connectionState == ConnectionState.waiting) {
          return _buildShimmerList();
        }

        if (snapshot.hasError) {
          return _buildError(snapshot.error.toString());
        }

        final all = snapshot.data ?? [];
        final shipments = _filterStatus == 'All'
            ? all
            : all.where((s) {
                return AppColors.riskLabel(s.riskScore) == _filterStatus;
              }).toList();

        if (shipments.isEmpty) {
          return _buildEmpty();
        }

        return ListView.builder(
          padding: const EdgeInsets.only(top: 16, bottom: 100),
          itemCount: shipments.length,
          itemBuilder: (context, index) {
            return AnimatedOpacity(
              opacity: 1,
              duration: Duration(milliseconds: 200 + index * 40),
              child: ShipmentCard(shipment: shipments[index]),
            );
          },
        );
      },
    );
  }

  Widget _buildShimmerList() {
    return ListView.builder(
      padding: const EdgeInsets.only(top: 16),
      itemCount: 6,
      itemBuilder: (_, __) => Padding(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
        child: Shimmer.fromColors(
          baseColor: AppColors.shimmerBase,
          highlightColor: AppColors.shimmerHighlight,
          child: Container(
            height: 78,
            decoration: BoxDecoration(
              color: AppColors.bgCard,
              borderRadius: BorderRadius.circular(16),
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildEmpty() {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(Icons.inventory_2_outlined,
              color: AppColors.textMuted.withOpacity(0.4), size: 72),
          const SizedBox(height: 16),
          Text(
            _filterStatus == 'All'
                ? 'No active shipments'
                : 'No $_filterStatus risk shipments',
            style: const TextStyle(
              fontSize: 16,
              color: AppColors.textMuted,
              fontWeight: FontWeight.w500,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildError(String error) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const Icon(Icons.error_outline,
                color: AppColors.riskHigh, size: 52),
            const SizedBox(height: 16),
            const Text(
              'Unable to load shipments',
              style: TextStyle(
                  color: AppColors.textPrimary,
                  fontSize: 18,
                  fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 8),
            Text(
              error,
              textAlign: TextAlign.center,
              style: const TextStyle(color: AppColors.textMuted, fontSize: 13),
            ),
          ],
        ),
      ),
    );
  }
}
