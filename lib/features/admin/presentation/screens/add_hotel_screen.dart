import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../data/models/hotel_model.dart';
import '../../data/providers/local_place_catalog_provider.dart';

class AddHotelScreen extends ConsumerStatefulWidget {
  final HotelModel? hotel;

  const AddHotelScreen({super.key, this.hotel});

  @override
  ConsumerState<AddHotelScreen> createState() => _AddHotelScreenState();
}

class _AddHotelScreenState extends ConsumerState<AddHotelScreen> {
  final _formKey = GlobalKey<FormState>();
  late TextEditingController _nameController;
  late TextEditingController _descriptionController;
  late TextEditingController _addressController;
  late TextEditingController _latitudeController;
  late TextEditingController _longitudeController;
  late TextEditingController _contactController;
  late TextEditingController _ownerController;
  late String _selectedRegion;
  final List<String> _amenities = [];
  int _rating = 3;
  int _priceRange = 3;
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

  final List<String> _availableAmenities = [
    'WiFi',
    'Parking',
    'Restaurant',
    'Room Service',
    'AC',
    'Heating',
    'Gym',
    'Pool',
    'Spa',
    'Laundry',
  ];

  @override
  void initState() {
    super.initState();
    _isEdit = widget.hotel != null;
    _nameController = TextEditingController(text: widget.hotel?.name ?? '');
    _descriptionController =
        TextEditingController(text: widget.hotel?.description ?? '');
    _addressController = TextEditingController(text: widget.hotel?.address ?? '');
    _latitudeController =
        TextEditingController(text: widget.hotel?.latitude.toString() ?? '');
    _longitudeController =
        TextEditingController(text: widget.hotel?.longitude.toString() ?? '');
    _contactController =
        TextEditingController(text: widget.hotel?.contactNumber ?? '');
    _ownerController = TextEditingController(text: widget.hotel?.ownerName ?? '');
    _selectedRegion = widget.hotel?.regionId ?? _regions.first['id']!;
    _rating = widget.hotel?.rating ?? 3;
    _priceRange = widget.hotel?.priceRange ?? 3;
    if (widget.hotel != null) {
      _amenities.addAll(widget.hotel!.amenities);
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
        final updatedHotel = widget.hotel!.copyWith(
          name: _nameController.text,
          description: _descriptionController.text,
          address: _addressController.text,
          latitude: double.parse(_latitudeController.text),
          longitude: double.parse(_longitudeController.text),
          contactNumber: _contactController.text,
          ownerName: _ownerController.text,
          amenities: _amenities,
          rating: _rating,
          priceRange: _priceRange,
          regionId: _selectedRegion,
        );
        await notifier.updateHotel(updatedHotel);
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(
              content: Text('Hotel updated successfully'),
              backgroundColor: Color(0xFF66BB6A),
            ),
          );
          Navigator.pop(context);
        }
      } else {
        final hotel = HotelModel(
          id: DateTime.now().millisecondsSinceEpoch.toString(),
          name: _nameController.text,
          description: _descriptionController.text,
          regionId: _selectedRegion,
          address: _addressController.text,
          latitude: double.parse(_latitudeController.text),
          longitude: double.parse(_longitudeController.text),
          contactNumber: _contactController.text,
          ownerName: _ownerController.text,
          amenities: _amenities,
          rating: _rating,
          priceRange: _priceRange,
          createdAt: DateTime.now(),
          status: 'approved',
          approvedAt: DateTime.now(),
        );

        await notifier.addHotel(hotel);

        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(
              content: Text('Hotel saved and mapped successfully'),
              backgroundColor: Color(0xFF66BB6A),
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
        title: Text(_isEdit ? 'Edit Hotel' : 'Add Hotel'),
        backgroundColor: const Color(0xFF66BB6A),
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
              label: 'Hotel Name',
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
            const Text('Rating', style: TextStyle(fontWeight: FontWeight.bold)),
            Slider(
              value: _rating.toDouble(),
              min: 1,
              max: 5,
              divisions: 4,
              label: '$_rating Stars',
              onChanged: (value) => setState(() => _rating = value.toInt()),
            ),
            const SizedBox(height: 16),
            const Text('Price Range', style: TextStyle(fontWeight: FontWeight.bold)),
            Slider(
              value: _priceRange.toDouble(),
              min: 1,
              max: 5,
              divisions: 4,
              label: '\$' * _priceRange,
              onChanged: (value) => setState(() => _priceRange = value.toInt()),
            ),
            const SizedBox(height: 16),
            const Text('Amenities', style: TextStyle(fontWeight: FontWeight.bold)),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: _availableAmenities.map((amenity) {
                final isSelected = _amenities.contains(amenity);
                return FilterChip(
                  label: Text(amenity),
                  selected: isSelected,
                  onSelected: (selected) {
                    setState(() {
                      if (selected) {
                        _amenities.add(amenity);
                      } else {
                        _amenities.remove(amenity);
                      }
                    });
                  },
                  selectedColor: const Color(0xFF66BB6A).withOpacity(0.3),
                  checkmarkColor: const Color(0xFF66BB6A),
                );
              }).toList(),
            ),
            const SizedBox(height: 24),
            ElevatedButton(
              onPressed: _submitForm,
              style: ElevatedButton.styleFrom(
                backgroundColor: const Color(0xFF66BB6A),
                foregroundColor: Colors.white,
                padding: const EdgeInsets.symmetric(vertical: 16),
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
              ),
              child: Text(
                _isEdit ? 'Update Hotel' : 'Add Hotel',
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
