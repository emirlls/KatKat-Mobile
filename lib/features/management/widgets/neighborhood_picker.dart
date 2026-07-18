import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/widgets/widgets.dart';
import '../models/location.dart';
import '../services/location_service.dart';

/// Mirrors `NeighborhoodPicker.tsx`: a cascading City -> District -> Neighborhood picker. Note it
/// always starts with no City/District selected even when editing an existing Neighborhood id -
/// the caller must reselect the full chain, matching the web app's own (unchanged) behavior.
class NeighborhoodPicker extends ConsumerStatefulWidget {
  final int? neighborhoodId;
  final ValueChanged<int?> onChanged;

  const NeighborhoodPicker({super.key, required this.neighborhoodId, required this.onChanged});

  @override
  ConsumerState<NeighborhoodPicker> createState() => _NeighborhoodPickerState();
}

class _NeighborhoodPickerState extends ConsumerState<NeighborhoodPicker> {
  List<CityDto> _cities = [];
  List<DistrictDto> _districts = [];
  List<NeighborhoodDto> _neighborhoods = [];
  int? _cityId;
  int? _districtId;

  @override
  void initState() {
    super.initState();
    ref.read(locationServiceProvider).getCities().then((cities) {
      if (mounted) setState(() => _cities = cities);
    });
  }

  Future<void> _onCityChanged(int? cityId) async {
    setState(() {
      _cityId = cityId;
      _districtId = null;
      _districts = [];
      _neighborhoods = [];
    });
    widget.onChanged(null);
    if (cityId == null) return;
    final districts = await ref.read(locationServiceProvider).getDistrictsByCity(cityId);
    if (mounted) setState(() => _districts = districts);
  }

  Future<void> _onDistrictChanged(int? districtId) async {
    setState(() {
      _districtId = districtId;
      _neighborhoods = [];
    });
    widget.onChanged(null);
    if (districtId == null) return;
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
            value: _cityId,
            onChanged: _onCityChanged,
            items: [
              const DropdownMenuItem(value: null, child: Text('Seçiniz')),
              for (final city in _cities) DropdownMenuItem(value: city.id, child: Text(city.name)),
            ],
          ),
        ),
        SizedBox(
          width: 160,
          child: KatKatSelect<int>(
            label: 'İlçe',
            value: _districtId,
            onChanged: _cityId == null ? (_) {} : _onDistrictChanged,
            items: [
              const DropdownMenuItem(value: null, child: Text('Seçiniz')),
              for (final district in _districts) DropdownMenuItem(value: district.id, child: Text(district.name)),
            ],
          ),
        ),
        SizedBox(
          width: 160,
          child: KatKatSelect<int>(
            label: 'Mahalle',
            value: widget.neighborhoodId,
            onChanged: _districtId == null ? (_) {} : widget.onChanged,
            items: [
              const DropdownMenuItem(value: null, child: Text('Seçiniz')),
              for (final neighborhood in _neighborhoods)
                DropdownMenuItem(value: neighborhood.id, child: Text(neighborhood.name)),
            ],
          ),
        ),
      ],
    );
  }
}
