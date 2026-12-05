import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../../constants/app_colors.dart';
import '../../../constants/app_strings.dart';
import '../../../constants/app_typography.dart';
import '../../../providers/location_provider.dart';
import '../../../services/location_service.dart';
import '../../../widgets/skeleton_loaders.dart';
import '../../checkout/widgets/delivery_pin_picker_modal.dart';

class DeliveryLocationSheet extends StatefulWidget {
  const DeliveryLocationSheet({super.key});

  static Future<void> show(BuildContext context) {
    return showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      constraints: const BoxConstraints(maxWidth: 640),
      builder: (_) => const DeliveryLocationSheet(),
    );
  }

  @override
  State<DeliveryLocationSheet> createState() => _DeliveryLocationSheetState();
}

class _DeliveryLocationSheetState extends State<DeliveryLocationSheet> {
  late final TextEditingController _locationController;
  String? _statusNote;

  @override
  void initState() {
    super.initState();
    final locationProvider = context.read<LocationProvider>();
    final savedLabel = locationProvider.locationLabel ?? '';
    _locationController = TextEditingController(
      text: savedLabel.startsWith('GPS (') ? '' : savedLabel,
    );
  }

  @override
  void dispose() {
    _locationController.dispose();
    super.dispose();
  }

  Future<void> _handleDetectGps() async {
    final locationProvider = context.read<LocationProvider>();
    final result = await locationProvider.detectCurrentLocation(
      requestPermissionIfNeeded: true,
    );

    if (!mounted) return;
    switch (result.status) {
      case LocationLookupStatus.resolved:
        _locationController.text = result.label ?? '';
        Navigator.pop(context);
        break;
      case LocationLookupStatus.permissionDenied:
        setState(() {
          _statusNote =
              'Location permission wasn\'t granted. Type your area below or choose a landmark.';
        });
        break;
      case LocationLookupStatus.permissionDeniedForever:
        setState(() {
          _statusNote =
              'Location access is turned off in Settings. Enable it in Settings, or type your area or choose a landmark below.';
        });
        break;
      case LocationLookupStatus.serviceDisabled:
        setState(() {
          _statusNote =
              'GPS is turned off on your device. Turn on Location Services, or type your area or choose a landmark below.';
        });
        break;
      case LocationLookupStatus.unavailable:
        setState(() {
          _statusNote =
              'Could not detect your GPS location on this device. Type your area or choose a landmark below.';
        });
        break;
    }
  }

  Future<void> _saveManualLocation() async {
    final text = _locationController.text.trim();
    if (text.isEmpty) {
      setState(() {
        _statusNote =
            'Enter a neighborhood or street, or choose a landmark below.';
      });
      return;
    }
    await context.read<LocationProvider>().setManualLocation(text);
    if (mounted) Navigator.pop(context);
  }

  Future<void> _openLandmarkPicker() async {
    final locationProvider = context.read<LocationProvider>();
    final navigator = Navigator.of(context);
    await DeliveryPinPickerModal.show(
      context: context,
      initialSubcity: locationProvider.subcity,
      onLocationSelected: (point) async {
        await locationProvider.setFromLandmarkPoint(point);
        if (navigator.canPop()) {
          navigator.pop();
        }
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final s = AppStrings.of(context);
    final locationProvider = context.watch<LocationProvider>();
    final activeAccent = isDark ? AppColors.gold : AppColors.primary;
    final onActiveAccent = isDark ? AppColors.onGold : AppColors.goldLight;
    final bottomInset = MediaQuery.viewInsetsOf(context).bottom;
    final screenHeight = MediaQuery.sizeOf(context).height;

    final showPermissionNotice = _statusNote != null ||
        locationProvider.permissionDenied ||
        locationProvider.serviceDisabled;

    final noticeText = _statusNote ??
        (locationProvider.permissionDeniedForever
            ? 'Location access is turned off in Settings. Enable it in Settings, or type your area or choose a landmark below.'
            : locationProvider.permissionDenied
                ? 'Location permission wasn\'t granted. Type your area below or choose a landmark.'
                : 'GPS is turned off on your device. Turn on Location Services, or type your area or choose a landmark below.');

    return Align(
      alignment: Alignment.bottomCenter,
      child: ConstrainedBox(
        constraints: BoxConstraints(
          maxWidth: 640,
          maxHeight: screenHeight * 0.88,
        ),
        child: Material(
          color: isDark ? AppColors.darkSurface : AppColors.lightSurface,
          borderRadius: const BorderRadius.vertical(top: Radius.circular(24)),
          clipBehavior: Clip.antiAlias,
          child: SingleChildScrollView(
            padding: EdgeInsets.fromLTRB(20, 10, 20, bottomInset + 16),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Center(
                  child: Container(
                    width: 44,
                    height: 4,
                    margin: const EdgeInsets.only(bottom: 10),
                    decoration: BoxDecoration(
                      color: isDark ? AppColors.darkBorder : AppColors.lightBorder,
                      borderRadius: BorderRadius.circular(2),
                    ),
                  ),
                ),

                Row(
                  children: [
                    Container(
                      padding: const EdgeInsets.all(7),
                      decoration: BoxDecoration(
                        color: activeAccent.withValues(alpha: 0.14),
                        shape: BoxShape.circle,
                      ),
                      child: Icon(
                        Icons.location_on_rounded,
                        color: activeAccent,
                        size: 20,
                      ),
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            s.deliveryLocation,
                            style: AppTypography.sectionHeading(context),
                          ),
                          Text(
                            s.deliveryLocationRoutingHint,
                            style: AppTypography.metadata(context, fontSize: 11.5),
                          ),
                        ],
                      ),
                    ),
                    IconButton(
                      icon: const Icon(Icons.close_rounded),
                      tooltip: s.close,
                      onPressed: () => Navigator.pop(context),
                    ),
                  ],
                ),

                const SizedBox(height: 10),

                if (showPermissionNotice) ...[
                  Container(
                    width: double.infinity,
                    padding: const EdgeInsets.all(10),
                    decoration: BoxDecoration(
                      color: isDark
                          ? AppColors.darkElevated
                          : AppColors.gold.withValues(alpha: 0.14),
                      borderRadius: BorderRadius.circular(12),
                      border: Border.all(
                        color: isDark
                            ? AppColors.darkBorder
                            : AppColors.goldOnLight.withValues(alpha: 0.28),
                      ),
                    ),
                    child: Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Icon(
                          Icons.info_outline_rounded,
                          size: 18,
                          color: isDark ? AppColors.gold : AppColors.goldOnLight,
                        ),
                        const SizedBox(width: 8),
                        Expanded(
                          child: Text(
                            noticeText,
                            style: AppTypography.bodyCompact(context, fontSize: 12.5),
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 10),
                ],

                // Group 1: Quick Select (GPS, Landmarks, Subcities)
                Text(
                  s.quickSelect,
                  style: AppTypography.cardTitle(context, fontSize: 13.5),
                ),
                const SizedBox(height: 2),
                Text(
                  s.quickSelectHint,
                  style: AppTypography.metadata(context, fontSize: 11.5),
                ),
                const SizedBox(height: 8),

                Container(
                  width: double.infinity,
                  padding: const EdgeInsets.all(10),
                  decoration: BoxDecoration(
                    color: isDark ? AppColors.darkCard : AppColors.lightBackground,
                    borderRadius: BorderRadius.circular(14),
                    border: Border.all(
                      color: isDark ? AppColors.darkBorder : AppColors.lightBorder,
                    ),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      if (locationProvider.isDetecting)
                        const SkeletonBox(
                          width: double.infinity,
                          height: 44,
                          borderRadius: BorderRadius.all(Radius.circular(12)),
                        )
                      else
                        Row(
                          children: [
                            Expanded(
                              child: OutlinedButton.icon(
                                onPressed: _handleDetectGps,
                                style: OutlinedButton.styleFrom(
                                  foregroundColor: activeAccent,
                                  side: BorderSide(color: activeAccent),
                                  padding: const EdgeInsets.symmetric(
                                    horizontal: 10,
                                    vertical: 10,
                                  ),
                                  shape: RoundedRectangleBorder(
                                    borderRadius: BorderRadius.circular(12),
                                  ),
                                ),
                                icon: const Icon(Icons.my_location_rounded, size: 17),
                                label: Text(
                                  s.useGps,
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                ),
                              ),
                            ),
                            const SizedBox(width: 8),
                            Expanded(
                              child: OutlinedButton.icon(
                                onPressed: _openLandmarkPicker,
                                style: OutlinedButton.styleFrom(
                                  padding: const EdgeInsets.symmetric(
                                    horizontal: 10,
                                    vertical: 10,
                                  ),
                                  shape: RoundedRectangleBorder(
                                    borderRadius: BorderRadius.circular(12),
                                  ),
                                ),
                                icon: const Icon(Icons.pin_drop_outlined, size: 17),
                                label: Text(
                                  s.pickLandmark,
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                ),
                              ),
                            ),
                          ],
                        ),
                      if (locationProvider.permissionDeniedForever) ...[
                        const SizedBox(height: 4),
                        TextButton.icon(
                          onPressed: () => locationProvider.openAppSettings(),
                          icon: const Icon(Icons.settings_outlined, size: 18),
                          label: Text(s.openSettings),
                        ),
                      ],
                      const SizedBox(height: 8),
                      Wrap(
                        spacing: 6,
                        runSpacing: 6,
                        children: LocationService.knownAddisSubcities
                            .take(6)
                            .map((subcity) {
                          final label = '$subcity, Addis Ababa';
                          final isSelected =
                              locationProvider.displayLocation == label;
                          return ActionChip(
                            visualDensity: VisualDensity.compact,
                            materialTapTargetSize:
                                MaterialTapTargetSize.shrinkWrap,
                            backgroundColor: isSelected
                                ? activeAccent.withValues(alpha: 0.16)
                                : (isDark
                                    ? AppColors.darkElevated
                                    : AppColors.lightSurface),
                            side: BorderSide(
                              color: isSelected
                                  ? activeAccent
                                  : (isDark
                                      ? AppColors.darkBorder
                                      : AppColors.lightBorder),
                            ),
                            label: Text(
                              subcity,
                              style: AppTypography.metadata(
                                context,
                                fontSize: 12.5,
                                fontWeight: isSelected
                                    ? FontWeight.w700
                                    : FontWeight.w600,
                                color: isSelected
                                    ? activeAccent
                                    : (isDark
                                        ? AppColors.darkTextPrimary
                                        : AppColors.lightTextPrimary),
                              ),
                            ),
                            avatar: Icon(
                              isSelected
                                  ? Icons.check_circle_rounded
                                  : Icons.place_outlined,
                              size: 15,
                              color: isSelected
                                  ? activeAccent
                                  : (isDark
                                      ? AppColors.darkTextSecondary
                                      : AppColors.lightTextSecondary),
                            ),
                            onPressed: () async {
                              await locationProvider.setManualLocation(
                                label,
                                subcity: subcity,
                              );
                              if (context.mounted) Navigator.pop(context);
                            },
                          );
                        }).toList(),
                      ),
                    ],
                  ),
                ),

                const SizedBox(height: 12),

                // Group 2: Custom Street / Delivery Note
                Text(
                  s.customStreetNote,
                  style: AppTypography.cardTitle(context, fontSize: 13.5),
                ),
                const SizedBox(height: 2),
                Text(
                  locationProvider.displayLocation.startsWith('GPS (')
                      ? s.tr(
                          'Using ${locationProvider.displayLocation}. Enter a street or include a subcity (e.g. Bole) for routing.',
                          '${locationProvider.displayLocation} በመጠቀም ላይ። መንገድ ወይም ክፍለ ከተማ (ለምሳሌ ቦሌ) ያስገቡ።',
                        )
                      : s.tr(
                          'Include a subcity name to update routing, or keep ${locationProvider.subcity}.',
                          'መስመሩን ለማዘመን የክፍለ ከተማ ስም ያካትቱ፣ ወይም ${locationProvider.subcity}ን ይቀጥሉ።',
                        ),
                  style: AppTypography.metadata(context, fontSize: 11.5),
                ),
                const SizedBox(height: 8),
                TextField(
                  controller: _locationController,
                  textInputAction: TextInputAction.done,
                  onSubmitted: (_) => _saveManualLocation(),
                  maxLength: 80,
                  buildCounter: (_,
                          {required currentLength,
                          required isFocused,
                          maxLength}) =>
                      null,
                  decoration: InputDecoration(
                    hintText: s.deliveryAddressHint,
                    prefixIcon: const Icon(Icons.edit_location_alt_outlined),
                    suffixIcon: _locationController.text.isNotEmpty
                        ? IconButton(
                            icon: const Icon(Icons.clear_rounded, size: 18),
                            tooltip: s.clearLocation,
                            onPressed: () {
                              setState(() {
                                _locationController.clear();
                              });
                            },
                          )
                        : null,
                  ),
                  onChanged: (_) => setState(() {}),
                ),

                const SizedBox(height: 10),

                SizedBox(
                  width: double.infinity,
                  child: ElevatedButton.icon(
                    onPressed: _saveManualLocation,
                    style: ElevatedButton.styleFrom(
                      backgroundColor: activeAccent,
                      foregroundColor: onActiveAccent,
                      padding: const EdgeInsets.symmetric(vertical: 13),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(14),
                      ),
                    ),
                    icon: const Icon(Icons.check_rounded, size: 18),
                    label: Text(s.saveLocation),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
