import 'dart:ui';
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:intl/intl.dart';
import 'package:lucide_icons/lucide_icons.dart';
import 'package:diagonal_decoration/diagonal_decoration.dart';
import 'package:auto_size_text/auto_size_text.dart';

class PaymentCard extends StatelessWidget {
  final DateTime date;
  final String title;
  final String amount;
  final List<String> details;
  final VoidCallback? onTap;
  final String currencySymbol;

  const PaymentCard({
    super.key,
    required this.date,
    required this.title,
    required this.amount,
    required this.details,
    this.onTap,
    this.currencySymbol = 'GH₵',
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final cs = theme.colorScheme;
    final isDark = theme.brightness == Brightness.dark;
    final dateFormatter = DateFormat('MMM dd, yyyy');

    final cardRadius = 22.0;

    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(cardRadius),
        child: Container(
          margin: const EdgeInsets.symmetric(vertical: 12, horizontal: 4),
          padding: const EdgeInsets.all(18),
          decoration: BoxDecoration(
            gradient: LinearGradient(
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
              colors: [
                cs.primary.withOpacity(isDark ? 0.18 : 0.08),
                cs.surface,
              ],
            ),
            borderRadius: BorderRadius.circular(cardRadius),
            border: Border.all(
              color: cs.outlineVariant.withOpacity(0.35),
              width: 1.2,
            ),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withOpacity(isDark ? 0.25 : 0.08),
                blurRadius: 20,
                offset: const Offset(0, 10),
              ),
            ],
          ),
          foregroundDecoration: MatrixDecoration(
            lineColor: cs.outlineVariant.withOpacity(0.25),
            backgroundColor: Colors.transparent,
            radius: Radius.circular(cardRadius),
            lineWidth: 0.65,
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              /// HEADER ROW
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Frosted Icon Tile
                  ClipRRect(
                    borderRadius: BorderRadius.circular(14),
                    child: BackdropFilter(
                      filter: ImageFilter.blur(sigmaX: 14, sigmaY: 14),
                      child: Container(
                        height: 50,
                        width: 50,
                        decoration: BoxDecoration(
                          gradient: LinearGradient(
                            colors: [
                              cs.primary.withOpacity(0.15),
                              cs.secondary.withOpacity(0.08),
                            ],
                            begin: Alignment.topLeft,
                            end: Alignment.bottomRight,
                          ),
                          border: Border.all(
                            color: cs.outline.withOpacity(0.3),
                            width: 1,
                          ),
                        ),
                        alignment: Alignment.center,
                        child: Icon(
                          LucideIcons.creditCard,
                          color: cs.primary,
                          size: 24,
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(width: 14),

                  // Title + Date
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        AutoSizeText(
                          title,
                          maxLines: 1,
                          minFontSize: 14,
                          overflow: TextOverflow.ellipsis,
                          style: GoogleFonts.inter(
                            fontSize: 18,
                            fontWeight: FontWeight.w700,
                            color: cs.onSurface,
                          ),
                        ),
                        const SizedBox(height: 6),
                        Container(
                          padding: const EdgeInsets.symmetric(
                              horizontal: 10, vertical: 4),
                          decoration: ShapeDecoration(
                            color: cs.surfaceContainerHighest.withOpacity(
                                isDark ? 0.25 : 0.6),
                            shape: StadiumBorder(
                              side: BorderSide(
                                  color: cs.outlineVariant.withOpacity(0.4)),
                            ),
                          ),
                          child: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Icon(LucideIcons.calendar,
                                  size: 14, color: cs.onSurfaceVariant),
                              const SizedBox(width: 6),
                              Flexible(
                                child: AutoSizeText(
                                  dateFormatter.format(date),
                                  maxLines: 1,
                                  minFontSize: 10,
                                  overflow: TextOverflow.ellipsis,
                                  style: GoogleFonts.inter(
                                    fontSize: 12.5,
                                    fontWeight: FontWeight.w600,
                                    color: cs.onSurfaceVariant,
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),

                  const SizedBox(width: 10),

                  // Amount
                  Flexible(
                    child: AutoSizeText(
                      _formatAmount(amount, currencySymbol),
                      maxLines: 1,
                      minFontSize: 14,
                      overflow: TextOverflow.ellipsis,
                      textAlign: TextAlign.right,
                      style: GoogleFonts.inter(
                        fontSize: 24,
                        fontWeight: FontWeight.w800,
                        color: cs.primary,
                        letterSpacing: 0.3,
                      ),
                    ),
                  ),
                ],
              ),

              const SizedBox(height: 18),

              Divider(
                color: cs.outlineVariant.withOpacity(0.6),
                thickness: 0.8,
                height: 22,
              ),

              const SizedBox(height: 10),

              /// DETAILS TAGS
              Wrap(
                spacing: 8,
                runSpacing: 8,
                children: details.map((detail) {
                  return Container(
                    padding: const EdgeInsets.symmetric(
                        horizontal: 12, vertical: 6),
                    decoration: BoxDecoration(
                      gradient: LinearGradient(
                        colors: [
                          cs.secondary.withOpacity(isDark ? 0.25 : 0.6),
                          cs.secondaryContainer
                              .withOpacity(isDark ? 0.18 : 0.5),
                        ],
                      ),
                      borderRadius: BorderRadius.circular(20),
                      border: Border.all(
                        color: cs.outline.withOpacity(0.25),
                      ),
                    ),
                    child: AutoSizeText(
                      detail,
                      maxLines: 1,
                      minFontSize: 10,
                      overflow: TextOverflow.ellipsis,
                      style: GoogleFonts.inter(
                        fontSize: 12.5,
                        fontWeight: FontWeight.w700,
                        color: cs.onSecondaryContainer,
                        letterSpacing: 0.2,
                      ),
                    ),
                  );
                }).toList(),
              ),

              if (onTap != null) ...[
                const SizedBox(height: 14),
                Row(
                  mainAxisAlignment: MainAxisAlignment.end,
                  children: [
                    Flexible(
                      child: AutoSizeText(
                        'View details',
                        maxLines: 1,
                        minFontSize: 10,
                        overflow: TextOverflow.ellipsis,
                        style: GoogleFonts.inter(
                          fontSize: 13,
                          fontWeight: FontWeight.w700,
                          color: cs.primary,
                        ),
                      ),
                    ),
                    const SizedBox(width: 4),
                    Icon(
                      Icons.chevron_right,
                      size: 18,
                      color: cs.primary,
                    ),
                  ],
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }

  String _formatAmount(String raw, String symbol) {
    final cleaned = raw.replaceAll(',', '').trim();
    final value = double.tryParse(cleaned);
    if (value == null) return '$symbol$raw';

    final nf = NumberFormat.currency(
      locale: 'en_GH',
      symbol: symbol,
      decimalDigits: 2,
    );
    return nf.format(value);
  }
}
