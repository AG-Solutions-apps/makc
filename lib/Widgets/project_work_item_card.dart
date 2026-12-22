import 'package:flutter/material.dart';
import 'package:makc/Model/project_model.dart';
import 'package:makc/Utils/app_theme.dart';
import 'package:makc/Utils/currency_helper.dart';

class ProjectWorkItemCard extends StatelessWidget {
  const ProjectWorkItemCard({
    super.key,
    required this.sub,
    this.imageUrl,
    this.showCheckbox = false,
    this.isChecked = false,
    this.onCheckedChanged,
  });

  final ProjectSubModel sub;
  final String? imageUrl;
  final bool showCheckbox;
  final bool isChecked;
  final ValueChanged<bool>? onCheckedChanged;

  @override
  Widget build(BuildContext context) {
    final status = sub.quotationSubStatus ?? 'Ongoing';
    final isComplete = status.toLowerCase().contains('complete');
    final locationParts = [
      if (sub.floorName != null && sub.floorName!.trim().isNotEmpty)
        sub.floorName!.trim(),
      if (sub.areaName != null && sub.areaName!.trim().isNotEmpty)
        sub.areaName!.trim(),
    ].join(' • ');

    final isItemInstalled = showCheckbox ? isChecked : sub.isInstalled;
    final isCompact = showCheckbox;

    final cardContent = Container(
      margin: EdgeInsets.only(bottom: isCompact ? 8 : 12),
      decoration: BoxDecoration(
        color: isCompact && isChecked ? null : AppColors.cardBg,
        gradient: isCompact && isChecked
            ? const LinearGradient(
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
                colors: [
                  Color(0xFFFFFFFF),
                  Color(0xFFECFDF5),
                  Color(0xFFD1FAE5),
                ],
              )
            : null,
        borderRadius: BorderRadius.circular(isCompact ? 14 : 18),
        border: Border.all(
          color: isCompact && isChecked
              ? AppColors.success.withValues(alpha: 0.45)
              : AppColors.border,
          width: isCompact && isChecked ? 1.3 : 1,
        ),
        boxShadow: AppColors.cardShadow,
      ),
      child: Material(
        color: Colors.transparent,
        borderRadius: BorderRadius.circular(isCompact ? 14 : 18),
        child: InkWell(
          onTap: showCheckbox && onCheckedChanged != null
              ? () => onCheckedChanged!(!isChecked)
              : null,
          borderRadius: BorderRadius.circular(isCompact ? 14 : 18),
          child: Padding(
            padding: isCompact
                ? const EdgeInsets.symmetric(horizontal: 12, vertical: 10)
                : const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    if (!showCheckbox) ...[
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 8,
                          vertical: 3,
                        ),
                        decoration: BoxDecoration(
                          color: const Color(0xFFEFF6FF),
                          borderRadius: BorderRadius.circular(6),
                        ),
                        child: Text(
                          '#${sub.quotationSubSort ?? sub.id}',
                          style: const TextStyle(
                            fontSize: 11,
                            fontWeight: FontWeight.w800,
                            color: Color(0xff2D3290),
                          ),
                        ),
                      ),
                      const SizedBox(width: 8),
                    ],
                    if (locationParts.isNotEmpty) ...[
                      Expanded(
                        child: Text(
                          locationParts,
                          style: TextStyle(
                            fontSize: isCompact ? 11 : 12,
                            fontWeight: FontWeight.w600,
                            color: const Color(0xFF475569),
                          ),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        ),
                      ),
                    ] else
                      const Spacer(),
                    if (showCheckbox)
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 7,
                          vertical: 2.5,
                        ),
                        decoration: BoxDecoration(
                          color: const Color(0xFFF1F5F9),
                          borderRadius: BorderRadius.circular(7),
                        ),
                        child: Text(
                          'Qty ${sub.quotationSubQuantity}',
                          style: const TextStyle(
                            fontSize: 10.5,
                            fontWeight: FontWeight.w700,
                            color: Color(0xFF334155),
                          ),
                        ),
                      )
                    else
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 9,
                          vertical: 3,
                        ),
                        decoration: BoxDecoration(
                          color: isComplete
                              ? const Color(0xFFECFDF5)
                              : const Color(0xFFFFFBEB),
                          borderRadius: BorderRadius.circular(20),
                        ),
                        child: Text(
                          status,
                          style: TextStyle(
                            fontSize: 11,
                            fontWeight: FontWeight.w700,
                            color: isComplete
                                ? const Color(0xFF047857)
                                : const Color(0xFFB45309),
                          ),
                        ),
                      ),
                  ],
                ),
                SizedBox(height: isCompact ? 6 : 10),
                Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    if (sub.productImage != null &&
                        sub.productImage!.trim().isNotEmpty &&
                        imageUrl != null)
                      Padding(
                        padding: EdgeInsets.only(right: isCompact ? 10 : 12),
                        child: ClipRRect(
                          borderRadius: BorderRadius.circular(8),
                          child: Image.network(
                            imageUrl!,
                            width: isCompact ? 38 : 48,
                            height: isCompact ? 38 : 48,
                            fit: BoxFit.cover,
                            errorBuilder: (_, _, _) => const SizedBox.shrink(),
                          ),
                        ),
                      ),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            children: [
                              Flexible(
                                child: Text(
                                  sub.productName,
                                  style: TextStyle(
                                    fontSize: isCompact ? 13.5 : 15,
                                    fontWeight: FontWeight.w800,
                                    color: const Color(0xFF0F172A),
                                  ),
                                ),
                              ),
                              if (sub.productModule != null &&
                                  sub.productModule!.trim().isNotEmpty) ...[
                                const SizedBox(width: 6),
                                Container(
                                  padding: const EdgeInsets.symmetric(
                                    horizontal: 6,
                                    vertical: 1.5,
                                  ),
                                  decoration: BoxDecoration(
                                    color: const Color(0xFFF1F5F9),
                                    borderRadius: BorderRadius.circular(5),
                                  ),
                                  child: Text(
                                    sub.productModule!,
                                    style: TextStyle(
                                      fontSize: isCompact ? 9.5 : 10.5,
                                      fontWeight: FontWeight.w700,
                                      color: const Color(0xFF334155),
                                    ),
                                  ),
                                ),
                              ],
                            ],
                          ),
                          if (sub.subServiceName != null &&
                              sub.subServiceName!.isNotEmpty) ...[
                            SizedBox(height: isCompact ? 2 : 3),
                            Text(
                              sub.subServiceName!,
                              style: TextStyle(
                                fontSize: isCompact ? 11 : 12,
                                color: const Color(0xFF64748B),
                              ),
                            ),
                          ],
                          if (sub.quotationSubNotes != null &&
                              sub.quotationSubNotes!.trim().isNotEmpty) ...[
                            SizedBox(height: isCompact ? 2 : 4),
                            Text(
                              'Note: ${sub.quotationSubNotes!}',
                              style: TextStyle(
                                fontSize: isCompact ? 10.5 : 11.5,
                                fontWeight: FontWeight.w600,
                                color: const Color(0xff2D3290),
                              ),
                            ),
                          ],
                        ],
                      ),
                    ),
                  ],
                ),
                SizedBox(height: isCompact ? 6 : 10),
                const Divider(height: 1, color: Color(0xFFF1F5F9)),
                SizedBox(height: isCompact ? 5 : 8),
                if (showCheckbox)
                  Row(
                    crossAxisAlignment: CrossAxisAlignment.center,
                    children: [
                      Text(
                        'Installation Status',
                        style: AppTheme.style(
                          fontSize: 11,
                          fontWeight: FontWeight.w600,
                          color: AppColors.textMuted,
                        ),
                      ),
                      const Spacer(),
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 8,
                          vertical: 2.5,
                        ),
                        decoration: BoxDecoration(
                          color: isItemInstalled
                              ? AppColors.successBg
                              : const Color(0xFFF1F5F9),
                          borderRadius: BorderRadius.circular(10),
                        ),
                        child: Text(
                          isItemInstalled ? 'Installed' : 'Not Installed',
                          style: AppTheme.style(
                            fontSize: 10.5,
                            fontWeight: FontWeight.w700,
                            color: isItemInstalled
                                ? AppColors.success
                                : AppColors.textMuted,
                          ),
                        ),
                      ),
                      const SizedBox(width: 6),
                      Checkbox(
                        value: isChecked,
                        onChanged: onCheckedChanged == null
                            ? null
                            : (val) => onCheckedChanged!(val ?? false),
                        activeColor: AppColors.success,
                        visualDensity: const VisualDensity(
                          horizontal: -4,
                          vertical: -4,
                        ),
                        materialTapTargetSize: MaterialTapTargetSize.shrinkWrap,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(5),
                        ),
                      ),
                    ],
                  )
                else
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(
                        'Qty ${sub.quotationSubQuantity} × ${formatIndianCurrency(sub.quotationSubPrice)}',
                        style: const TextStyle(
                          fontSize: 12,
                          color: Color(0xFF475569),
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                      Row(
                        children: [
                          if (sub.quotationSubIsInstalled != null) ...[
                            Container(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 8,
                                vertical: 3,
                              ),
                              decoration: BoxDecoration(
                                color: isItemInstalled
                                    ? const Color(0xFFECFDF5)
                                    : const Color(0xFFF1F5F9),
                                borderRadius: BorderRadius.circular(12),
                              ),
                              child: Text(
                                isItemInstalled ? 'Installed' : 'Not Installed',
                                style: TextStyle(
                                  fontSize: 10.5,
                                  fontWeight: FontWeight.w700,
                                  color: isItemInstalled
                                      ? const Color(0xFF047857)
                                      : const Color(0xFF64748B),
                                ),
                              ),
                            ),
                            const SizedBox(width: 8),
                          ],
                          Text(
                            formatIndianCurrency(sub.quotationSubAmount),
                            style: const TextStyle(
                              fontSize: 14,
                              fontWeight: FontWeight.w800,
                              color: Color(0xFF0F172A),
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
              ],
            ),
          ),
        ),
      ),
    );

    return cardContent;
  }
}
