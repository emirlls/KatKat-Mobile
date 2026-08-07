import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/widgets/widgets.dart';
import '../../management/models/location.dart';
import '../../management/services/location_service.dart';

/// Mirrors `LocationFilter.tsx` + `useNameAndLocationFilters.ts`'s filter value shape - unlike
/// NeighborhoodPicker, every level offers "Tümü" (no filter) instead of requiring a full
/// City -> District -> Neighborhood drill-down.
class LocationFilterValue {
  final int? cityId;
  final int? districtId;
  final int? neighborhoodId;

  const LocationFilterValue({this.cityId, this.districtId, this.neighborhoodId});

  static const empty = LocationFilterValue();
}

/// Mirrors `LocationFilter.tsx`: an independent, all-optional City/District/Neighborhood filter row.
class LocationFilter extends ConsumerStatefulWidget {
  final LocationFilterValue value;
  final ValueChanged<LocationFilterValue> onChanged;

  const LocationFilter({super.key, required this.value, required this.onChanged});

  @override
  ConsumerState<LocationFilter> createState() => _LocationFilterState();
}

class _LocationFilterState extends ConsumerState<LocationFilter> {
  List<CityDto> _cities = [];
  List<DistrictDto> _districts = [];
  List<NeighborhoodDto> _neighborhoods = [];

  @override
  void initState() {
    super.initState();
    ref.read(locationServiceProvider).getCities().then((cities) {
      if (mounted) setState(() => _cities = cities);
    });
    _loadDistricts(widget.value.cityId);
    _loadNeighborhoods(widget.value.districtId);
  }

  @override
  void didUpdateWidget(covariant LocationFilter oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.value.cityId != widget.value.cityId) _loadDistricts(widget.value.cityId);
    if (oldWidget.value.districtId != widget.value.districtId) _loadNeighborhoods(widget.value.districtId);
  }

  Future<void> _loadDistricts(int? cityId) async {
    if (cityId == null) {
      setState(() => _districts = []);
      return;
    }
    final districts = await ref.read(locationServiceProvider).getDistrictsByCity(cityId);
    if (mounted) setState(() => _districts = districts);
  }

  Future<void> _loadNeighborhoods(int? districtId) async {
    if (districtId == null) {
      setState(() => _neighborhoods = []);
      return;
    }
    final neighborhoods = await ref.read(locationServiceProvider).getNeighborhoodsByDistrict(districtId);
    if (mounted) setState(() => _neighborhoods = neighborhoods);
  }

  @override
  Widget build(BuildContext context) {
    return KatKatRow(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        SizedBox(
          width: 160,
          child: KatKatSelect<int>(
            label: 'İl',
            value: widget.value.cityId,
            onChanged: (cityId) => widget.onChanged(LocationFilterValue(cityId: cityId)),
            items: [
              const DropdownMenuItem(value: null, child: Text('Tümü')),
              for (final city in _cities) DropdownMenuItem(value: city.id, child: Text(city.name)),
            ],
          ),
        ),
        SizedBox(
          width: 160,
          child: KatKatSelect<int>(
            label: 'İlçe',
            value: widget.value.districtId,
            onChanged: widget.value.cityId == null
                ? (_) {}
                : (districtId) => widget.onChanged(LocationFilterValue(cityId: widget.value.cityId, districtId: districtId)),
            items: [
              const DropdownMenuItem(value: null, child: Text('Tümü')),
              for (final district in _districts) DropdownMenuItem(value: district.id, child: Text(district.name)),
            ],
          ),
        ),
        SizedBox(
          width: 160,
          child: KatKatSelect<int>(
            label: 'Mahalle',
            value: widget.value.neighborhoodId,
            onChanged: widget.value.districtId == null
                ? (_) {}
                : (neighborhoodId) => widget.onChanged(LocationFilterValue(
                      cityId: widget.value.cityId,
                      districtId: widget.value.districtId,
                      neighborhoodId: neighborhoodId,
                    )),
            items: [
              const DropdownMenuItem(value: null, child: Text('Tümü')),
              for (final neighborhood in _neighborhoods) DropdownMenuItem(value: neighborhood.id, child: Text(neighborhood.name)),
            ],
          ),
        ),
      ],
    );
  }
}
