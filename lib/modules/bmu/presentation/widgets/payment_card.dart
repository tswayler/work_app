import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:intl/intl.dart';
import 'package:lucide_icons/lucide_icons.dart';
import 'package:diagonal_decoration/diagonal_decoration.dart';

class PaymentCard extends StatelessWidget {
  final DateTime date;
  final String title;
  final String amount; // keep as String for compatibility
  final List<String> details;
  final VoidCallback? onTap;

  /// Default to Ghanaian Cedi
  final String currencySymbol;

  const PaymentCard({
    super.key,
    required this.date,
    required this.title,
    required this.amount,
    required this.details,
    this.onTap,
    this.currencySymbol = 'GH₵', // 👈 default changed to cedis
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final cs = theme.colorScheme;
    final isDark = theme.brightness == Brightness.dark;
    final dateFormatter = DateFormat('MMM dd, yyyy');

    final cardRadius = 18.0;
    final mutedIcon = cs.onSurface.withOpacity(0.65);

    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(cardRadius),
        child: Container(
          margin: const EdgeInsets.symmetric(vertical: 10),
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            gradient: LinearGradient(
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
              colors: [
                cs.surfaceContainerHighest.withOpacity(isDark ? 0.18 : 0.40),
                cs.surface,
              ],
            ),
            borderRadius: BorderRadius.circular(cardRadius),
            border: Border.all(color: cs.outlineVariant.withOpacity(0.5), width: 1),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withOpacity(isDark ? 0.15 : 0.06),
                blurRadius: 14,
                offset: const Offset(0, 8),
              ),
            ],
          ),
          foregroundDecoration: MatrixDecoration(
            lineColor: cs.surfaceContainerHighest.withOpacity(0.35),
            backgroundColor: Colors.transparent,
            radius: Radius.circular(cardRadius),
            lineWidth: 0.7,
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Header Row
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Icon tile
                  Container(
                    height: 44,
                    width: 44,
                    decoration: BoxDecoration(
                      borderRadius: BorderRadius.circular(12),
                      border: Border.all(color: Colors.red, width: 1.3),
                      color: cs.primaryContainer.withOpacity(isDark ? 0.18 : 0.28),
                    ),
                    alignment: Alignment.center,
                    child: Icon(LucideIcons.creditCard, color: mutedIcon, size: 22),
                  ),
                  const SizedBox(width: 12),

                  // Title + Date pill
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          title,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: GoogleFonts.inter(
                            fontSize: 18,
                            fontWeight: FontWeight.w700,
                            color: cs.onSurface,
                            letterSpacing: 0.2,
                          ),
                        ),
                        const SizedBox(height: 6),
                        Container(
                          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
                          decoration: ShapeDecoration(
                            color: cs.surfaceContainerHighest.withOpacity(isDark ? 0.30 : 0.55),
                            shape: StadiumBorder(
                              side: BorderSide(color: cs.outlineVariant.withOpacity(0.5)),
                            ),
                          ),
                          child: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Icon(LucideIcons.calendar, size: 14, color: cs.onSurface.withOpacity(0.7)),
                              const SizedBox(width: 6),
                              Text(
                                dateFormatter.format(date),
                                style: GoogleFonts.inter(
                                  fontSize: 12.5,
                                  color: cs.onSurface.withOpacity(0.78),
                                  fontWeight: FontWeight.w600,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),

                  const SizedBox(width: 10),

                  // Amount (cedis)
                  Text(
                    _formatAmount(amount, currencySymbol),
                    textAlign: TextAlign.right,
                    style: GoogleFonts.inter(
                      fontSize: 22,
                      fontWeight: FontWeight.w800,
                      color: cs.primary,
                      letterSpacing: 0.2,
                      height: 1.1,
                    ),
                  ),
                ],
              ),

              const SizedBox(height: 14),

              Divider(color: cs.outlineVariant.withOpacity(0.7), thickness: 0.8, height: 20),

              const SizedBox(height: 6),

              // Details chips
              Wrap(
                spacing: 8,
                runSpacing: 8,
                children: details.map((detail) {
                  return Container(
                    padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                    decoration: ShapeDecoration(
                      color: cs.secondaryContainer.withOpacity(isDark ? 0.22 : 0.58),
                      shape: StadiumBorder(
                        side: BorderSide(color: cs.outline.withOpacity(0.35)),
                      ),
                    ),
                    child: Text(
                      detail,
                      style: GoogleFonts.inter(
                        fontSize: 12.5,
                        fontWeight: FontWeight.w700,
                        color: cs.onSecondaryContainer.withOpacity(0.95),
                        letterSpacing: 0.2,
                      ),
                    ),
                  );
                }).toList(),
              ),

              if (onTap != null) ...[
                const SizedBox(height: 10),
                Row(
                  mainAxisAlignment: MainAxisAlignment.end,
                  children: [
                    Text(
                      'View details',
                      style: GoogleFonts.inter(
                        fontSize: 12.5,
                        fontWeight: FontWeight.w700,
                        color: cs.primary,
                      ),
                    ),
                    const SizedBox(width: 4),
                    Icon(Icons.chevron_right, size: 18, color: cs.primary),
                  ],
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }

  /// Try to format nicely as Ghanaian cedis. If `amount` isn't numeric,
  /// just prefix the raw string with the currency symbol.
  String _formatAmount(String raw, String symbol) {
    final cleaned = raw.replaceAll(',', '').trim();
    final value = double.tryParse(cleaned);
    if (value == null) return '$symbol$raw';

    final nf = NumberFormat.currency(
      locale: 'en_GH',
      symbol: symbol, // 'GH₵'
      decimalDigits: 2,
    );
    return nf.format(value);
  }
}
