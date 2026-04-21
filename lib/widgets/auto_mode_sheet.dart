import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter/foundation.dart' show kIsWeb;
import '../models/automode_config.dart';
import '../services/automode_service.dart';

class AutoModeSheet extends StatefulWidget {
  final AutoModeConfig initialConfig;

  const AutoModeSheet({super.key, required this.initialConfig});

  @override
  State<AutoModeSheet> createState() => _AutoModeSheetState();
}

class _AutoModeSheetState extends State<AutoModeSheet> {
  late double _maxExtraCost;
  late double _maxDelay;
  late String _priorityTier;
  late bool _isEnabled;

  final AutoModeService _service = AutoModeService();
  bool _isSaving = false;

  @override
  void initState() {
    super.initState();
    _maxExtraCost = widget.initialConfig.maxExtraCost;
    _maxDelay = widget.initialConfig.maxDelay;
    _priorityTier = widget.initialConfig.priorityTier;
    _isEnabled = widget.initialConfig.isEnabled;
  }

  Future<void> _applyChanges() async {
    setState(() => _isSaving = true);
    try {
      final newConfig = AutoModeConfig(
        isEnabled: _isEnabled,
        maxExtraCost: _maxExtraCost,
        maxDelay: _maxDelay,
        priorityTier: _priorityTier,
        updatedAt: DateTime.now(),
      );
      await _service.updateConfig(newConfig);
      if (mounted) {
        Navigator.of(context).pop();
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Auto Mode settings applied'),
            backgroundColor: Color(0xFF2E8B57),
            behavior: SnackBarBehavior.floating,
          ),
        );
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Failed to update Auto Mode settings'),
            backgroundColor: Color(0xFF994444),
            behavior: SnackBarBehavior.floating,
          ),
        );
      }
    } finally {
      if (mounted) {
        setState(() => _isSaving = false);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return DraggableScrollableSheet(
      initialChildSize: 0.85,
      minChildSize: 0.5,
      maxChildSize: 0.95,
      builder: (context, scrollController) {
        return Container(
          decoration: const BoxDecoration(
            color: Color(0xFF161622),
            borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
          ),
          child: Stack(
            children: [
              Column(
                children: [
                  const SizedBox(height: 12),
                  Container(
                    width: 40,
                    height: 4,
                    decoration: BoxDecoration(
                      color: const Color(0xFF3A3A4A),
                      borderRadius: BorderRadius.circular(2),
                    ),
                  ),
                  const SizedBox(height: 16),
                  const Text(
                    'Auto Mode Configuration',
                    style: TextStyle(
                      color: Colors.white,
                      fontSize: 22,
                      fontWeight: FontWeight.bold,
                      letterSpacing: 0.5,
                    ),
                  ),
                  const SizedBox(height: 24),
                  Expanded(
                    child: ListView(
                      controller: scrollController,
                      padding: EdgeInsets.only(
                        left: 24,
                        right: 24,
                        bottom: MediaQuery.of(context).viewInsets.bottom + 100, // space for apply button
                      ),
                      children: [
                        _buildGlobalToggleCard(),
                        const SizedBox(height: 16),
                        _buildSliderCard(
                          title: 'Max Extra Cost',
                          valueLabel: '\$${_maxExtraCost.toInt()}',
                          value: _maxExtraCost,
                          min: 0,
                          max: 2000,
                          divisions: 40,
                          onChanged: (val) => setState(() => _maxExtraCost = val),
                        ),
                        const SizedBox(height: 16),
                        _buildSliderCard(
                          title: 'Max Delay Tolerance',
                          valueLabel: '${_maxDelay.toInt()} hrs',
                          value: _maxDelay,
                          min: 0,
                          max: 48,
                          divisions: 48,
                          onChanged: (val) => setState(() => _maxDelay = val),
                        ),
                        const SizedBox(height: 16),
                        _buildDropdownCard(),
                      ],
                    ),
                  ),
                ],
              ),
              Positioned(
                top: 8,
                right: 8,
                child: IconButton(
                  icon: const Icon(Icons.close, color: Color(0xFF8A8A9E)),
                  tooltip: 'Close',
                  onPressed: () => Navigator.of(context).pop(),
                ),
              ),
              Positioned(
                bottom: MediaQuery.of(context).viewInsets.bottom + 24,
                left: 24,
                right: 24,
                child: SizedBox(

                  height: 56,
                  child: ElevatedButton(
                    onPressed: _isSaving ? null : _applyChanges,
                    style: ElevatedButton.styleFrom(
                      backgroundColor: const Color(0xFF4a8fff),
                      foregroundColor: Colors.white,
                      elevation: 0,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(16),
                      ),
                    ),
                    child: _isSaving
                        ? const SizedBox(
                            width: 24,
                            height: 24,
                            child: CircularProgressIndicator(
                              strokeWidth: 2.5,
                              valueColor: AlwaysStoppedAnimation<Color>(Colors.white),
                            ),
                          )
                        : const Text(
                            'Apply Changes',
                            style: TextStyle(
                              fontSize: 18,
                              fontWeight: FontWeight.bold,
                              letterSpacing: 0.5,
                            ),
                          ),
                  ),
                ),
              ),
            ],
          ),
        );
      },
    );
  }

  Widget _buildGlobalToggleCard() {
    return Card(
      color: const Color(0xFF1E1E2D),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      elevation: 0,
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    'Enable Auto Mode',
                    style: TextStyle(
                      color: Colors.white,
                      fontSize: 16,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    _isEnabled ? 'System will reroute automatically' : 'Auto rerouting is paused',
                    style: TextStyle(
                      color: _isEnabled ? const Color(0xFF4CAF50) : const Color(0xFF8A8A9E),
                      fontSize: 12,
                    ),
                  ),
                ],
              ),
            ),
            Switch(
              value: _isEnabled,
              activeColor: Colors.white,
              activeTrackColor: const Color(0xFF2E8B57),
              inactiveThumbColor: const Color(0xFF808090),
              inactiveTrackColor: const Color(0xFF2A2A35),
              onChanged: (val) {
                if (!kIsWeb) HapticFeedback.mediumImpact();
                setState(() => _isEnabled = val);
              },
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildSliderCard({
    required String title,
    required String valueLabel,
    required double value,
    required double min,
    required double max,
    required int divisions,
    required ValueChanged<double> onChanged,
  }) {
    return Card(
      color: const Color(0xFF1E1E2D),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      elevation: 0,
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  title,
                  style: const TextStyle(color: Color(0xFFE0E0E0), fontSize: 16),
                ),
                Text(
                  valueLabel,
                  style: const TextStyle(
                    color: Color(0xFF4a8fff),
                    fontSize: 16,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 16),
            SliderTheme(
              data: SliderTheme.of(context).copyWith(
                activeTrackColor: const Color(0xFF4a8fff),
                inactiveTrackColor: const Color(0xFF2A2A35),
                thumbColor: Colors.white,
                overlayColor: const Color(0xFF4a8fff).withOpacity(0.2),
                trackHeight: 6.0,
              ),
              child: Slider(
                value: value,
                min: min,
                max: max,
                divisions: divisions,
                onChanged: onChanged,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildDropdownCard() {
    return Card(
      color: const Color(0xFF1E1E2D),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      elevation: 0,
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            const Text(
              'Priority Tier',
              style: TextStyle(color: Color(0xFFE0E0E0), fontSize: 16),
            ),
            const SizedBox(height: 16),
            DropdownButtonFormField<String>(
              value: _priorityTier,
              decoration: InputDecoration(
                filled: true,
                fillColor: const Color(0xFF2A2A35),
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                  borderSide: BorderSide.none,
                ),
                contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
              ),
              dropdownColor: const Color(0xFF2A2A35),
              icon: const Icon(Icons.keyboard_arrow_down, color: Color(0xFF4a8fff)),
              style: const TextStyle(color: Colors.white, fontSize: 16),
              items: const [
                DropdownMenuItem(value: 'Critical Only', child: Text('Critical Only')),
                DropdownMenuItem(value: 'High + Critical', child: Text('High + Critical')),
                DropdownMenuItem(value: 'All', child: Text('All')),
              ],
              onChanged: (val) {
                if (val != null) {
                  setState(() => _priorityTier = val);
                }
              },
            ),
          ],
        ),
      ),
    );
  }
}
