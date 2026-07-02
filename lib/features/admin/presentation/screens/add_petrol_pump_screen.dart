import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../data/models/petrol_pump_model.dart';
import '../../data/providers/local_place_catalog_provider.dart';

class AddPetrolPumpScreen extends ConsumerStatefulWidget {
  final PetrolPumpModel? petrolPump;

  const AddPetrolPumpScreen({super.key, this.petrolPump});

  @override
  ConsumerState<AddPetrolPumpScreen> createState() => _AddPetrolPumpScreenState();
}

class _AddPetrolPumpScreenState extends ConsumerState<AddPetrolPumpScreen> {
  final _formKey = GlobalKey<FormState>();
  late TextEditingController _nameController;
  late TextEditingController _descriptionController;
  late TextEditingController _addressController;
  late TextEditingController _latitudeController;
  late TextEditingController _longitudeController;
  late TextEditingController _contactController;
  late TextEditingController _ownerController;
  late String _selectedRegion;
  final List<String> _fuelTypes = [];
  bool _hasATM = false;
  bool _hasShop = false;
  bool _isEdit = false;

  final List<Map<String, String>> _regions = [
    {'id': 'murree', 'name': 'Murree'},
    {'id': 'nathia_gali', 'name': 'Nathia Gali'},
    {'id': 'ayubia', 'name': 'Ayubia'},
    {'id': 'dunga_gali', 'name': 'Dunga Gali'},
    {'id': 'changla_gali', 'name': 'Changla Gali'},
    {'id': 'thandiani', 'name': 'Thandiani'},
    {'id': 'khanspur', 'name': 'Khanspur'},
    {'id': 'bara_gali', 'name': 'Bara Gali'},
    {'id': 'khaira_gali', 'name': 'Khaira Gali'},
    {'id': 'patriata', 'name': 'Patriata (New Murree)'},
    {'id': 'ghora_gali', 'name': 'Ghora Gali'},
    {'id': 'jhika_gali', 'name': 'Jhika Gali'},
    {'id': 'kuldana', 'name': 'Kuldana'},
  ];

  final List<String> _availableFuelTypes = ['Petrol', 'Diesel', 'CNG', 'LPG'];

  @override
  void initState() {
    super.initState();
    _isEdit = widget.petrolPump != null;
    _nameController = TextEditingController(text: widget.petrolPump?.name ?? '');
    _descriptionController =
        TextEditingController(text: widget.petrolPump?.description ?? '');
    _addressController = TextEditingController(text: widget.petrolPump?.address ?? '');
    _latitudeController =
        TextEditingController(text: widget.petrolPump?.latitude.toString() ?? '');
    _longitudeController =
        TextEditingController(text: widget.petrolPump?.longitude.toString() ?? '');
    _contactController =
        TextEditingController(text: widget.petrolPump?.contactNumber ?? '');
    _ownerController = TextEditingController(text: widget.petrolPump?.ownerName ?? '');
    _selectedRegion = widget.petrolPump?.regionId ?? _regions.first['id']!;
    _hasATM = widget.petrolPump?.hasATM ?? false;
    _hasShop = widget.petrolPump?.hasShop ?? false;
    if (widget.petrolPump != null) {
      _fuelTypes.addAll(widget.petrolPump!.fuelTypes);
    }
  }

  @override
  void dispose() {
    _nameController.dispose();
    _descriptionController.dispose();
    _addressController.dispose();
    _latitudeController.dispose();
    _longitudeController.dispose();
    _contactController.dispose();
    _ownerController.dispose();
    super.dispose();
  }

  Future<void> _submitForm() async {
    if (_formKey.currentState!.validate()) {
      final notifier = ref.read(localPlaceCatalogProvider.notifier);
      
      if (_isEdit) {
        final updatedPump = widget.petrolPump!.copyWith(
          name: _nameController.text,
          description: _descriptionController.text,
          address: _addressController.text,
          latitude: double.parse(_latitudeController.text),
          longitude: double.parse(_longitudeController.text),
          contactNumber: _contactController.text,
          ownerName: _ownerController.text,
          fuelTypes: _fuelTypes,
          hasATM: _hasATM,
          hasShop: _hasShop,
          regionId: _selectedRegion,
        );
        await notifier.updatePetrolPump(updatedPump);
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(
              content: Text('Petrol Pump updated successfully'),
              backgroundColor: Color(0xFF42A5F5),
            ),
          );
          Navigator.pop(context);
        }
      } else {
        final pump = PetrolPumpModel(
          id: DateTime.now().millisecondsSinceEpoch.toString(),
          name: _nameController.text,
          description: _descriptionController.text,
          regionId: _selectedRegion,
          address: _addressController.text,
          latitude: double.parse(_latitudeController.text),
          longitude: double.parse(_longitudeController.text),
          contactNumber: _contactController.text,
          ownerName: _ownerController.text,
          fuelTypes: _fuelTypes,
          hasATM: _hasATM,
          hasShop: _hasShop,
          createdAt: DateTime.now(),
          status: 'approved',
          approvedAt: DateTime.now(),
        );

        await notifier.addPetrolPump(pump);

        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(
              content: Text('Petrol pump saved and mapped successfully'),
              backgroundColor: Color(0xFF42A5F5),
            ),
          );
          Navigator.pop(context);
        }
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF5F7FA),
      appBar: AppBar(
        title: Text(_isEdit ? 'Edit Petrol Pump' : 'Add Petrol Pump'),
        backgroundColor: const Color(0xFF42A5F5),
        foregroundColor: Colors.white,
        elevation: 0,
      ),
      body: Form(
        key: _formKey,
        child: ListView(
          padding: const EdgeInsets.all(16),
          children: [
            _buildTextField(
              controller: _nameController,
              label: 'Pump Name',
              validator: (value) => value?.isEmpty ?? true ? 'Required' : null,
            ),
            const SizedBox(height: 16),
            _buildTextField(
              controller: _descriptionController,
              label: 'Description',
              maxLines: 3,
              validator: (value) => value?.isEmpty ?? true ? 'Required' : null,
            ),
            const SizedBox(height: 16),
            DropdownButtonFormField<String>(
              value: _selectedRegion,
              decoration: InputDecoration(
                labelText: 'Region',
                filled: true,
                fillColor: Colors.white,
                border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
              ),
              items: _regions
                  .map((region) => DropdownMenuItem(
                        value: region['id'],
                        child: Text(region['name']!),
                      ))
                  .toList(),
              onChanged: (value) => setState(() => _selectedRegion = value!),
            ),
            const SizedBox(height: 16),
            _buildTextField(
              controller: _addressController,
              label: 'Address',
              validator: (value) => value?.isEmpty ?? true ? 'Required' : null,
            ),
            const SizedBox(height: 16),
            Row(
              children: [
                Expanded(
                  child: _buildTextField(
                    controller: _latitudeController,
                    label: 'Latitude',
                    keyboardType: const TextInputType.numberWithOptions(decimal: true),
                    validator: (value) => value?.isEmpty ?? true ? 'Required' : null,
                  ),
                ),
                const SizedBox(width: 16),
                Expanded(
                  child: _buildTextField(
                    controller: _longitudeController,
                    label: 'Longitude',
                    keyboardType: const TextInputType.numberWithOptions(decimal: true),
                    validator: (value) => value?.isEmpty ?? true ? 'Required' : null,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 16),
            _buildTextField(
              controller: _contactController,
              label: 'Contact Number',
              keyboardType: TextInputType.phone,
              validator: (value) => value?.isEmpty ?? true ? 'Required' : null,
            ),
            const SizedBox(height: 16),
            _buildTextField(
              controller: _ownerController,
              label: 'Owner Name',
              validator: (value) => value?.isEmpty ?? true ? 'Required' : null,
            ),
            const SizedBox(height: 16),
            const Text('Fuel Types', style: TextStyle(fontWeight: FontWeight.bold)),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: _availableFuelTypes.map((fuel) {
                final isSelected = _fuelTypes.contains(fuel);
                return FilterChip(
                  label: Text(fuel),
                  selected: isSelected,
                  onSelected: (selected) {
                    setState(() {
                      if (selected) {
                        _fuelTypes.add(fuel);
                      } else {
                        _fuelTypes.remove(fuel);
                      }
                    });
                  },
                  selectedColor: const Color(0xFF42A5F5).withOpacity(0.3),
                  checkmarkColor: const Color(0xFF42A5F5),
                );
              }).toList(),
            ),
            const SizedBox(height: 16),
            SwitchListTile(
              title: const Text('Has ATM'),
              value: _hasATM,
              onChanged: (value) => setState(() => _hasATM = value),
            ),
            SwitchListTile(
              title: const Text('Has Shop'),
              value: _hasShop,
              onChanged: (value) => setState(() => _hasShop = value),
            ),
            const SizedBox(height: 24),
            ElevatedButton(
              onPressed: _submitForm,
              style: ElevatedButton.styleFrom(
                backgroundColor: const Color(0xFF42A5F5),
                foregroundColor: Colors.white,
                padding: const EdgeInsets.symmetric(vertical: 16),
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
              ),
              child: Text(
                _isEdit ? 'Update Petrol Pump' : 'Add Petrol Pump',
                style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildTextField({
    required TextEditingController controller,
    required String label,
    int maxLines = 1,
    TextInputType? keyboardType,
    String? Function(String?)? validator,
  }) {
    return TextFormField(
      controller: controller,
      decoration: InputDecoration(
        labelText: label,
        filled: true,
        fillColor: Colors.white,
        border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
      ),
      maxLines: maxLines,
      keyboardType: keyboardType,
      validator: validator,
    );
  }
}
