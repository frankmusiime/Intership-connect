import 'package:flutter/material.dart';
import 'package:cached_network_image/cached_network_image.dart';
import 'package:intl/intl.dart';
import '../../models/internship.dart';

class InternshipCard extends StatelessWidget {
  final Internship internship;
  final VoidCallback? onTap;
  final VoidCallback? onBookmark;
  final bool bookmarked;
  const InternshipCard(
      {super.key,
      required this.internship,
      this.onTap,
      this.onBookmark,
      this.bookmarked = false});

  @override
  Widget build(BuildContext context) {
    final t = Theme.of(context);
    return Card(
      elevation: 2,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(16),
        child: Padding(
          padding: const EdgeInsets.all(16),
          child:
              Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Container(
                width: 56,
                height: 56,
                decoration: BoxDecoration(
                  color: t.colorScheme.surfaceContainerHighest,
                  borderRadius: BorderRadius.circular(12),
                ),
                child: internship.startupLogoUrl == null
                    ? const Icon(Icons.business, size: 28)
                    : ClipRRect(
                        borderRadius: BorderRadius.circular(12),
                        child: CachedNetworkImage(
                          imageUrl: internship.startupLogoUrl!,
                          width: 56,
                          height: 56,
                          fit: BoxFit.cover,
                          placeholder: (_, __) =>
                              const Center(child: CircularProgressIndicator()),
                          errorWidget: (_, __, ___) =>
                              const Icon(Icons.business, size: 28),
                        ),
                      ),
              ),
              const SizedBox(width: 12),
              Expanded(
                  child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                    Text(
                      internship.title,
                      style: t.textTheme.titleMedium?.copyWith(
                        fontWeight: FontWeight.w600,
                        color: t.colorScheme.onSurface,
                      ),
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                    ),
                    const SizedBox(height: 4),
                    Row(children: [
                      Icon(Icons.business_center,
                          size: 14, color: t.colorScheme.outline),
                      const SizedBox(width: 4),
                      Expanded(
                        child: Text(
                          internship.startupName,
                          style: t.textTheme.bodySmall
                              ?.copyWith(color: t.colorScheme.outline),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        ),
                      ),
                    ]),
                    const SizedBox(height: 8),
                    Wrap(spacing: 6, runSpacing: 6, children: [
                      _Chip(label: internship.workMode.name, theme: t),
                      _Chip(
                          label: internship.isPaid ? 'Paid' : 'Unpaid',
                          theme: t),
                      if (internship.location != null)
                        _Chip(label: internship.location!, theme: t),
                    ]),
                  ])),
              if (onBookmark != null)
                Padding(
                  padding: const EdgeInsets.only(left: 8),
                  child: IconButton(
                    onPressed: onBookmark,
                    icon: Icon(
                      bookmarked ? Icons.bookmark : Icons.bookmark_border,
                      color: bookmarked
                          ? t.colorScheme.primary
                          : t.colorScheme.outline,
                    ),
                  ),
                ),
            ]),
            const SizedBox(height: 12),
            Row(children: [
              Icon(Icons.calendar_today,
                  size: 14, color: t.colorScheme.outline),
              const SizedBox(width: 4),
              Text(
                'Apply by ${DateFormat.yMMMd().format(internship.deadline)}',
                style: t.textTheme.bodySmall
                    ?.copyWith(color: t.colorScheme.outline),
              ),
              const Spacer(),
              _Chip(label: internship.category, theme: t),
            ]),
          ]),
        ),
      ),
    );
  }
}

class _Chip extends StatelessWidget {
  final String label;
  final ThemeData theme;
  const _Chip({required this.label, required this.theme});

  @override
  Widget build(BuildContext context) {
    final cs = theme.colorScheme;
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
      decoration: BoxDecoration(
        color: cs.secondaryContainer.withValues(alpha: 0.7),
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: cs.outline.withValues(alpha: 0.2)),
      ),
      child: Text(
        label,
        style: TextStyle(
          color: cs.onSecondaryContainer,
          fontSize: 11,
          fontWeight: FontWeight.w500,
          letterSpacing: 0.2,
        ),
      ),
    );
  }
}
