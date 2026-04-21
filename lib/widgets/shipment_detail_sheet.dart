import 'package:flutter/material.dart';
import '../models/shipment_model.dart';
import '../services/shipment_service.dart';
import '../theme/colors.dart';

class ShipmentDetailSheet extends StatefulWidget {
  final ShipmentModel shipment;

  const ShipmentDetailSheet({Key? key, required this.shipment})
      : super(key: key);

  @override
  State<ShipmentDetailSheet> createState() => _ShipmentDetailSheetState();
}

class _ShipmentDetailSheetState extends State<ShipmentDetailSheet> {
  final ShipmentService _service = ShipmentService();
  late String _currentStatus;

  @override
  void initState() {
    super.initState();
    _currentStatus = widget.shipment.status;
  }

  // ── AI insight ─────────────────────────────────────────────────────────────
  String _buildAiInsight() {
    final explanation = widget.shipment.geminiExplanation.trim();
    if (explanation.isNotEmpty) return explanation;

    final score = widget.shipment.riskScore;
    final weather = widget.shipment.weatherRisk;
    final port = widget.shipment.portCongestion;

    if (score > 70) {
      final dominant = weather > port ? 'weather disruption' : 'port congestion';
      return 'High risk detected on route ${widget.shipment.origin} → '
          '${widget.shipment.destination}. Primary driver: $dominant '
          '(score ${score.toInt()}). Immediate rerouting evaluation recommended '
          'to prevent delivery delay exceeding 12 hours.';
    } else if (score >= 40) {
      return 'Moderate risk observed for shipment ${widget.shipment.id}. '
          'Current conditions show manageable disruption levels. '
          'NeuralRoute is actively monitoring routing options and will '
          'trigger rerouting if risk escalates beyond threshold.';
    } else {
      return 'Shipment ${widget.shipment.id} is operating under stable '
          'conditions with a low risk score of ${score.toInt()}. No '
          'intervention required. Delivery to ${widget.shipment.destination} '
          'is on schedule.';
    }
  }

  // ── Reroute ────────────────────────────────────────────────────────────────
  Future<void> _rerouteShipment() async {
    // Show loading dialog
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (_) => const _RerouteLoadingDialog(),
    );

    try {
      final result =
          await _service.rerouteShipment(widget.shipment.id);

      if (!mounted) return;
      Navigator.of(context).pop(); // close loading

      if (result.success) {
        setState(() => _currentStatus = 'REROUTED');
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(
              '✅ Shipment rerouted — ${result.newRoute}. '
              '~${result.estimatedDelaySaved}h delay saved.',
            ),
            backgroundColor: AppColors.riskSafe,
            behavior: SnackBarBehavior.floating,
            duration: const Duration(seconds: 4),
          ),
        );
      }
    } catch (e) {
      if (!mounted) return;
      Navigator.of(context).pop(); // close loading
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('❌ Failed to reroute shipment: $e'),
          backgroundColor: AppColors.riskHigh,
          behavior: SnackBarBehavior.floating,
          duration: const Duration(seconds: 4),
        ),
      );
    }
  }

  // ── Build ──────────────────────────────────────────────────────────────────
  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: const BoxDecoration(
        color: AppColors.bgSurface,
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      constraints: BoxConstraints(
        maxHeight: MediaQuery.of(context).size.height * 0.88,
      ),
      child: Column(
        children: [
          Container(
            margin: const EdgeInsets.symmetric(vertical: 12),
            width: 40,
            height: 4,
            decoration: BoxDecoration(
              color: AppColors.border,
              borderRadius: BorderRadius.circular(2),
            ),
          ),
          Expanded(
            child: SingleChildScrollView(
              padding: EdgeInsets.only(
                left: 24,
                right: 24,
                bottom: MediaQuery.of(context).padding.bottom + 24,
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  _buildHeader(),
                  const SizedBox(height: 20),
                  Divider(color: AppColors.border),
                  const SizedBox(height: 20),
                  _buildRiskBreakdown(),
                  const SizedBox(height: 24),
                  _buildAiAnalysisCard(),
                  const SizedBox(height: 24),
                  _buildStatusRow(),
                  const SizedBox(height: 28),
                  _buildRerouteButton(),
                  const SizedBox(height: 8),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildHeader() {
    final riskColor = AppColors.riskColor(widget.shipment.riskScore);
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                widget.shipment.id,
                style: const TextStyle(
                  color: AppColors.textPrimary,
                  fontSize: 24,
                  fontWeight: FontWeight.bold,
                  letterSpacing: -0.5,
                ),
              ),
              const SizedBox(height: 8),
              Row(children: [
                const Icon(Icons.flight_takeoff_rounded,
                    color: AppColors.primaryLight, size: 16),
                const SizedBox(width: 6),
                Flexible(
                  child: Text(
                    widget.shipment.origin,
                    style: const TextStyle(
                        color: AppColors.textSecondary,
                        fontSize: 14,
                        fontWeight: FontWeight.w500),
                  ),
                ),
                const Padding(
                  padding: EdgeInsets.symmetric(horizontal: 6),
                  child: Icon(Icons.arrow_forward_rounded,
                      color: AppColors.textMuted, size: 14),
                ),
                const Icon(Icons.flight_land_rounded,
                    color: AppColors.riskSafe, size: 16),
                const SizedBox(width: 6),
                Flexible(
                  child: Text(
                    widget.shipment.destination,
                    style: const TextStyle(
                        color: AppColors.textSecondary,
                        fontSize: 14,
                        fontWeight: FontWeight.w500),
                  ),
                ),
              ]),
            ],
          ),
        ),
        const SizedBox(width: 12),
        Column(
          crossAxisAlignment: CrossAxisAlignment.end,
          children: [
            TweenAnimationBuilder<double>(
              tween: Tween(begin: 0, end: widget.shipment.riskScore),
              duration: const Duration(milliseconds: 800),
              curve: Curves.easeOut,
              builder: (_, val, __) => Text(
                val.toInt().toString(),
                style: TextStyle(
                    color: riskColor,
                    fontSize: 36,
                    fontWeight: FontWeight.bold),
              ),
            ),
            Container(
              padding:
                  const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
              decoration: BoxDecoration(
                color: riskColor.withOpacity(0.15),
                borderRadius: BorderRadius.circular(12),
              ),
              child: Text(
                AppColors.riskLabel(widget.shipment.riskScore),
                style: TextStyle(
                    color: riskColor,
                    fontWeight: FontWeight.bold,
                    fontSize: 12,
                    letterSpacing: 0.5),
              ),
            ),
          ],
        ),
      ],
    );
  }

  Widget _buildRiskBreakdown() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text(
          'Risk Breakdown',
          style: TextStyle(
              color: AppColors.textPrimary,
              fontSize: 17,
              fontWeight: FontWeight.bold),
        ),
        const SizedBox(height: 16),
        _buildRiskBar('Weather Risk', widget.shipment.weatherRisk),
        const SizedBox(height: 12),
        _buildRiskBar('Port Congestion', widget.shipment.portCongestion),
        const SizedBox(height: 12),
        _buildRiskBar('Supplier Rating', widget.shipment.supplierRating),
      ],
    );
  }

  Widget _buildRiskBar(String label, double score) {
    final clamped = score.clamp(0.0, 100.0);
    final color = AppColors.riskColor(clamped);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(label,
                style: const TextStyle(
                    color: AppColors.textSecondary,
                    fontSize: 13,
                    fontWeight: FontWeight.w500)),
            Text('${clamped.toInt()}%',
                style: TextStyle(
                    color: color,
                    fontWeight: FontWeight.bold,
                    fontSize: 13)),
          ],
        ),
        const SizedBox(height: 6),
        TweenAnimationBuilder<double>(
          tween: Tween(begin: 0, end: clamped / 100),
          duration: const Duration(milliseconds: 700),
          curve: Curves.easeOut,
          builder: (_, val, __) => ClipRRect(
            borderRadius: BorderRadius.circular(6),
            child: LinearProgressIndicator(
              value: val,
              minHeight: 8,
              backgroundColor: AppColors.bgMuted,
              valueColor: AlwaysStoppedAnimation<Color>(color),
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildAiAnalysisCard() {
    return Container(
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: [
            const Color(0xFF7C3AED).withOpacity(0.12),
            AppColors.bgCard,
          ],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(16),
        border:
            Border.all(color: const Color(0xFF7C3AED).withOpacity(0.3)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(children: [
            Container(
              padding: const EdgeInsets.all(7),
              decoration: BoxDecoration(
                color: const Color(0xFF7C3AED).withOpacity(0.2),
                borderRadius: BorderRadius.circular(8),
              ),
              child: const Icon(Icons.auto_awesome,
                  color: Color(0xFFA78BFA), size: 16),
            ),
            const SizedBox(width: 10),
            const Text(
              'AI Analysis',
              style: TextStyle(
                  color: Color(0xFFA78BFA),
                  fontWeight: FontWeight.bold,
                  fontSize: 15),
            ),
          ]),
          const SizedBox(height: 12),
          // Always shows meaningful text — never empty.
          Text(
            _buildAiInsight(),
            style: const TextStyle(
              color: AppColors.textSecondary,
              fontSize: 14,
              height: 1.6,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildStatusRow() {
    final isRerouted = _currentStatus == 'REROUTED';
    final statusColor = isRerouted ? AppColors.primaryLight : AppColors.riskSafe;
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppColors.bgCard,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: AppColors.border),
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          const Text('Status',
              style: TextStyle(
                  color: AppColors.textMuted,
                  fontSize: 13,
                  fontWeight: FontWeight.w500)),
          AnimatedContainer(
            duration: const Duration(milliseconds: 300),
            padding:
                const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
            decoration: BoxDecoration(
              color: statusColor.withOpacity(0.12),
              borderRadius: BorderRadius.circular(12),
            ),
            child: Text(
              _currentStatus,
              style: TextStyle(
                  color: statusColor,
                  fontWeight: FontWeight.bold,
                  fontSize: 13),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildRerouteButton() {
    final alreadyDone = _currentStatus == 'REROUTED' ||
        _currentStatus == 'DELIVERED';

    if (alreadyDone) {
      return SizedBox(
        width: double.infinity,
        height: 54,
        child: OutlinedButton.icon(
          onPressed: null,
          icon: Icon(
            _currentStatus == 'DELIVERED'
                ? Icons.check_circle_rounded
                : Icons.route_rounded,
            size: 18,
          ),
          label: Text(
            _currentStatus == 'REROUTED'
                ? 'Already Rerouted'
                : 'Delivered — No Action Needed',
            style: const TextStyle(fontSize: 15, fontWeight: FontWeight.bold),
          ),
          style: OutlinedButton.styleFrom(
            foregroundColor: AppColors.textMuted,
            side: const BorderSide(color: AppColors.border),
            shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(14)),
          ),
        ),
      );
    }

    return SizedBox(
      width: double.infinity,
      height: 54,
      child: ElevatedButton.icon(
        onPressed: _rerouteShipment,
        icon: const Icon(Icons.route_rounded, size: 18),
        label: const Text(
          'Reroute This Shipment',
          style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
        ),
        style: ElevatedButton.styleFrom(
          backgroundColor: AppColors.primary,
          foregroundColor: Colors.white,
          elevation: 0,
          shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(14)),
          shadowColor: AppColors.primary.withOpacity(0.4),
        ),
      ),
    );
  }
}

// ── Loading dialog ─────────────────────────────────────────────────────────────
class _RerouteLoadingDialog extends StatelessWidget {
  const _RerouteLoadingDialog();

  @override
  Widget build(BuildContext context) {
    return Dialog(
      backgroundColor: Colors.transparent,
      elevation: 0,
      child: Container(
        padding: const EdgeInsets.all(28),
        decoration: BoxDecoration(
          color: AppColors.bgCard,
          borderRadius: BorderRadius.circular(20),
          border: Border.all(color: AppColors.border),
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const SizedBox(
              width: 48,
              height: 48,
              child: CircularProgressIndicator(
                strokeWidth: 3,
                valueColor: AlwaysStoppedAnimation<Color>(AppColors.primaryLight),
              ),
            ),
            const SizedBox(height: 20),
            const Text(
              'Rerouting Shipment…',
              style: TextStyle(
                  color: AppColors.textPrimary,
                  fontSize: 16,
                  fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 6),
            const Text(
              'Finding optimal alternate route',
              style: TextStyle(
                  color: AppColors.textMuted, fontSize: 13),
            ),
          ],
        ),
      ),
    );
  }
}
