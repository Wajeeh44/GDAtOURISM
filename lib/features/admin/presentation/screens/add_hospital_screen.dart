import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../data/models/hospital_model.dart';
import '../../data/providers/local_place_catalog_provider.dart';

class AddHospitalScreen extends ConsumerStatefulWidget {
  final HospitalModel? hospital;

  const AddHospitalScreen({super.key, this.hospital});

  @override
  ConsumerState<AddHospitalScreen> createState() => _AddHospitalScreenState();
}

class _AddHospitalScreenState extends ConsumerState<AddHospitalScreen> {
  final _formKey = GlobalKey<FormState>();
  late TextEditingController _nameController;
  late TextEditingController _descriptionController;
  late TextEditingController _addressController;
  late TextEditingController _latitudeController;
  late TextEditingController _longitudeController;
  late TextEditingController _contactController;
  late TextEditingController _adminController;
  late String _selectedRegion;
  final List<String> _facilities = [];
  bool _hasEmergency247 = false;
  bool _hasAmbulance = false;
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

  final List<String> _availableFacilities = [
    'Emergency',
    'Pharmacy',
    'Laboratory',
    'X-Ray',
    'ICU',
    'Surgery',
    'Maternity',
    'Dental',
    'Eye Care',
    'Physiotherapy',
  ];

  @override
  void initState() {
    super.initState();
    _isEdit = widget.hospital != null;
    _nameController = TextEditingController(text: widget.hospital?.name ?? '');
    _descriptionController =
        TextEditingController(text: widget.hospital?.description ?? '');
    _addressController = TextEditingController(text: widget.hospital?.address ?? '');
    _latitudeController =
        TextEditingController(text: widget.hospital?.latitude.toString() ?? '');
    _longitudeController =
        TextEditingController(text: widget.hospital?.longitude.toString() ?? '');
    _contactController =
        TextEditingController(text: widget.hospital?.contactNumber ?? '');
    _adminController = TextEditingController(text: widget.hospital?.adminName ?? '');
    _selectedRegion = widget.hospital?.regionId ?? _regions.first['id']!;
    _hasEmergency247 = widget.hospital?.hasEmergency247 ?? false;
    _hasAmbulance = widget.hospital?.hasAmbulance ?? false;
    if (widget.hospital != null) {
      _facilities.addAll(widget.hospital!.facilities);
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
    _adminController.dispose();
    super.dispose();
  }

  Future<void> _submitForm() async {
    if (_formKey.currentState!.validate()) {
      final notifier = ref.read(localPlaceCatalogProvider.notifier);
      
      if (_isEdit) {
        final updatedHospital = widget.hospital!.copyWith(
          name: _nameController.text,
          description: _descriptionController.text,
          address: _addressController.text,
          latitude: double.parse(_latitudeController.text),
          longitude: double.parse(_longitudeController.text),
          contactNumber: _contactController.text,
          adminName: _adminController.text,
          facilities: _facilities,
          hasEmergency247: _hasEmergency247,
          hasAmbulance: _hasAmbulance,
          regionId: _selectedRegion,
        );
        await notifier.updateHospital(updatedHospital);
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(
              content: Text('Hospital updated successfully'),
              backgroundColor: Color(0xFFEF5350),
            ),
          );
          Navigator.pop(context);
        }
      } else {
        final hospital = HospitalModel(
          id: DateTime.now().millisecondsSinceEpoch.toString(),
          name: _nameController.text,
          description: _descriptionController.text,
          regionId: _selectedRegion,
          address: _addressController.text,
          latitude: double.parse(_latitudeController.text),
          longitude: double.parse(_longitudeController.text),
          contactNumber: _contactController.text,
          adminName: _adminController.text,
          facilities: _facilities,
          hasEmergency247: _hasEmergency247,
          hasAmbulance: _hasAmbulance,
          createdAt: DateTime.now(),
          status: 'approved',
          approvedAt: DateTime.now(),
        );

        await notifier.addHospital(hospital);

        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(
              content: Text('Hospital saved and mapped successfully'),
              backgroundColor: Color(0xFFEF5350),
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
        title: Text(_isEdit ? 'Edit Hospital' : 'Add Hospital'),
        backgroundColor: const Color(0xFFEF5350),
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
              label: 'Hospital Name',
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
              controller: _adminController,
              label: 'Admin Name',
              validator: (value) => value?.isEmpty ?? true ? 'Required' : null,
            ),
            const SizedBox(height: 16),
            const Text('Facilities', style: TextStyle(fontWeight: FontWeight.bold)),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: _availableFacilities.map((facility) {
                final isSelected = _facilities.contains(facility);
                return FilterChip(
                  label: Text(facility),
                  selected: isSelected,
                  onSelected: (selected) {
                    setState(() {
                      if (selected) {
                        _facilities.add(facility);
                      } else {
                        _facilities.remove(facility);
                      }
                    });
                  },
                  selectedColor: const Color(0xFFEF5350).withOpacity(0.3),
                  checkmarkColor: const Color(0xFFEF5350),
                );
              }).toList(),
            ),
            const SizedBox(height: 16),
            SwitchListTile(
              title: const Text('24/7 Emergency'),
              value: _hasEmergency247,
              onChanged: (value) => setState(() => _hasEmergency247 = value),
            ),
            SwitchListTile(
              title: const Text('Has Ambulance'),
              value: _hasAmbulance,
              onChanged: (value) => setState(() => _hasAmbulance = value),
            ),
            const SizedBox(height: 24),
            ElevatedButton(
              onPressed: _submitForm,
              style: ElevatedButton.styleFrom(
                backgroundColor: const Color(0xFFEF5350),
                foregroundColor: Colors.white,
                padding: const EdgeInsets.symmetric(vertical: 16),
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
              ),
              child: Text(
                _isEdit ? 'Update Hospital' : 'Add Hospital',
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
