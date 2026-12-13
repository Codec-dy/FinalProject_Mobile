import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../Util/api_service.dart';
import '../Util/user_data.dart';

class MyCarScreen extends StatefulWidget {
  const MyCarScreen({super.key});

  @override
  State<MyCarScreen> createState() => _MyCarScreenState();
}

class _MyCarScreenState extends State<MyCarScreen> {
  final _formKey = GlobalKey<FormState>();
  final _mileageController = TextEditingController();
  static const _fuelTypes = [
    'Gasoline',
    'Diesel',
    'Hybrid',
  ];

  String? _fuelType;
  String? _loadedVehicleId;
  bool _isSaving = false;

  @override
  void dispose() {
    _mileageController.dispose();
    super.dispose();
  }

  void _syncForm(Map<String, dynamic>? vehicle) {
    final id = vehicle?['id']?.toString();
    if (id == null || id == _loadedVehicleId) return;

    _loadedVehicleId = id;
    _mileageController.text = vehicle?['mileage']?.toString() ?? '';
    final existingFuelType = vehicle?['fuel_type']?.toString() ?? '';
    _fuelType = _fuelTypes.firstWhere(
      (type) => type.toLowerCase() == existingFuelType.toLowerCase(),
      orElse: () => existingFuelType,
    );
    if (_fuelType!.isEmpty) _fuelType = null;
  }

  String? _validateMileage(String? value) {
    final mileage = int.tryParse(value?.trim() ?? '');
    if (mileage == null || mileage < 0) {
      return 'Enter a valid mileage';
    }
    return null;
  }

  Future<void> _saveChanges() async {
    if (_isSaving || !_formKey.currentState!.validate()) return;

    final vehicle = context.read<UserData>().vehicleInfo;
    final vehicleId = vehicle?['id']?.toString();
    if (vehicleId == null || vehicleId.isEmpty || _fuelType == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Choose a fuel type before saving.')),
      );
      return;
    }

    setState(() => _isSaving = true);
    final response = await ApiService.updateData(
      dest: 'vehicleInfo/${Uri.encodeComponent(vehicleId)}',
      bodyJson: {
        'mileage': int.parse(_mileageController.text.trim()),
        'fuel_type': _fuelType,
      },
    );

    if (!mounted) return;
    setState(() => _isSaving = false);

    final updatedVehicle = response?['vehicle'];
    if (response?['success'] == true &&
        updatedVehicle is Map<String, dynamic>) {
      context.read<UserData>().setVehicleInfo(updatedVehicle);
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Vehicle details updated.')),
      );
      return;
    }

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          response?['detail']?.toString() ??
              'Could not save your vehicle details. Please try again.',
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final vehicle = context.watch<UserData>().vehicleInfo;
    _syncForm(vehicle);

    if (vehicle == null) {
      return Scaffold(
        appBar: AppBar(title: const Text('My Car')),
        body: const Center(
          child: Padding(
            padding: EdgeInsets.all(24),
            child: Text(
              'Sign in and add a vehicle to view your car details.',
              textAlign: TextAlign.center,
            ),
          ),
        ),
      );
    }

    final make = vehicle['make']?.toString() ?? '';
    final model = vehicle['model']?.toString() ?? '';
    final year = vehicle['year']?.toString() ?? '';
    final title = '$year $make $model'.trim();
    final currentFuel = _fuelType;
    final options = [
      ..._fuelTypes,
      if (currentFuel != null &&
          currentFuel.isNotEmpty &&
          !_fuelTypes.contains(currentFuel))
        currentFuel,
    ];

    return Scaffold(
      appBar: AppBar(title: const Text('My Car')),
      body: SafeArea(
        child: ListView(
        padding: const EdgeInsets.fromLTRB(20, 20, 20, 32),
        children: [
          Container(
            padding: const EdgeInsets.all(22),
            decoration: BoxDecoration(
              color: const Color(0xFF0A2034),
              borderRadius: BorderRadius.circular(20),
              border: Border.all(color: Colors.white.withValues(alpha: 0.08)),
            ),
            child: Column(
              children: [
                Container(
                  width: 68,
                  height: 68,
                  decoration: BoxDecoration(
                    color: Colors.lightBlueAccent.withValues(alpha: 0.14),
                    borderRadius: BorderRadius.circular(20),
                  ),
                  child: const Icon(
                    Icons.directions_car_filled_rounded,
                    color: Colors.lightBlueAccent,
                    size: 36,
                  ),
                ),
                const SizedBox(height: 14),
                Text(
                  title.isEmpty ? 'My Car' : title,
                  textAlign: TextAlign.center,
                  style: Theme.of(context).textTheme.titleLarge?.copyWith(
                        fontWeight: FontWeight.w700,
                      ),
                ),
                if ((vehicle['engine']?.toString() ?? '').isNotEmpty) ...[
                  const SizedBox(height: 5),
                  Text(
                    vehicle['engine'].toString(),
                    style: const TextStyle(color: Colors.white60),
                  ),
                ],
              ],
            ),
          ),
          const SizedBox(height: 20),
          Container(
            padding: const EdgeInsets.all(20),
            decoration: BoxDecoration(
              color: const Color(0xFF0A2034),
              borderRadius: BorderRadius.circular(20),
              border: Border.all(color: Colors.white.withValues(alpha: 0.08)),
            ),
            child: Form(
              key: _formKey,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    'Vehicle details',
                    style: TextStyle(fontSize: 17, fontWeight: FontWeight.w600),
                  ),
                  const SizedBox(height: 16),
                  TextFormField(
                    controller: _mileageController,
                    keyboardType: TextInputType.number,
                    textInputAction: TextInputAction.next,
                    validator: _validateMileage,
                    decoration: InputDecoration(
                      labelText: 'Mileage',
                      suffixText: 'miles',
                      prefixIcon: const Icon(Icons.speed_rounded),
                      filled: true,
                      fillColor: Colors.white.withValues(alpha: 0.035),
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(14),
                      ),
                    ),
                  ),
                  const SizedBox(height: 16),
                  DropdownButtonFormField<String>(
                    initialValue: currentFuel,
                    decoration: InputDecoration(
                      labelText: 'Fuel type',
                      prefixIcon: const Icon(Icons.local_gas_station_outlined),
                      filled: true,
                      fillColor: Colors.white.withValues(alpha: 0.035),
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(14),
                      ),
                    ),
                    items: options
                        .map(
                          (type) => DropdownMenuItem(
                            value: type,
                            child: Text(type),
                          ),
                        )
                        .toList(),
                    onChanged: _isSaving
                        ? null
                        : (value) => setState(() => _fuelType = value),
                    validator: (value) =>
                        value == null ? 'Select a fuel type' : null,
                  ),
                  const SizedBox(height: 22),
                  SizedBox(
                    width: double.infinity,
                    child: FilledButton.icon(
                      onPressed: _isSaving ? null : _saveChanges,
                      icon: _isSaving
                          ? const SizedBox(
                              width: 18,
                              height: 18,
                              child: CircularProgressIndicator(strokeWidth: 2),
                            )
                          : const Icon(Icons.save_outlined),
                      label: Text(_isSaving ? 'Saving...' : 'Save changes'),
                      style: FilledButton.styleFrom(
                        padding: const EdgeInsets.symmetric(vertical: 15),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
      ),
    );
  }
}