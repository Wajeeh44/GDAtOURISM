import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../data/providers/local_place_catalog_provider.dart';
import 'add_hotel_screen.dart';
import 'add_hospital_screen.dart';
import 'add_petrol_pump_screen.dart';

class AdminDashboardScreen extends ConsumerWidget {
  const AdminDashboardScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final catalogState = ref.watch(localPlaceCatalogProvider);
    return Scaffold(
      backgroundColor: const Color(0xFFF5F7FA),
      appBar: AppBar(
        title: const Text('Admin Dashboard'),
        backgroundColor: const Color(0xFF66BB6A),
        foregroundColor: Colors.white,
        elevation: 0,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Stats Grid
            Text('Overview',
                style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                      fontWeight: FontWeight.bold,
                      color: const Color(0xFF1E293B),
                    )),
            const SizedBox(height: 16),
            GridView.count(
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              crossAxisCount: 2,
              crossAxisSpacing: 16,
              mainAxisSpacing: 16,
              children: [
                _buildStatCard(
                  context,
                  icon: Icons.hotel_rounded,
                  count: catalogState.hotels.length.toString(),
                  label: 'Hotels',
                  color: const Color(0xFF66BB6A),
                ),
                _buildStatCard(
                  context,
                  icon: Icons.local_hospital_rounded,
                  count: catalogState.hospitals.length.toString(),
                  label: 'Hospitals',
                  color: const Color(0xFFEF5350),
                ),
                _buildStatCard(
                  context,
                  icon: Icons.local_gas_station_rounded,
                  count: catalogState.petrolPumps.length.toString(),
                  label: 'Petrol Pumps',
                  color: const Color(0xFF42A5F5),
                ),
                _buildStatCard(
                  context,
                  icon: Icons.place_rounded,
                  count: (catalogState.hotels.length +
                          catalogState.hospitals.length +
                          catalogState.petrolPumps.length)
                      .toString(),
                  label: 'Total Places',
                  color: const Color(0xFF7E57C2),
                ),
              ],
            ),
            const SizedBox(height: 24),
            // Actions Grid
            Text('Quick Actions',
                style: Theme.of(context).textTheme.titleLarge?.copyWith(
                      fontWeight: FontWeight.bold,
                      color: const Color(0xFF1E293B),
                    )),
            const SizedBox(height: 16),
            GridView.count(
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              crossAxisCount: 2,
              crossAxisSpacing: 16,
              mainAxisSpacing: 16,
              children: [
                _buildAdminCard(
                  context,
                  icon: Icons.add_business_rounded,
                  title: 'Add Hotel',
                  subtitle: 'Register new hotel',
                  color: const Color(0xFF66BB6A),
                  onTap: () => context.go('/admin/add-hotel'),
                ),
                _buildAdminCard(
                  context,
                  icon: Icons.local_gas_station_rounded,
                  title: 'Add Petrol Pump',
                  subtitle: 'Register fuel station',
                  color: const Color(0xFF42A5F5),
                  onTap: () => context.go('/admin/add-petrol-pump'),
                ),
                _buildAdminCard(
                  context,
                  icon: Icons.local_hospital_rounded,
                  title: 'Add Hospital',
                  subtitle: 'Register healthcare',
                  color: const Color(0xFFEF5350),
                  onTap: () => context.go('/admin/add-hospital'),
                ),
                _buildAdminCard(
                  context,
                  icon: Icons.list_rounded,
                  title: 'View All',
                  subtitle: 'Manage all entries',
                  color: const Color(0xFFFF7043),
                  onTap: () => _showManageDialog(context, ref),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  void _showManageDialog(BuildContext context, WidgetRef ref) {
    showDialog(
      context: context,
      builder: (context) => Dialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        child: Container(
          padding: const EdgeInsets.all(20),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text('Manage Entries',
                  style: Theme.of(context).textTheme.titleLarge?.copyWith(
                        fontWeight: FontWeight.bold,
                      )),
              const SizedBox(height: 20),
              ListTile(
                leading:
                    const Icon(Icons.hotel_rounded, color: Color(0xFF66BB6A)),
                title: const Text('Manage Hotels'),
                trailing: const Icon(Icons.arrow_forward_ios_rounded),
                onTap: () {
                  Navigator.pop(context);
                  Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (context) => const ManageListScreen(
                        type: 'hotel',
                      ),
                    ),
                  );
                },
              ),
              ListTile(
                leading:
                    const Icon(Icons.local_hospital_rounded, color: Color(0xFFEF5350)),
                title: const Text('Manage Hospitals'),
                trailing: const Icon(Icons.arrow_forward_ios_rounded),
                onTap: () {
                  Navigator.pop(context);
                  Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (context) => const ManageListScreen(
                        type: 'hospital',
                      ),
                    ),
                  );
                },
              ),
              ListTile(
                leading:
                    const Icon(Icons.local_gas_station_rounded, color: Color(0xFF42A5F5)),
                title: const Text('Manage Petrol Pumps'),
                trailing: const Icon(Icons.arrow_forward_ios_rounded),
                onTap: () {
                  Navigator.pop(context);
                  Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (context) => const ManageListScreen(
                        type: 'petrolPump',
                      ),
                    ),
                  );
                },
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildStatCard(
    BuildContext context, {
    required IconData icon,
    required String count,
    required String label,
    required Color color,
  }) {
    return Card(
      elevation: 4,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: color.withOpacity(0.2),
                shape: BoxShape.circle,
              ),
              child: Icon(icon, size: 30, color: color),
            ),
            const SizedBox(height: 12),
            Text(
              count,
              style: const TextStyle(
                fontSize: 32,
                fontWeight: FontWeight.bold,
                color: Color(0xFF1E293B),
              ),
            ),
            const SizedBox(height: 4),
            Text(
              label,
              style: TextStyle(
                fontSize: 14,
                color: Colors.grey.shade600,
                fontWeight: FontWeight.w500,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildAdminCard(
    BuildContext context, {
    required IconData icon,
    required String title,
    required String subtitle,
    required Color color,
    required VoidCallback onTap,
  }) {
    return Card(
      elevation: 4,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(16),
        child: Container(
          padding: const EdgeInsets.all(20),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(16),
            gradient: LinearGradient(
              colors: [color.withOpacity(0.1), color.withOpacity(0.05)],
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
            ),
          ),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Container(
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: color.withOpacity(0.2),
                  shape: BoxShape.circle,
                ),
                child: Icon(icon, size: 32, color: color),
              ),
              const SizedBox(height: 16),
              Text(
                title,
                style: const TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
                  color: Color(0xFF1E293B),
                ),
                textAlign: TextAlign.center,
                overflow: TextOverflow.ellipsis,
              ),
              const SizedBox(height: 4),
              Text(
                subtitle,
                style: TextStyle(
                  fontSize: 12,
                  color: Colors.grey.shade600,
                ),
                textAlign: TextAlign.center,
                overflow: TextOverflow.ellipsis,
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class ManageListScreen extends ConsumerWidget {
  final String type;

  const ManageListScreen({super.key, required this.type});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final catalog = ref.watch(localPlaceCatalogProvider);
    final notifier = ref.read(localPlaceCatalogProvider.notifier);
    List items = [];
    Color color = Colors.green;
    String title = '';
    IconData icon = Icons.place_rounded;

    switch (type) {
      case 'hotel':
        items = catalog.hotels;
        color = const Color(0xFF66BB6A);
        title = 'Manage Hotels';
        icon = Icons.hotel_rounded;
        break;
      case 'hospital':
        items = catalog.hospitals;
        color = const Color(0xFFEF5350);
        title = 'Manage Hospitals';
        icon = Icons.local_hospital_rounded;
        break;
      case 'petrolPump':
        items = catalog.petrolPumps;
        color = const Color(0xFF42A5F5);
        title = 'Manage Petrol Pumps';
        icon = Icons.local_gas_station_rounded;
        break;
    }

    return Scaffold(
      backgroundColor: const Color(0xFFF5F7FA),
      appBar: AppBar(
        title: Text(title),
        backgroundColor: color,
        foregroundColor: Colors.white,
        elevation: 0,
      ),
      body: items.isEmpty
          ? Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(icon, size: 80, color: Colors.grey.shade300),
                  const SizedBox(height: 16),
                  Text(
                    'No entries yet',
                    style: TextStyle(
                      fontSize: 18,
                      color: Colors.grey.shade600,
                    ),
                  ),
                ],
              ),
            )
          : ListView.builder(
              padding: const EdgeInsets.all(16),
              itemCount: items.length,
              itemBuilder: (context, index) {
                final item = items[index];
                return Card(
                  margin: const EdgeInsets.only(bottom: 12),
                  child: ListTile(
                    leading: Container(
                      padding: const EdgeInsets.all(10),
                      decoration: BoxDecoration(
                        color: color.withOpacity(0.1),
                        shape: BoxShape.circle,
                      ),
                      child: Icon(icon, color: color),
                    ),
                    title: Text(
                      item.name,
                      style: const TextStyle(fontWeight: FontWeight.bold),
                    ),
                    subtitle: Text(item.description),
                    trailing: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        IconButton(
                          icon: const Icon(Icons.edit_rounded, color: Colors.blue),
                          onPressed: () {
                            Navigator.push(
                              context,
                              MaterialPageRoute(
                                builder: (context) {
                                  switch (type) {
                                    case 'hotel':
                                      return AddHotelScreen(hotel: item);
                                    case 'hospital':
                                      return AddHospitalScreen(hospital: item);
                                    case 'petrolPump':
                                      return AddPetrolPumpScreen(petrolPump: item);
                                    default:
                                      return const SizedBox.shrink();
                                  }
                                },
                              ),
                            );
                          },
                        ),
                        IconButton(
                          icon: const Icon(Icons.delete_rounded, color: Colors.red),
                          onPressed: () async {
                            final confirm = await showDialog<bool>(
                              context: context,
                              builder: (context) => AlertDialog(
                                title: const Text('Delete Entry'),
                                content: const Text('Are you sure you want to delete this entry?'),
                                actions: [
                                  TextButton(
                                    onPressed: () => Navigator.pop(context, false),
                                    child: const Text('Cancel'),
                                  ),
                                  TextButton(
                                    onPressed: () => Navigator.pop(context, true),
                                    child: const Text('Delete', style: TextStyle(color: Colors.red)),
                                  ),
                                ],
                              ),
                            );

                            if (confirm == true) {
                              switch (type) {
                                case 'hotel':
                                  await notifier.deleteHotel(item.id);
                                  break;
                                case 'hospital':
                                  await notifier.deleteHospital(item.id);
                                  break;
                                case 'petrolPump':
                                  await notifier.deletePetrolPump(item.id);
                                  break;
                              }
                              if (context.mounted) {
                                ScaffoldMessenger.of(context).showSnackBar(
                                  const SnackBar(
                                    content: Text('Entry deleted successfully'),
                                    backgroundColor: Colors.green,
                                  ),
                                );
                              }
                            }
                          },
                        ),
                      ],
                    ),
                  ),
                );
              },
            ),
    );
  }
}
