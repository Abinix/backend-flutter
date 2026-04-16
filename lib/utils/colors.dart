import 'package:flutter/material.dart';

const kPrimary   = Color(0xFF4F46E5);
const kSecondary = Color(0xFF7C3AED);
const kSuccess   = Color(0xFF10B981);
const kWarning   = Color(0xFFF59E0B);
const kDanger    = Color(0xFFEF4444);
const kBg        = Color(0xFFF5F3FF);
const kMuted     = Color(0xFF6B7280);
const kDark      = Color(0xFF111827);

Color priorityColor(String p) =>
    p == 'high' ? kDanger : p == 'medium' ? kWarning : kSuccess;

Color statusColor(String s) =>
    s == 'done' ? kSuccess : s == 'in-progress' ? kPrimary : kMuted;

String priorityLabel(String p) =>
    p == 'high' ? 'Tinggi' : p == 'medium' ? 'Sedang' : 'Rendah';

String statusLabel(String s) =>
    s == 'done' ? 'Selesai' : s == 'in-progress' ? 'Dikerjakan' : 'Belum Mulai';

ThemeData appTheme() => ThemeData(
  useMaterial3: true,
  colorScheme: ColorScheme.fromSeed(seedColor: kPrimary),
  scaffoldBackgroundColor: kBg,
  appBarTheme: const AppBarTheme(
    backgroundColor: kPrimary,
    foregroundColor: Colors.white,
    elevation: 0,
    centerTitle: true,
  ),
  elevatedButtonTheme: ElevatedButtonThemeData(
    style: ElevatedButton.styleFrom(
      backgroundColor: kPrimary,
      foregroundColor: Colors.white,
      minimumSize: const Size(double.infinity, 50),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
    ),
  ),
  inputDecorationTheme: InputDecorationTheme(
    filled: true,
    fillColor: Colors.white,
    border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
        borderSide: const BorderSide(color: Color(0xFFE5E7EB))),
    enabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
        borderSide: const BorderSide(color: Color(0xFFE5E7EB))),
    focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
        borderSide: const BorderSide(color: kPrimary, width: 2)),
    contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
  ),
);
