import 'package:flutter/material.dart';
import 'package:shimmer/shimmer.dart';
import '../services/dashboard_service.dart';
import '../models/dashboard_models.dart';
import '../widgets/metric_card.dart';
import '../widgets/impact_bar_chart.dart';
import '../theme/colors.dart';

class ImpactDashboardScreen extends StatefulWidget {
  const ImpactDashboardScreen({super.key});

  @override
  State<ImpactDashboardScreen> createState() => _ImpactDashboardScreenState();
}

class _ImpactDashboardScreenState extends State<ImpactDashboardScreen> {
  final DashboardService _service = DashboardService();

  final List<ShipmentRisk> _mockRisks = const [
    ShipmentRisk(id: 'SHP001', description: 'Port congestion delay risk', riskScore: 92),
    ShipmentRisk(id: 'SHP002', description: 'Weather disruption risk',   riskScore: 88),
    ShipmentRisk(id: 'SHP003', description: 'Supplier delay',            riskScore: 85),
    ShipmentRisk(id: 'SHP004', description: 'Route inefficiency',        riskScore: 76),
    ShipmentRisk(id: 'SHP005', description: 'Customs hold',              riskScore: 68),
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.bgDeep,
      body: CustomScrollView(
        slivers: [
          _buildSliverHeader(),
          SliverPadding(
            padding: const EdgeInsets.fromLTRB(20, 0, 20, 100),
            sliver: SliverList(
              delegate: SliverChildListDelegate([
                const SizedBox(height: 24),
                _buildAiSummaryCard(),
                const SizedBox(height: 28),
                _buildSectionHeader('Key Performance Metrics'),
                const SizedBox(height: 16),
                _buildMetricsGrid(),
                const SizedBox(height: 28),
                _buildSectionHeader('30-Day On-Time Delivery %'),
                const SizedBox(height: 16),
                _buildChartCard(),
                const SizedBox(height: 28),
                _buildSectionHeader('Top Risk Priorities'),
                const SizedBox(height: 16),
                _buildTopRisksList(),
              ]),
            ),
          ),
        ],
      ),
    );
  }

  SliverAppBar _buildSliverHeader() {
    return SliverAppBar(
      expandedHeight: 100,
      floating: false,
      pinned: true,
      backgroundColor: AppColors.bgSurface,
      elevation: 0,
      flexibleSpace: FlexibleSpaceBar(
        titlePadding: const EdgeInsets.fromLTRB(24, 0, 24, 16),
        title: const Text(
          'Impact Dashboard',
          style: TextStyle(
            color: AppColors.textPrimary,
            fontSize: 22,
            fontWeight: FontWeight.bold,
            letterSpacing: -0.3,
          ),
        ),
        background: Container(
          decoration: const BoxDecoration(
            gradient: LinearGradient(
              colors: [AppColors.bgSurface, AppColors.bgDeep],
              begin: Alignment.topCenter,
              end: Alignment.bottomCenter,
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildSectionHeader(String title) {
    return Text(
      title,
      style: const TextStyle(
        color: AppColors.textPrimary,
        fontSize: 18,
        fontWeight: FontWeight.bold,
        letterSpacing: -0.2,
      ),
    );
  }

  Widget _buildAiSummaryCard() {
    return Container(
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: [
            AppColors.primary.withOpacity(0.15),
            AppColors.bgCard,
          ],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(
          color: AppColors.primary.withOpacity(0.3),
          width: 1,
        ),
      ),
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Container(
                  padding: const EdgeInsets.all(8),
                  decoration: BoxDecoration(
                    color: AppColors.primary.withOpacity(0.2),
                    borderRadius: BorderRadius.circular(10),
                  ),
                  child: const Icon(
                    Icons.auto_awesome,
                    color: AppColors.primaryLight,
                    size: 18,
                  ),
                ),
                const SizedBox(width: 10),
                const Text(
                  "Today's AI Summary",
                  style: TextStyle(
                    color: AppColors.textPrimary,
                    fontSize: 16,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 14),
            StreamBuilder<String>(
              stream: _service.getAiSummary(),
              builder: (context, snapshot) {
                if (snapshot.connectionState == ConnectionState.waiting) {
                  return Shimmer.fromColors(
                    baseColor: AppColors.shimmerBase,
                    highlightColor: AppColors.shimmerHighlight,
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: List.generate(3, (i) => Container(
                        margin: const EdgeInsets.only(bottom: 8),
                        height: 14,
                        width: i == 2 ? 180 : double.infinity,
                        decoration: BoxDecoration(
                          color: AppColors.bgCard,
                          borderRadius: BorderRadius.circular(4),
                        ),
                      )),
                    ),
                  );
                }
                final content = (snapshot.data?.isNotEmpty ?? false)
                    ? snapshot.data!
                    : 'NeuralRoute logistics engine is active. Analytics models detect significant improvements in rerouting overhead and delay mitigations across active shipping lanes.';
                return Text(
                  content,
                  style: const TextStyle(
                    color: AppColors.textSecondary,
                    fontSize: 14,
                    height: 1.6,
                  ),
                );
              },
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildMetricsGrid() {
    return LayoutBuilder(
      builder: (context, constraints) {
        const metrics = [
          (title: 'Avg Detection Time', before: '6.2 hrs',  after: '23 min'),
          (title: 'Shipments Delayed',  before: '18%',       after: '4%'),
          (title: 'Rerouting Cost',     before: '\$2,800',   after: '\$410'),
          (title: 'On-Time Delivery',   before: '71%',       after: '94%'),
        ];

        final crossCount = constraints.maxWidth < 700 ? 2 : 4;
        return GridView.count(
          crossAxisCount: crossCount,
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          crossAxisSpacing: 14,
          mainAxisSpacing: 14,
          childAspectRatio: constraints.maxWidth < 700 ? 1.3 : 1.5,
          children: metrics.map((m) => MetricCard(
            title: m.title,
            beforeValue: m.before,
            afterValue: m.after,
          )).toList(),
        );
      },
    );
  }

  Widget _buildChartCard() {
    return Container(
      decoration: BoxDecoration(
        color: AppColors.bgCard,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: AppColors.border),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.2),
            blurRadius: 16,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: const Padding(
        padding: EdgeInsets.all(24),
        child: ImpactBarChart(),
      ),
    );
  }

  Widget _buildTopRisksList() {
    return StreamBuilder<List<ShipmentRisk>>(
      stream: _service.getTopRisks(),
      builder: (context, snapshot) {
        if (snapshot.connectionState == ConnectionState.waiting) {
          return Column(
            children: List.generate(4, (i) => Padding(
              padding: const EdgeInsets.only(bottom: 12),
              child: Shimmer.fromColors(
                baseColor: AppColors.shimmerBase,
                highlightColor: AppColors.shimmerHighlight,
                child: Container(
                  height: 70,
                  decoration: BoxDecoration(
                    color: AppColors.bgCard,
                    borderRadius: BorderRadius.circular(16),
                  ),
                ),
              ),
            )),
          );
        }

        final risks = (snapshot.hasData && snapshot.data!.isNotEmpty)
            ? snapshot.data!
            : _mockRisks;

        return Column(
          children: List.generate(risks.length, (index) {
            final risk = risks[index];
            final scoreColor = AppColors.riskColor(risk.riskScore.toDouble());
            return Container(
              margin: const EdgeInsets.only(bottom: 12),
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: AppColors.bgCard,
                borderRadius: BorderRadius.circular(16),
                border: Border.all(color: AppColors.border),
              ),
              child: Row(
                children: [
                  Container(
                    width: 36,
                    height: 36,
                    decoration: BoxDecoration(
                      color: scoreColor.withOpacity(0.15),
                      borderRadius: BorderRadius.circular(10),
                    ),
                    child: Center(
                      child: Text(
                        '#${index + 1}',
                        style: TextStyle(
                          color: scoreColor,
                          fontWeight: FontWeight.bold,
                          fontSize: 13,
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(width: 14),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          risk.id,
                          style: const TextStyle(
                            color: AppColors.textPrimary,
                            fontWeight: FontWeight.bold,
                            fontSize: 14,
                          ),
                        ),
                        const SizedBox(height: 2),
                        Text(
                          risk.description,
                          style: const TextStyle(
                            color: AppColors.textSecondary,
                            fontSize: 12,
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(width: 12),
                  // Animated risk score badge
                  TweenAnimationBuilder<double>(
                    tween: Tween(begin: 0, end: risk.riskScore.toDouble()),
                    duration: const Duration(milliseconds: 700),
                    curve: Curves.easeOut,
                    builder: (_, val, __) => Container(
                      padding: const EdgeInsets.symmetric(
                          horizontal: 12, vertical: 6),
                      decoration: BoxDecoration(
                        color: scoreColor.withOpacity(0.15),
                        borderRadius: BorderRadius.circular(20),
                      ),
                      child: Text(
                        '${val.toInt()}',
                        style: TextStyle(
                          color: scoreColor,
                          fontWeight: FontWeight.bold,
                          fontSize: 14,
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            );
          }),
        );
      },
    );
  }
}
