import 'package:flutter/material.dart';

import 'package:tiaw_jung/l10n/app_localizations.dart';
import 'package:tiaw_jung/src/core/widgets/illustrations.dart';
import 'package:tiaw_jung/src/features/explore/domain/province_guide.dart';
import 'package:tiaw_jung/src/theme/app_colors.dart';

/// A province as an illustrated card: landmark strip on top, name, Thai or
/// English name and suggested days below. With [onToggle] it carries a
/// round add / added button in the corner.
class PlaceCard extends StatelessWidget {
  const PlaceCard({
    super.key,
    required this.place,
    required this.onTap,
    this.added,
    this.onToggle,
    this.artHeight = 66,
  });

  final PlaceInfo place;
  final VoidCallback onTap;
  final bool? added;
  final VoidCallback? onToggle;
  final double artHeight;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final colors = AppColors.of(context);
    final isThai = Localizations.localeOf(context).languageCode == 'th';
    final isAdded = added ?? false;
    final name = place.province.localName(context);

    return DecoratedBox(
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(22),
        border: Border.all(color: isAdded ? colors.primary : colors.card, width: 2),
        boxShadow: [
          BoxShadow(color: colors.textPrimary.withValues(alpha: 0.07), blurRadius: 14, offset: const Offset(0, 6)),
        ],
      ),
      child: Material(
        color: colors.card,
        borderRadius: BorderRadius.circular(20),
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          onTap: onTap,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              SizedBox(
                height: artHeight,
                child: Stack(
                  children: [
                    Positioned.fill(
                      child: LandmarkArt(kind: place.art, color: place.artColor(colors), tint: place.tint(colors)),
                    ),
                    if (onToggle != null)
                      Positioned(
                        right: 6,
                        top: 6,
                        child: Semantics(
                          container: true,
                          button: true,
                          toggled: isAdded,
                          label: isAdded ? l10n.placeRemoveFromTrip(name) : l10n.placeAddToTrip(name),
                          excludeSemantics: true,
                          child: Material(
                            color: isAdded ? colors.primary : colors.card,
                            shape: const CircleBorder(),
                            elevation: 2,
                            shadowColor: colors.textPrimary.withValues(alpha: 0.4),
                            child: InkWell(
                              customBorder: const CircleBorder(),
                              onTap: onToggle,
                              child: SizedBox(
                                width: 40,
                                height: 40,
                                child: Icon(
                                  isAdded ? Icons.check_rounded : Icons.add_rounded,
                                  size: 22,
                                  color: isAdded ? colors.textOnPrimary : colors.textPrimary,
                                ),
                              ),
                            ),
                          ),
                        ),
                      ),
                  ],
                ),
              ),
              Padding(
                padding: const EdgeInsets.fromLTRB(12, 9, 12, 11),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      name,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(fontSize: 15, fontWeight: FontWeight.w800, color: colors.textPrimary),
                    ),
                    Text(
                      '${isThai ? place.province.nameEn : place.province.nameTh} · ${l10n.placeDays(place.days)}',
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(fontSize: 12.5, color: colors.textMuted),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
