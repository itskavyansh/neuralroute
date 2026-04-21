import 'package:flutter/material.dart';

/// Central color system for NeuralRoute.
/// All screens must import this — no hardcoded colors allowed.
class AppColors {
  AppColors._();

  // ── Brand ───────────────────────────────────────────────
  static const Color primary    = Color(0xFF1A56DB);
  static const Color primaryLight = Color(0xFF4a8fff);

  // ── Risk ────────────────────────────────────────────────
  static const Color riskHigh   = Color(0xFFEF4444);
  static const Color riskMedium = Color(0xFFF59E0B);
  static const Color riskSafe   = Color(0xFF10B981);

  // ── Backgrounds ─────────────────────────────────────────
  static const Color bgDeep     = Color(0xFF060614);
  static const Color bgSurface  = Color(0xFF161622);
  static const Color bgCard     = Color(0xFF1E1E2D);
  static const Color bgMuted    = Color(0xFF2A2A35);

  // ── Text ────────────────────────────────────────────────
  static const Color textPrimary   = Colors.white;
  static const Color textSecondary = Color(0xFFB0B0C0);
  static const Color textMuted     = Color(0xFF8A8A9E);

  // ── Borders / Dividers ──────────────────────────────────
  static const Color border     = Color(0xFF2A2A35);

  // ── Shimmer ─────────────────────────────────────────────
  static const Color shimmerBase      = Color(0xFF1E1E2D);
  static const Color shimmerHighlight = Color(0xFF2A2A3F);

  // ── Utilities ───────────────────────────────────────────
  static Color riskColor(double score) {
    if (score < 40) return riskSafe;
    if (score <= 70) return riskMedium;
    return riskHigh;
  }

  static String riskLabel(double score) {
    if (score < 40) return 'LOW';
    if (score <= 70) return 'MEDIUM';
    return 'HIGH';
  }
}
