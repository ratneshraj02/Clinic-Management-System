// Shared UI widgets for a clean, consistent clinic interface.
import 'package:clinic_app/core/constants/app_color.dart';
import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

import '../../../core/constants/theme.dart';

// ============================================================================
// STAT CARD
// ============================================================================
class StatCard extends StatelessWidget {
  final String title;
  final String value;
  final IconData icon;
  final Color color;
  final String? subtitle;

  const StatCard({
    super.key,
    required this.title,
    required this.value,
    required this.icon,
    required this.color,
    this.subtitle,
  });

  @override
  Widget build(BuildContext context) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Container(
                  padding: const EdgeInsets.all(10),
                  decoration: BoxDecoration(
                    color: color.withValues(alpha: 0.32),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Icon(icon, color: color, size: 25),
                ),
                const Spacer(),
                if (subtitle != null)
                  Text(
                    subtitle!,
                    style: context.textTheme.bodyMedium!.copyWith(
                      color: const Color(0xFF9FB0C0),
                      fontSize: 12,
                    ),
                  ),
              ],
            ),
            const SizedBox(height: 16),
            Text(
              value,
              style: context.textTheme.titleLarge!.copyWith(
                fontWeight: FontWeight.w700,
                color: const Color(0xFF1B2733),
              ),
            ),
            const SizedBox(height: 4),
            Text(
              title,
              style: context.textTheme.bodyMedium!.copyWith(
                color: const Color(0xFF6B7A8D),
                fontWeight: FontWeight.w500,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

// ============================================================================
// ROLE BADGE
// ============================================================================
class RoleBadge extends StatelessWidget {
  final String role;
  const RoleBadge({super.key, required this.role});

  Color _color(String r) {
    switch (r) {
      case 'Admin':
        return const Color(0xFF6D28D9); // purple
      case 'Doctor':
        return const Color(0xFF0F7C7B); // teal
      case 'Reception':
        return const Color(0xFFF59E0B); // amber
      default:
        return const Color(0xFF6B7A8D);
    }
  }

  @override
  Widget build(BuildContext context) {
    final c = _color(role);
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
      decoration: BoxDecoration(
        color: c.withValues(alpha: 0.12),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: c.withValues(alpha: 0.4), width: 1),
      ),
      child: Text(
        role.toUpperCase(),
        style: TextStyle(
          color: c,
          fontSize: 11,
          fontWeight: FontWeight.w700,
          letterSpacing: 0.6,
        ),
      ),
    );
  }
}

// ============================================================================
// STATUS PILL
// ============================================================================
class StatusPill extends StatelessWidget {
  final String status;
  const StatusPill({super.key, required this.status});

  @override
  Widget build(BuildContext context) {
    Color c;
    switch (status) {
      case 'Waiting':
        c = const Color(0xFFF59E0B);
        break;
      case 'In Consultation':
        c = const Color(0xFF0F7C7B);
        break;
      case 'Completed':
        c = const Color(0xFF2E7D32);
        break;
      case 'Cancelled':
        c = const Color(0xFFB3261E);
        break;
      default:
        c = const Color(0xFF6B7A8D);
    }
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
      decoration: BoxDecoration(
        color: c.withValues(alpha: 0.12),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: c.withValues(alpha: 0.4), width: 1),
      ),
      child: Text(
        status,
        style: TextStyle(color: c, fontSize: 11.5, fontWeight: FontWeight.w700),
      ),
    );
  }
}

// ============================================================================
// PRIMARY / OUTLINE BUTTONS
// ============================================================================
class ClinicButton extends StatelessWidget {
  final String text;
  final VoidCallback? onPressed;
  final IconData? icon;
  final bool fullWidth;
  final bool loading;

  const ClinicButton({
    super.key,
    required this.text,
    this.onPressed,
    this.icon,
    this.fullWidth = true,
    this.loading = false,
  });

  @override
  Widget build(BuildContext context) {
    final button = ElevatedButton.icon(
      style: ElevatedButton.styleFrom(
        padding: EdgeInsets.all(21)
      ),
      onPressed: loading ? null : onPressed,
      label: loading
          ? const SizedBox(
              height: 20,
              width: 20,
              child: CircularProgressIndicator(strokeWidth: 3),
            )
          : Text(text),
    );
    if (fullWidth) {
      return SizedBox(width: double.infinity, child: button);
    }
    return button;
  }
}

class ClinicOutlineButton extends StatelessWidget {
  final String text;
  final VoidCallback? onPressed;

  const ClinicOutlineButton({
    super.key,
    required this.text,
    this.onPressed,
  });

  @override
  Widget build(BuildContext context) {
    return OutlinedButton(
      onPressed: onPressed,
      child: Text(text),
    );
  }
}

// ============================================================================
// LOADING / ERROR / EMPTY
// ============================================================================
class ClinicLoading extends StatelessWidget {
  const ClinicLoading({super.key});

  @override
  Widget build(BuildContext context) {
    return const Center(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          CircularProgressIndicator(),
          SizedBox(height: 12),
          Text('Loading...', style: TextStyle(color: Color(0xFF6B7A8D))),
        ],
      ),
    );
  }
}

class ClinicError extends StatelessWidget {
  final String message;
  final VoidCallback onRetry;
  const ClinicError({super.key, required this.message, required this.onRetry});

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          const Icon(Icons.error_outline, size: 64, color: Color(0xFFB3261E)),
          const SizedBox(height: 16),
          Text(
            'Something went wrong',
            style: context.textTheme.titleLarge!.copyWith(
              fontWeight: FontWeight.w700,
              color: const Color(0xFF1B2733),
            ),
          ),
          const SizedBox(height: 8),
          Text(
            message,
            textAlign: TextAlign.center,
            style: context.textTheme.bodyMedium!.copyWith(
              color: const Color(0xFF6B7A8D),
            ),
          ),
          const SizedBox(height: 20),
          ClinicButton(text: 'Try Again', onPressed: onRetry, fullWidth: false),
        ],
      ),
    );
  }
}

class ClinicEmpty extends StatelessWidget {
  final IconData icon;
  final String title;
  final String subtitle;
  const ClinicEmpty({
    super.key,
    required this.icon,
    required this.title,
    required this.subtitle,
  });

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 72, color: const Color(0xFFB9C4CE)),
          const SizedBox(height: 16),
          Text(
            title,
            style: context.textTheme.titleLarge!.copyWith(
              fontWeight: FontWeight.w700,
              color: const Color(0xFF1B2733),
            ),
          ),
          const SizedBox(height: 8),
          Text(
            subtitle,
            textAlign: TextAlign.center,
            style: context.textTheme.bodyMedium!.copyWith(
              color: const Color(0xFF6B7A8D),
            ),
          ),
        ],
      ),
    );
  }
}

// ============================================================================
// SEARCH FIELD
// ============================================================================
class ClinicSearchField extends StatelessWidget {
  final TextEditingController controller;
  final ValueChanged<String> onChanged;
  final String hint;
  const ClinicSearchField({
    super.key,
    required this.controller,
    required this.onChanged,
    this.hint = 'Search...',
  });

  @override
  Widget build(BuildContext context) {
    return TextField(
      controller: controller,
      onChanged: onChanged,
      decoration: InputDecoration(
        hintText: hint,
        hintStyle: const TextStyle(color: Color(0xFF9FB0C0)),
        prefixIcon: const Icon(Icons.search, color: Color(0xFF9FB0C0)),
        filled: true,
        fillColor: Colors.white,
        contentPadding: const EdgeInsets.symmetric(vertical: 14),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: const BorderSide(color: Color(0xFFE3E8ED)),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: const BorderSide(color: Color(0xFFE3E8ED)),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: const BorderSide(color: Color(0xFF0F7C7B), width: 1.5),
        ),
      ),
      style: TextStyle(color: AppColor.inkBlack),
    );
  }
}

// ============================================================================
// SECTION HEADER
// ============================================================================
class SectionHeader extends StatelessWidget {
  final String title;
  final String? subtitle;
  final Widget? action;
  const SectionHeader({super.key, required this.title, this.subtitle, this.action});

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                title,
                style: context.textTheme.titleLarge!.copyWith(
                  fontWeight: FontWeight.w700,
                  color: const Color(0xFF1B2733),
                ),
              ),
              if (subtitle != null) ...[
                const SizedBox(height: 4),
                Text(
                  subtitle!,
                  style: context.textTheme.bodyMedium!.copyWith(
                    color: const Color(0xFF6B7A8D),
                  ),
                ),
              ],
            ],
          ),
        ),
        ?action,
      ],
    );
  }
}

// ============================================================================
// LIST TILE (card-style row)
// ============================================================================
class ClinicListCard extends StatelessWidget {
  final Widget leading;
  final Widget title;
  final Widget? subtitle;
  final Widget? trailing;
  final VoidCallback? onTap;
  final bool dense;

  const ClinicListCard({
    super.key,
    required this.leading,
    required this.title,
    this.subtitle,
    this.trailing,
    this.onTap,
    this.dense = false,
  });

  @override
  Widget build(BuildContext context) {
    return Card(
      margin: const EdgeInsets.symmetric(horizontal: 0, vertical: 6),
      child: Column(
        children: [
          
        ],
      ),
    );
  }
}


/*
child: Column(
        children: [],
        contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
        leading: leading,
        title: title,
        subtitle: subtitle,
        trailing: trailing,
        onTap: onTap,
        dense: dense,
        shape: const RoundedRectangleBorder(
          borderRadius: BorderRadius.all(Radius.circular(14)),
        ),
      ),
*/


// ============================================================================
// MONEY HELPER DISPLAY
// ============================================================================
String moneyDisplay(num? amount) {
  return '₹${(amount ?? 0).toStringAsFixed(2)}';
}

String dateDisplay(String? iso) {
  if (iso == null || iso.isEmpty) return '-';
  try {
    return DateFormat('d MMM yyyy').format(DateTime.parse(iso));
  } catch (_) {
    return iso;
  }
}

String dateTimeDisplay(String? iso) {
  if (iso == null || iso.isEmpty) return '-';
  try {
    return DateFormat('EEE, d MMM yyyy • hh:mm a').format(DateTime.parse(iso));
  } catch (_) {
    return iso;
  }
}
