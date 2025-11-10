import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart';
import 'package:location/location.dart';
import '../plugins/theme/theme_provider.dart';
import '../plugins/theme/colors.dart';

class ClinicMapScreen extends ConsumerStatefulWidget {
  @override
  ConsumerState<ClinicMapScreen> createState() => _ClinicMapScreenState();
}

class _ClinicMapScreenState extends ConsumerState<ClinicMapScreen>
    with TickerProviderStateMixin {
  late AnimationController _animationController;
  late Animation<double> _fadeAnimation;
  late Animation<Offset> _slideAnimation;
  
  LatLng? _userLocation;
  bool _loading = true;
  String _selectedFilter = 'All';
  final List<String> _filters = ['All', 'Hospitals', 'Clinics', 'Specialized'];
  
  final List<Map<String, dynamic>> nearbyHospitals = [
    {
      'name': 'Nairobi Women\'s Hospital',
      'distance': '0.5 km',
      'rating': 4.5,
      'specialty': 'Gynecology & Obstetrics',
      'type': 'Hospital',
      'position': LatLng(-1.2871, 36.8219),
      'phone': '+254 20 366 2000',
      'address': 'Ralph Bunche Road, Nairobi',
      'services': ['Gynecology', 'Obstetrics', 'Fertility', 'Cancer Care'],
      'open24h': true,
      'emergency': true,
    },
    {
      'name': 'Aga Khan University Hospital',
      'distance': '1.2 km',
      'rating': 4.8,
      'specialty': 'Multi-Specialty',
      'type': 'Hospital',
      'position': LatLng(-1.2921, 36.8269),
      'phone': '+254 20 366 2000',
      'address': '3rd Parklands Avenue, Nairobi',
      'services': ['Cardiology', 'Oncology', 'Neurology', 'Pediatrics'],
      'open24h': true,
      'emergency': true,
    },
    {
      'name': 'Kenyatta National Hospital',
      'distance': '2.1 km',
      'rating': 4.3,
      'specialty': 'Public Hospital',
      'type': 'Hospital',
      'position': LatLng(-1.2971, 36.8169),
      'phone': '+254 20 272 6300',
      'address': 'Hospital Road, Nairobi',
      'services': ['General Medicine', 'Surgery', 'Emergency', 'Maternity'],
      'open24h': true,
      'emergency': true,
    },
    {
      'name': 'Mater Hospital',
      'distance': '1.8 km',
      'rating': 4.6,
      'specialty': 'Catholic Hospital',
      'type': 'Hospital',
      'position': LatLng(-1.2851, 36.8159),
      'phone': '+254 20 690 3000',
      'address': 'Dunga Road, South B, Nairobi',
      'services': ['Cardiology', 'Orthopedics', 'Maternity', 'ICU'],
      'open24h': true,
      'emergency': true,
    },
    {
      'name': 'MP Shah Hospital',
      'distance': '0.9 km',
      'rating': 4.4,
      'specialty': 'Multi-Specialty',
      'type': 'Hospital',
      'position': LatLng(-1.2891, 36.8239),
      'phone': '+254 20 429 9000',
      'address': 'Shivaji Road, Nairobi',
      'services': ['Internal Medicine', 'Surgery', 'Radiology', 'Laboratory'],
      'open24h': true,
      'emergency': true,
    },
    {
      'name': 'Nairobi Hospital',
      'distance': '1.5 km',
      'rating': 4.7,
      'specialty': 'Private Hospital',
      'type': 'Hospital',
      'position': LatLng(-1.2931, 36.8199),
      'phone': '+254 20 284 5000',
      'address': 'Argwings Kodhek Road, Nairobi',
      'services': ['Cardiology', 'Neurology', 'Oncology', 'Transplant'],
      'open24h': true,
      'emergency': true,
    },
    {
      'name': 'Family Health Options Kenya',
      'distance': '0.7 km',
      'rating': 4.2,
      'specialty': 'Reproductive Health',
      'type': 'Clinic',
      'position': LatLng(-1.2881, 36.8249),
      'phone': '+254 20 271 5290',
      'address': 'Wood Avenue, Nairobi',
      'services': ['Family Planning', 'STI Testing', 'Cervical Cancer Screening'],
      'open24h': false,
      'emergency': false,
    },
    {
      'name': 'Marie Stopes Kenya',
      'distance': '1.3 km',
      'rating': 4.1,
      'specialty': 'Reproductive Health',
      'type': 'Clinic',
      'position': LatLng(-1.2911, 36.8259),
      'phone': '+254 20 271 5290',
      'address': 'Muthithi Road, Westlands',
      'services': ['Family Planning', 'Safe Abortion', 'STI Treatment'],
      'open24h': false,
      'emergency': false,
    },
  ];

  List<Map<String, dynamic>> get filteredHospitals {
    if (_selectedFilter == 'All') return nearbyHospitals;
    return nearbyHospitals.where((hospital) {
      if (_selectedFilter == 'Hospitals') return hospital['type'] == 'Hospital';
      if (_selectedFilter == 'Clinics') return hospital['type'] == 'Clinic';
      if (_selectedFilter == 'Specialized') {
        return hospital['specialty'].toLowerCase().contains('gynecology') ||
               hospital['specialty'].toLowerCase().contains('obstetrics') ||
               hospital['specialty'].toLowerCase().contains('reproductive');
      }
      return true;
    }).toList();
  }

  @override
  void initState() {
    super.initState();
    _animationController = AnimationController(
      duration: const Duration(milliseconds: 800),
      vsync: this,
    );
    _fadeAnimation = Tween<double>(begin: 0.0, end: 1.0).animate(
      CurvedAnimation(parent: _animationController, curve: Curves.easeInOut),
    );
    _slideAnimation = Tween<Offset>(
      begin: const Offset(0, 0.3),
      end: Offset.zero,
    ).animate(CurvedAnimation(parent: _animationController, curve: Curves.easeOut));
    
    _animationController.forward();
    _getUserLocation();
  }

  @override
  void dispose() {
    _animationController.dispose();
    super.dispose();
  }

  Future<void> _getUserLocation() async {
    Location location = Location();
    bool _serviceEnabled;
    PermissionStatus _permissionGranted;
    LocationData _locationData;

    _serviceEnabled = await location.serviceEnabled();
    if (!_serviceEnabled) {
      _serviceEnabled = await location.requestService();
      if (!_serviceEnabled) {
        setState(() => _loading = false);
        return;
      }
    }

    _permissionGranted = await location.hasPermission();
    if (_permissionGranted == PermissionStatus.denied) {
      _permissionGranted = await location.requestPermission();
      if (_permissionGranted != PermissionStatus.granted) {
        setState(() => _loading = false);
        return;
      }
    }

    _locationData = await location.getLocation();
    setState(() {
      _userLocation = LatLng(_locationData.latitude ?? -1.2921, _locationData.longitude ?? 36.8219);
      _loading = false;
    });
  }

  void _showHospitalDetails(Map<String, dynamic> hospital) {
    final colors = ref.read(themeProvider) == ThemeMode.dark 
        ? AppColors.dark 
        : AppColors.light;

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (context) => Container(
        height: MediaQuery.of(context).size.height * 0.7,
        decoration: BoxDecoration(
          color: colors.card,
          borderRadius: const BorderRadius.vertical(top: Radius.circular(20)),
        ),
        child: Column(
          children: [
            // Handle bar
            Container(
              margin: const EdgeInsets.only(top: 8),
              width: 40,
              height: 4,
              decoration: BoxDecoration(
                color: colors.border,
                borderRadius: BorderRadius.circular(2),
              ),
            ),
            Expanded(
              child: SingleChildScrollView(
                padding: const EdgeInsets.all(20),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Container(
                          width: 60,
                          height: 60,
                          decoration: BoxDecoration(
                            color: colors.primary.withOpacity(0.1),
                            borderRadius: BorderRadius.circular(30),
                          ),
                          child: Icon(
                            hospital['type'] == 'Hospital' 
                                ? Icons.local_hospital 
                                : Icons.medical_services,
                            color: colors.primary,
                            size: 30,
                          ),
                        ),
                        const SizedBox(width: 16),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                hospital['name'],
                                style: TextStyle(
                                  fontSize: 20,
                                  fontWeight: FontWeight.bold,
                                  color: colors.text,
                                ),
                              ),
                              Text(
                                hospital['specialty'],
                                style: TextStyle(
                                  fontSize: 16,
                                  color: colors.secondaryText,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 20),
                    
                    // Rating and distance
                    Row(
                      children: [
                        Icon(Icons.star, color: Colors.amber, size: 20),
                        const SizedBox(width: 4),
                        Text(
                          hospital['rating'].toString(),
                          style: TextStyle(
                            fontSize: 16,
                            fontWeight: FontWeight.bold,
                            color: colors.text,
                          ),
                        ),
                        const SizedBox(width: 20),
                        Icon(Icons.location_on, color: colors.primary, size: 20),
                        const SizedBox(width: 4),
                        Text(
                          hospital['distance'],
                          style: TextStyle(
                            fontSize: 16,
                            color: colors.secondaryText,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 20),
                    
                    // Contact info
                    _buildInfoRow(Icons.phone, 'Phone', hospital['phone'], colors),
                    const SizedBox(height: 12),
                    _buildInfoRow(Icons.location_on, 'Address', hospital['address'], colors),
                    const SizedBox(height: 20),
                    
                    // Services
                    Text(
                      'Services',
                      style: TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.bold,
                        color: colors.text,
                      ),
                    ),
                    const SizedBox(height: 12),
                    Wrap(
                      spacing: 8,
                      runSpacing: 8,
                      children: hospital['services'].map<Widget>((service) {
                        return Container(
                          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                          decoration: BoxDecoration(
                            color: colors.primary.withOpacity(0.1),
                            borderRadius: BorderRadius.circular(20),
                            border: Border.all(color: colors.primary.withOpacity(0.3)),
                          ),
                          child: Text(
                            service,
                            style: TextStyle(
                              fontSize: 12,
                              color: colors.primary,
                              fontWeight: FontWeight.w500,
                            ),
                          ),
                        );
                      }).toList(),
                    ),
                    const SizedBox(height: 20),
                    
                    // Features
                    Row(
                      children: [
                        if (hospital['open24h'])
                          _buildFeatureChip('24/7 Open', Icons.access_time, Colors.green, colors),
                        const SizedBox(width: 8),
                        if (hospital['emergency'])
                          _buildFeatureChip('Emergency', Icons.emergency, Colors.red, colors),
                      ],
                    ),
                    const SizedBox(height: 30),
                    
                    // Action buttons
                    Row(
                      children: [
                        Expanded(
                          child: ElevatedButton.icon(
                            onPressed: () {
                              Navigator.pop(context);
                              ScaffoldMessenger.of(context).showSnackBar(
                                SnackBar(
                                  content: Text('Opening directions to ${hospital['name']}'),
                                  backgroundColor: colors.primary,
                                ),
                              );
                            },
                            icon: Icon(Icons.directions),
                            label: Text('Get Directions'),
                            style: ElevatedButton.styleFrom(
                              backgroundColor: colors.primary,
                              foregroundColor: Colors.white,
                              padding: const EdgeInsets.symmetric(vertical: 12),
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(12),
                              ),
                            ),
                          ),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: OutlinedButton.icon(
                            onPressed: () {
                              Navigator.pop(context);
                              ScaffoldMessenger.of(context).showSnackBar(
                                SnackBar(
                                  content: Text('Calling ${hospital['name']}'),
                                  backgroundColor: colors.primary,
                                ),
                              );
                            },
                            icon: Icon(Icons.call),
                            label: Text('Call'),
                            style: OutlinedButton.styleFrom(
                              foregroundColor: colors.primary,
                              side: BorderSide(color: colors.primary),
                              padding: const EdgeInsets.symmetric(vertical: 12),
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(12),
                              ),
                            ),
                          ),
                        ),
                      ],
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

  Widget _buildInfoRow(IconData icon, String label, String value, AppColors colors) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Icon(icon, color: colors.primary, size: 20),
        const SizedBox(width: 12),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                label,
                style: TextStyle(
                  fontSize: 14,
                  fontWeight: FontWeight.w500,
                  color: colors.text,
                ),
              ),
              Text(
                value,
                style: TextStyle(
                  fontSize: 14,
                  color: colors.secondaryText,
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildFeatureChip(String label, IconData icon, Color color, AppColors colors) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
      decoration: BoxDecoration(
        color: color.withOpacity(0.1),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: color.withOpacity(0.3)),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, color: color, size: 16),
          const SizedBox(width: 4),
          Text(
            label,
            style: TextStyle(
              fontSize: 12,
              color: color,
              fontWeight: FontWeight.w500,
            ),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final colors = ref.watch(themeProvider) == ThemeMode.dark 
        ? AppColors.dark 
        : AppColors.light;

    return Scaffold(
      backgroundColor: colors.scaffoldBackground,
      appBar: AppBar(
        title: Text(
          'Find Hospitals & Clinics',
          style: TextStyle(
            color: colors.text,
            fontWeight: FontWeight.bold,
          ),
        ),
        backgroundColor: colors.card,
        elevation: 0,
        leading: IconButton(
          icon: Icon(Icons.arrow_back, color: colors.text),
          onPressed: () => Navigator.pop(context),
        ),
        actions: [
          IconButton(
            icon: Icon(Icons.my_location, color: colors.primary),
            onPressed: _getUserLocation,
            tooltip: 'My Location',
          ),
        ],
      ),
      body: FadeTransition(
        opacity: _fadeAnimation,
        child: SlideTransition(
          position: _slideAnimation,
          child: Column(
            children: [
              // Filter chips
              Container(
                height: 60,
                padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                child: ListView.builder(
                  scrollDirection: Axis.horizontal,
                  itemCount: _filters.length,
                  itemBuilder: (context, index) {
                    final filter = _filters[index];
                    final isSelected = _selectedFilter == filter;
                    return Container(
                      margin: const EdgeInsets.only(right: 8),
                      child: FilterChip(
                        label: Text(filter),
                        selected: isSelected,
                        onSelected: (selected) {
                          setState(() {
                            _selectedFilter = filter;
                          });
                        },
                        backgroundColor: colors.inputFieldBg,
                        selectedColor: colors.primary.withOpacity(0.2),
                        checkmarkColor: colors.primary,
                        labelStyle: TextStyle(
                          color: isSelected ? colors.primary : colors.text,
                          fontWeight: isSelected ? FontWeight.bold : FontWeight.normal,
                        ),
                        side: BorderSide(
                          color: isSelected ? colors.primary : colors.border,
                        ),
                      ),
                    );
                  },
                ),
              ),
              
              // Map container
              Expanded(
                flex: 2,
                child: Container(
                  margin: const EdgeInsets.fromLTRB(16, 0, 16, 16),
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(20),
                    boxShadow: [
                      BoxShadow(
                        color: colors.border.withOpacity(0.1),
                        blurRadius: 10,
                        offset: const Offset(0, 4),
                      ),
                    ],
                  ),
                  child: ClipRRect(
                    borderRadius: BorderRadius.circular(20),
                    child: _loading
                        ? Container(
                            color: colors.card,
                            child: Center(
                              child: Column(
                                mainAxisAlignment: MainAxisAlignment.center,
                                children: [
                                  CircularProgressIndicator(
                                    valueColor: AlwaysStoppedAnimation<Color>(colors.primary),
                                  ),
                                  const SizedBox(height: 16),
                                  Text(
                                    'Loading map...',
                                    style: TextStyle(
                                      color: colors.text,
                                      fontSize: 16,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          )
                        : GoogleMap(
                            initialCameraPosition: CameraPosition(
                              target: _userLocation ?? const LatLng(-1.2921, 36.8219),
                              zoom: 14,
                            ),
                            markers: {
                              Marker(
                                markerId: const MarkerId('user'),
                                position: _userLocation ?? const LatLng(-1.2921, 36.8219),
                                infoWindow: const InfoWindow(title: 'You are here'),
                                icon: BitmapDescriptor.defaultMarkerWithHue(BitmapDescriptor.hueBlue),
                              ),
                              ...filteredHospitals.asMap().entries.map((entry) {
                                final hospital = entry.value;
                                return Marker(
                                  markerId: MarkerId('hospital${entry.key}'),
                                  position: hospital['position'],
                                  infoWindow: InfoWindow(
                                    title: hospital['name'],
                                    snippet: hospital['specialty'],
                                  ),
                                  icon: BitmapDescriptor.defaultMarkerWithHue(
                                    hospital['type'] == 'Hospital' 
                                        ? BitmapDescriptor.hueRed 
                                        : BitmapDescriptor.hueGreen
                                  ),
                                  onTap: () => _showHospitalDetails(hospital),
                                );
                              }).toSet(),
                            },
                            myLocationEnabled: true,
                            myLocationButtonEnabled: true,
                            mapType: MapType.normal,
                          ),
                  ),
                ),
              ),
              
              // Hospitals list
              Expanded(
                flex: 1,
                child: Container(
                  margin: const EdgeInsets.fromLTRB(16, 0, 16, 16),
                  decoration: BoxDecoration(
                    color: colors.card,
                    borderRadius: BorderRadius.circular(20),
                    boxShadow: [
                      BoxShadow(
                        color: colors.border.withOpacity(0.1),
                        blurRadius: 10,
                        offset: const Offset(0, 4),
                      ),
                    ],
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Padding(
                        padding: const EdgeInsets.all(20),
                        child: Row(
                          children: [
                            Icon(Icons.local_hospital, color: colors.primary),
                            const SizedBox(width: 8),
                            Text(
                              'Nearby Hospitals & Clinics (${filteredHospitals.length})',
                              style: TextStyle(
                                fontSize: 18,
                                fontWeight: FontWeight.bold,
                                color: colors.text,
                              ),
                            ),
                          ],
                        ),
                      ),
                      Expanded(
                        child: ListView.builder(
                          padding: const EdgeInsets.symmetric(horizontal: 20),
                          itemCount: filteredHospitals.length,
                          itemBuilder: (context, index) {
                            final hospital = filteredHospitals[index];
                            return Container(
                              margin: const EdgeInsets.only(bottom: 12),
                              padding: const EdgeInsets.all(16),
                              decoration: BoxDecoration(
                                color: colors.inputFieldBg,
                                borderRadius: BorderRadius.circular(12),
                                border: Border.all(
                                  color: colors.border,
                                  width: 1,
                                ),
                              ),
                              child: InkWell(
                                onTap: () => _showHospitalDetails(hospital),
                                child: Row(
                                  children: [
                                    Container(
                                      width: 50,
                                      height: 50,
                                      decoration: BoxDecoration(
                                        color: colors.primary.withOpacity(0.1),
                                        borderRadius: BorderRadius.circular(25),
                                      ),
                                      child: Icon(
                                        hospital['type'] == 'Hospital' 
                                            ? Icons.local_hospital 
                                            : Icons.medical_services,
                                        color: colors.primary,
                                        size: 24,
                                      ),
                                    ),
                                    const SizedBox(width: 16),
                                    Expanded(
                                      child: Column(
                                        crossAxisAlignment: CrossAxisAlignment.start,
                                        children: [
                                          Text(
                                            hospital['name'],
                                            style: TextStyle(
                                              fontSize: 16,
                                              fontWeight: FontWeight.bold,
                                              color: colors.text,
                                            ),
                                          ),
                                          const SizedBox(height: 4),
                                          Text(
                                            hospital['specialty'],
                                            style: TextStyle(
                                              fontSize: 14,
                                              color: colors.secondaryText,
                                            ),
                                          ),
                                          const SizedBox(height: 4),
                                          Row(
                                            children: [
                                              Icon(
                                                Icons.star,
                                                size: 16,
                                                color: Colors.amber,
                                              ),
                                              const SizedBox(width: 4),
                                              Text(
                                                hospital['rating'].toString(),
                                                style: TextStyle(
                                                  fontSize: 12,
                                                  color: colors.secondaryText,
                                                ),
                                              ),
                                              const SizedBox(width: 16),
                                              Icon(
                                                Icons.location_on,
                                                size: 16,
                                                color: colors.primary,
                                              ),
                                              const SizedBox(width: 4),
                                              Text(
                                                hospital['distance'],
                                                style: TextStyle(
                                                  fontSize: 12,
                                                  color: colors.secondaryText,
                                                ),
                                              ),
                                              if (hospital['open24h']) ...[
                                                const SizedBox(width: 16),
                                                Icon(
                                                  Icons.access_time,
                                                  size: 16,
                                                  color: Colors.green,
                                                ),
                                                const SizedBox(width: 4),
                                                Text(
                                                  '24/7',
                                                  style: TextStyle(
                                                    fontSize: 12,
                                                    color: Colors.green,
                                                    fontWeight: FontWeight.w500,
                                                  ),
                                                ),
                                              ],
                                            ],
                                          ),
                                        ],
                                      ),
                                    ),
                                    Icon(
                                      Icons.arrow_forward_ios,
                                      color: colors.secondaryText,
                                      size: 16,
                                    ),
                                  ],
                                ),
                              ),
                            );
                          },
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
} 