import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../../constants/app_colors.dart';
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
    _locationController = TextEditingController(
      text: locationProvider.locationLabel ?? '',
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
            padding: EdgeInsets.fromLTRB(20, 14, 20, bottomInset + 24),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Center(
                  child: Container(
                    width: 44,
                    height: 4,
                    margin: const EdgeInsets.only(bottom: 14),
                    decoration: BoxDecoration(
                      color: isDark ? AppColors.darkBorder : AppColors.lightBorder,
                      borderRadius: BorderRadius.circular(2),
                    ),
                  ),
                ),

                Row(
                  children: [
                    Container(
                      padding: const EdgeInsets.all(8),
                      decoration: BoxDecoration(
                        color: activeAccent.withValues(alpha: 0.14),
                        shape: BoxShape.circle,
                      ),
                      child: Icon(
                        Icons.location_on_rounded,
                        color: activeAccent,
                        size: 22,
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'Delivery Location',
                            style: AppTypography.sectionHeading(context),
                          ),
                          Text(
                            'Choose where your orders should be delivered',
                            style: AppTypography.metadata(context),
                          ),
                        ],
                      ),
                    ),
                    IconButton(
                      icon: const Icon(Icons.close_rounded),
                      tooltip: 'Close',
                      onPressed: () => Navigator.pop(context),
                    ),
                  ],
                ),

                const SizedBox(height: 14),

                if (showPermissionNotice) ...[
                  Container(
                    width: double.infinity,
                    padding: const EdgeInsets.all(12),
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
                        const SizedBox(width: 10),
                        Expanded(
                          child: Text(
                            noticeText,
                            style: AppTypography.bodyCompact(context, fontSize: 13),
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 14),
                ],

                // GPS action row
                if (locationProvider.isDetecting)
                  const Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      SkeletonBox(
                        width: double.infinity,
                        height: 48,
                        borderRadius: BorderRadius.all(Radius.circular(14)),
                      ),
                      SizedBox(height: 6),
                    ],
                  )
                else
                  Wrap(
                    spacing: 10,
                    runSpacing: 8,
                    children: [
                      OutlinedButton.icon(
                        onPressed: _handleDetectGps,
                        style: OutlinedButton.styleFrom(
                          foregroundColor: activeAccent,
                          side: BorderSide(color: activeAccent),
                          padding: const EdgeInsets.symmetric(
                            horizontal: 14,
                            vertical: 12,
                          ),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(12),
                          ),
                        ),
                        icon: const Icon(Icons.my_location_rounded, size: 18),
                        label: const Text('Use Current GPS Location'),
                      ),
                      if (locationProvider.permissionDeniedForever)
                        TextButton.icon(
                          onPressed: () => locationProvider.openAppSettings(),
                          icon: const Icon(Icons.settings_outlined, size: 18),
                          label: const Text('Open Settings'),
                        ),
                    ],
                  ),

                const SizedBox(height: 16),

                // Manual text edit
                Text(
                  'Neighborhood or Street',
                  style: AppTypography.cardTitle(context, fontSize: 13.5),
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
                    hintText: 'e.g., Bole Medhanialem, Addis Ababa',
                    prefixIcon: const Icon(Icons.edit_location_alt_outlined),
                    suffixIcon: _locationController.text.isNotEmpty
                        ? IconButton(
                            icon: const Icon(Icons.clear_rounded, size: 18),
                            tooltip: 'Clear location',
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

                const SizedBox(height: 12),

                // Quick Addis Ababa subcity chips
                Text(
                  'Popular Areas in Addis Ababa',
                  style: AppTypography.metadata(
                    context,
                    fontSize: 12,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                const SizedBox(height: 8),
                Wrap(
                  spacing: 8,
                  runSpacing: 8,
                  children: LocationService.knownAddisSubcities
                      .take(6)
                      .map((subcity) {
                    final label = '$subcity, Addis Ababa';
                    final isSelected = locationProvider.displayLocation == label;
                    return ActionChip(
                      label: Text(subcity),
                      avatar: Icon(
                        isSelected
                            ? Icons.check_circle_rounded
                            : Icons.place_outlined,
                        size: 16,
                        color: isSelected ? activeAccent : null,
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

                const SizedBox(height: 18),

                Row(
                  children: [
                    Expanded(
                      child: OutlinedButton.icon(
                        onPressed: _openLandmarkPicker,
                        style: OutlinedButton.styleFrom(
                          padding: const EdgeInsets.symmetric(vertical: 14),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(14),
                          ),
                        ),
                        icon: const Icon(Icons.pin_drop_outlined, size: 18),
                        label: const Text('Pick Landmark'),
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: ElevatedButton.icon(
                        onPressed: _saveManualLocation,
                        style: ElevatedButton.styleFrom(
                          backgroundColor: activeAccent,
                          foregroundColor: onActiveAccent,
                          padding: const EdgeInsets.symmetric(vertical: 14),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(14),
                          ),
                        ),
                        icon: const Icon(Icons.check_rounded, size: 18),
                        label: const Text('Save Location'),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
