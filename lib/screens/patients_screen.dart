import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../plugins/theme/theme_provider.dart';
import '../plugins/theme/colors.dart';
import '../services/doctor_dashboard_service.dart';

class PatientsScreen extends ConsumerStatefulWidget {
  @override
  ConsumerState<PatientsScreen> createState() => _PatientsScreenState();
}

class _PatientsScreenState extends ConsumerState<PatientsScreen>
    with TickerProviderStateMixin {
  late AnimationController _animationController;
  late Animation<double> _fadeAnimation;
  late Animation<Offset> _slideAnimation;
  
  final TextEditingController _searchController = TextEditingController();
  final ScrollController _scrollController = ScrollController();
  
  int _currentPage = 1;
  int _totalPages = 1;
  bool _isLoading = false;
  String _searchQuery = '';
  String _searchType = 'id'; // 'id' or 'region'
  
  List<Patient> _patients = [];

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
    _loadPatients();
  }

  @override
  void dispose() {
    _animationController.dispose();
    _searchController.dispose();
    _scrollController.dispose();
    super.dispose();
  }

  Future<void> _loadPatients() async {
    if (_isLoading) return;
    
    setState(() {
      _isLoading = true;
    });

    try {
      final result = await ref.read(doctorDashboardServiceProvider).getPatients(
        page: _currentPage,
        limit: 10,
      );

      if (result['success']) {
        setState(() {
          _patients = result['patients'] ?? [];
          _totalPages = (result['total'] / 10).ceil();
          _isLoading = false;
        });
      } else {
        setState(() {
          _isLoading = false;
        });
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(result['message'] ?? 'Failed to load patients'),
            backgroundColor: Colors.red,
          ),
        );
      }
    } catch (e) {
      setState(() {
        _isLoading = false;
      });
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Error loading patients: $e'),
          backgroundColor: Colors.red,
        ),
      );
    }
  }

  Future<void> _searchPatients() async {
    if (_searchQuery.isEmpty) {
      _loadPatients();
      return;
    }

    setState(() {
      _isLoading = true;
    });

    try {
      final result = await ref.read(doctorDashboardServiceProvider).searchPatients(
        query: _searchQuery,
        type: _searchType,
      );

      if (result['success']) {
        setState(() {
          _patients = result['patients'] ?? [];
          _isLoading = false;
        });
      } else {
        setState(() {
          _isLoading = false;
        });
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(result['message'] ?? 'Failed to search patients'),
            backgroundColor: Colors.red,
          ),
        );
      }
    } catch (e) {
      setState(() {
        _isLoading = false;
      });
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Error searching patients: $e'),
          backgroundColor: Colors.red,
        ),
      );
    }
  }

  void _onPatientTap(Patient patient) {
    Navigator.pushNamed(
      context,
      '/patient-details',
      arguments: patient,
    );
  }

  void _showAddPatientDialog() {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (context) => AddPatientDialog(
        onPatientAdded: () {
          _loadPatients(); // Refresh the list
        },
      ),
    );
  }

  void _showUploadDialog() {
    showDialog(
      context: context,
      builder: (context) => UploadExcelDialog(
        onUploadComplete: () {
          _loadPatients(); // Refresh the list
        },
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
          'Patients',
          style: TextStyle(
            color: colors.text,
            fontWeight: FontWeight.bold,
          ),
        ),
        backgroundColor: colors.card,
        elevation: 0,
        automaticallyImplyLeading: true,
        leading: IconButton(
          icon: Icon(Icons.arrow_back, color: colors.text),
          onPressed: () => Navigator.pop(context),
        ),
        actions: [
          IconButton(
            icon: Icon(Icons.person_add, color: colors.primary),
            onPressed: _showAddPatientDialog,
            tooltip: 'Add Patient',
          ),
          IconButton(
            icon: Icon(Icons.upload_file, color: colors.primary),
            onPressed: _showUploadDialog,
            tooltip: 'Upload Excel File',
          ),
        ],
      ),
      floatingActionButton: null,
      body: FadeTransition(
        opacity: _fadeAnimation,
        child: SlideTransition(
          position: _slideAnimation,
          child: Container(
            decoration: BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.topCenter,
                end: Alignment.bottomCenter,
                colors: [
                  colors.primary.withOpacity(0.1),
                  colors.scaffoldBackground,
                ],
              ),
            ),
            child: Column(
              children: [
                // Search section
                Container(
                  padding: const EdgeInsets.all(16),
                  child: Column(
                    children: [
                      // Search bar
                      Container(
                        decoration: BoxDecoration(
                          color: colors.card,
                          borderRadius: BorderRadius.circular(16),
                          boxShadow: [
                            BoxShadow(
                              color: colors.border.withOpacity(0.1),
                              blurRadius: 10,
                              offset: const Offset(0, 4),
                            ),
                          ],
                        ),
                        child: TextField(
                          controller: _searchController,
                          style: TextStyle(
                            color: colors.text,
                            fontSize: 16,
                            fontWeight: FontWeight.w500,
                          ),
                          decoration: InputDecoration(
                            hintText: 'Search patients by name, ID, or region...',
                            hintStyle: TextStyle(
                              color: colors.secondaryText.withOpacity(0.7),
                              fontSize: 14,
                              fontWeight: FontWeight.w400,
                            ),
                            prefixIcon: Icon(Icons.search, color: colors.primary),
                            suffixIcon: _searchController.text.isNotEmpty
                                ? IconButton(
                                    icon: Icon(Icons.clear, color: colors.secondaryText),
                                    onPressed: () {
                                      _searchController.clear();
                                      _searchQuery = '';
                                      _loadPatients();
                                    },
                                  )
                                : null,
                            border: OutlineInputBorder(
                              borderRadius: BorderRadius.circular(16),
                              borderSide: BorderSide(color: colors.border, width: 1.5),
                            ),
                            focusedBorder: OutlineInputBorder(
                              borderRadius: BorderRadius.circular(16),
                              borderSide: BorderSide(color: colors.primary, width: 2),
                            ),
                            enabledBorder: OutlineInputBorder(
                              borderRadius: BorderRadius.circular(16),
                              borderSide: BorderSide(color: colors.border, width: 1.5),
                            ),
                            filled: true,
                            fillColor: colors.card,
                            contentPadding: const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
                          ),
                          onChanged: (value) {
                            setState(() {});
                            if (value.isEmpty) {
                              _searchQuery = '';
                              _loadPatients();
                            }
                          },
                          onSubmitted: (value) {
                            _searchQuery = value;
                            _searchPatients();
                          },
                        ),
                      ),
                      
                      const SizedBox(height: 12),
                      
                      // Search type selector
                      Container(
                        padding: const EdgeInsets.all(4),
                        decoration: BoxDecoration(
                          color: colors.card,
                          borderRadius: BorderRadius.circular(12),
                          boxShadow: [
                            BoxShadow(
                              color: colors.border.withOpacity(0.1),
                              blurRadius: 8,
                              offset: const Offset(0, 2),
                            ),
                          ],
                        ),
                        child: Row(
                          children: [
                            Expanded(
                              child: GestureDetector(
                                onTap: () {
                                  setState(() {
                                    _searchType = 'name';
                                  });
                                },
                                child: Container(
                                  padding: const EdgeInsets.symmetric(vertical: 10, horizontal: 16),
                                  decoration: BoxDecoration(
                                    color: _searchType == 'name' ? colors.primary : Colors.transparent,
                                    borderRadius: BorderRadius.circular(8),
                                  ),
                                  child: Text(
                                    'Name',
                                    textAlign: TextAlign.center,
                                    style: TextStyle(
                                      color: _searchType == 'name' ? Colors.white : colors.text,
                                      fontWeight: FontWeight.w600,
                                      fontSize: 14,
                                    ),
                                  ),
                                ),
                              ),
                            ),
                            Expanded(
                              child: GestureDetector(
                                onTap: () {
                                  setState(() {
                                    _searchType = 'id';
                                  });
                                },
                                child: Container(
                                  padding: const EdgeInsets.symmetric(vertical: 10, horizontal: 16),
                                  decoration: BoxDecoration(
                                    color: _searchType == 'id' ? colors.primary : Colors.transparent,
                                    borderRadius: BorderRadius.circular(8),
                                  ),
                                  child: Text(
                                    'ID',
                                    textAlign: TextAlign.center,
                                    style: TextStyle(
                                      color: _searchType == 'id' ? Colors.white : colors.text,
                                      fontWeight: FontWeight.w600,
                                      fontSize: 14,
                                    ),
                                  ),
                                ),
                              ),
                            ),
                            Expanded(
                              child: GestureDetector(
                                onTap: () {
                                  setState(() {
                                    _searchType = 'region';
                                  });
                                },
                                child: Container(
                                  padding: const EdgeInsets.symmetric(vertical: 10, horizontal: 16),
                                  decoration: BoxDecoration(
                                    color: _searchType == 'region' ? colors.primary : Colors.transparent,
                                    borderRadius: BorderRadius.circular(8),
                                  ),
                                  child: Text(
                                    'Region',
                                    textAlign: TextAlign.center,
                                    style: TextStyle(
                                      color: _searchType == 'region' ? Colors.white : colors.text,
                                      fontWeight: FontWeight.w600,
                                      fontSize: 14,
                                    ),
                                  ),
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
                
                // Patients list
                Expanded(
                  child: _isLoading
                      ? Center(
                          child: Column(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              CircularProgressIndicator(
                                valueColor: AlwaysStoppedAnimation<Color>(colors.primary),
                                strokeWidth: 3,
                              ),
                              const SizedBox(height: 20),
                              Text(
                                'Loading patients...',
                                style: TextStyle(
                                  color: colors.text,
                                  fontSize: 18,
                                  fontWeight: FontWeight.w600,
                                ),
                              ),
                              const SizedBox(height: 8),
                              Text(
                                'Please wait while we fetch your patient data',
                                style: TextStyle(
                                  color: colors.secondaryText,
                                  fontSize: 14,
                                  fontWeight: FontWeight.w400,
                                ),
                                textAlign: TextAlign.center,
                              ),
                            ],
                          ),
                        )
                      : _patients.isEmpty
                          ? Center(
                              child: Column(
                                mainAxisAlignment: MainAxisAlignment.center,
                                children: [
                                  Icon(
                                    Icons.people_outline,
                                    size: 80,
                                    color: colors.primary.withOpacity(0.6),
                                  ),
                                  const SizedBox(height: 24),
                                  Text(
                                    _searchQuery.isNotEmpty
                                        ? 'No patients found for "${_searchQuery}"'
                                        : 'No patients found',
                                    style: TextStyle(
                                      color: colors.text,
                                      fontSize: 20,
                                      fontWeight: FontWeight.w600,
                                    ),
                                    textAlign: TextAlign.center,
                                  ),
                                  const SizedBox(height: 12),
                                  Text(
                                    _searchQuery.isNotEmpty
                                        ? 'Try adjusting your search criteria or check spelling'
                                        : 'Add your first patient to get started with risk assessment',
                                    style: TextStyle(
                                      color: colors.secondaryText,
                                      fontSize: 16,
                                      fontWeight: FontWeight.w400,
                                    ),
                                    textAlign: TextAlign.center,
                                  ),
                                  if (_searchQuery.isEmpty) ...[
                                    const SizedBox(height: 24),
                                    ElevatedButton.icon(
                                      onPressed: _showAddPatientDialog,
                                      icon: Icon(Icons.person_add),
                                      label: Text('Add First Patient'),
                                      style: ElevatedButton.styleFrom(
                                        backgroundColor: colors.primary,
                                        foregroundColor: Colors.white,
                                        padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 12),
                                        shape: RoundedRectangleBorder(
                                          borderRadius: BorderRadius.circular(12),
                                        ),
                                      ),
                                    ),
                                  ],
                                ],
                              ),
                            )
                          : RefreshIndicator(
                              onRefresh: _loadPatients,
                              color: colors.primary,
                              child: ListView.builder(
                                padding: const EdgeInsets.all(16),
                                itemCount: _patients.length,
                                itemBuilder: (context, index) {
                                  final patient = _patients[index];
                                  return Container(
                                    margin: const EdgeInsets.only(bottom: 12),
                                    decoration: BoxDecoration(
                                      color: colors.card,
                                      borderRadius: BorderRadius.circular(16),
                                      boxShadow: [
                                        BoxShadow(
                                          color: colors.border.withOpacity(0.1),
                                          blurRadius: 8,
                                          offset: const Offset(0, 2),
                                        ),
                                      ],
                                    ),
                                    child: Material(
                                      color: Colors.transparent,
                                      child: InkWell(
                                        borderRadius: BorderRadius.circular(16),
                                        onTap: () => _onPatientTap(patient),
                                        child: Padding(
                                          padding: const EdgeInsets.all(16),
                                          child: Row(
                                            children: [
                                              // Patient avatar
                                              Container(
                                                width: 50,
                                                height: 50,
                                                decoration: BoxDecoration(
                                                  color: colors.primary.withOpacity(0.1),
                                                  borderRadius: BorderRadius.circular(25),
                                                ),
                                                child: Icon(
                                                  Icons.person,
                                                  color: colors.primary,
                                                  size: 24,
                                                ),
                                              ),
                                              
                                              const SizedBox(width: 16),
                                              
                                              // Patient info
                                              Expanded(
                                                child: Column(
                                                  crossAxisAlignment: CrossAxisAlignment.start,
                                                  children: [
                                                    Text(
                                                      patient.name,
                                                      style: TextStyle(
                                                        fontSize: 16,
                                                        fontWeight: FontWeight.bold,
                                                        color: colors.text,
                                                      ),
                                                    ),
                                                    const SizedBox(height: 4),
                                                    Row(
                                                      children: [
                                                        Icon(
                                                          Icons.calendar_today,
                                                          size: 14,
                                                          color: colors.secondaryText,
                                                        ),
                                                        const SizedBox(width: 4),
                                                        Text(
                                                          '${patient.age} years',
                                                          style: TextStyle(
                                                            fontSize: 14,
                                                            color: colors.secondaryText,
                                                          ),
                                                        ),
                                                        const SizedBox(width: 16),
                                                        Icon(
                                                          Icons.location_on,
                                                          size: 14,
                                                          color: colors.secondaryText,
                                                        ),
                                                        const SizedBox(width: 4),
                                                        Text(
                                                          patient.region,
                                                          style: TextStyle(
                                                            fontSize: 14,
                                                            color: colors.secondaryText,
                                                          ),
                                                        ),
                                                      ],
                                                    ),
                                                    if (patient.cystSize != null) ...[
                                                      const SizedBox(height: 4),
                                                      Row(
                                                        children: [
                                                          Icon(
                                                            Icons.straighten,
                                                            size: 14,
                                                            color: colors.secondaryText,
                                                          ),
                                                          const SizedBox(width: 4),
                                                          Text(
                                                            'Cyst: ${patient.cystSize}cm',
                                                            style: TextStyle(
                                                              fontSize: 14,
                                                              color: colors.secondaryText,
                                                            ),
                                                          ),
                                                        ],
                                                      ),
                                                    ],
                                                  ],
                                                ),
                                              ),
                                              
                                              // Risk level indicator
                                              if (patient.riskLevel.isNotEmpty && patient.riskLevel != 'Unknown') ...[
                                                Container(
                                                  padding: const EdgeInsets.symmetric(
                                                    horizontal: 8,
                                                    vertical: 4,
                                                  ),
                                                  decoration: BoxDecoration(
                                                    color: _getRiskColor(patient.riskLevel).withOpacity(0.1),
                                                    borderRadius: BorderRadius.circular(8),
                                                    border: Border.all(
                                                      color: _getRiskColor(patient.riskLevel),
                                                    ),
                                                  ),
                                                  child: Text(
                                                    patient.riskLevel,
                                                    style: TextStyle(
                                                      fontSize: 12,
                                                      fontWeight: FontWeight.bold,
                                                      color: _getRiskColor(patient.riskLevel),
                                                    ),
                                                  ),
                                                ),
                                              ],
                                              
                                              const SizedBox(width: 8),
                                              
                                              // Arrow icon
                                              Icon(
                                                Icons.arrow_forward_ios,
                                                size: 16,
                                                color: colors.secondaryText,
                                              ),
                                            ],
                                          ),
                                        ),
                                      ),
                                    ),
                                  );
                                },
                              ),
                            ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Color _getRiskColor(String riskLevel) {
    switch (riskLevel.toLowerCase()) {
      case 'low':
        return Colors.green;
      case 'medium':
        return Colors.orange;
      case 'high':
        return Colors.red;
      default:
        return Colors.grey;
    }
  }
}

// Add Patient Dialog
class AddPatientDialog extends ConsumerStatefulWidget {
  final VoidCallback onPatientAdded;

  const AddPatientDialog({
    Key? key,
    required this.onPatientAdded,
  }) : super(key: key);

  @override
  ConsumerState<AddPatientDialog> createState() => _AddPatientDialogState();
}

class _AddPatientDialogState extends ConsumerState<AddPatientDialog> {
  final _formKey = GlobalKey<FormState>();
  final _nameController = TextEditingController();
  final _ageController = TextEditingController();
  final _regionController = TextEditingController();
  final _cystSizeController = TextEditingController();
  final _ca125Controller = TextEditingController();
  final _symptomsController = TextEditingController();
  
  String _menopauseStage = 'Pre-menopausal';
  String _ultrasoundFeatures = 'Simple cyst';
  bool _isLoading = false;

  @override
  void dispose() {
    _nameController.dispose();
    _ageController.dispose();
    _regionController.dispose();
    _cystSizeController.dispose();
    _ca125Controller.dispose();
    _symptomsController.dispose();
    super.dispose();
  }

  Future<void> _addPatient() async {
    if (!_formKey.currentState!.validate()) {
      return;
    }

    setState(() {
      _isLoading = true;
    });

    try {
      // First, create the patient data for prediction
      final patientData = {
        'Age': int.parse(_ageController.text),
        'Menopause Stage': _menopauseStage,
        'SI Cyst Size cm': double.parse(_cystSizeController.text),
        'Cyst Growth': 0.0, // Default value
        'fca 125 Level': int.parse(_ca125Controller.text),
        'Ultrasound Fe': _ultrasoundFeatures,
        'Reported Sym': _symptomsController.text,
      };

      // Send to backend for prediction and patient creation
      final result = await ref.read(doctorDashboardServiceProvider).createRiskAssessment(patientData);

      if (result['success']) {
        // Create patient record with prediction results
        final patientRecord = {
          'name': _nameController.text,
          'age': int.parse(_ageController.text),
          'region': _regionController.text,
          'cyst_size': double.parse(_cystSizeController.text),
          'ca125_level': int.parse(_ca125Controller.text),
          'symptoms': _symptomsController.text,
          'menopause_stage': _menopauseStage,
          'ultrasound_features': _ultrasoundFeatures,
          'risk_assessment': result['risk_assessment'],
        };

        // Here you would typically save the patient to your database
        // For now, we'll just show success and close the dialog
        
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Patient added successfully with risk assessment'),
            backgroundColor: Colors.green,
          ),
        );
        
        Navigator.pop(context);
        widget.onPatientAdded();
      } else {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(result['message'] ?? 'Failed to add patient'),
            backgroundColor: Colors.red,
          ),
        );
      }
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Error: $e'),
          backgroundColor: Colors.red,
        ),
      );
    } finally {
      setState(() {
        _isLoading = false;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final colors = ref.watch(themeProvider) == ThemeMode.dark 
        ? AppColors.dark 
        : AppColors.light;

    return Container(
      height: MediaQuery.of(context).size.height * 0.9,
      decoration: BoxDecoration(
        color: colors.scaffoldBackground,
        borderRadius: const BorderRadius.vertical(top: Radius.circular(20)),
      ),
      child: Column(
        children: [
          // Handle bar
          Container(
            margin: const EdgeInsets.only(top: 12),
            width: 40,
            height: 4,
            decoration: BoxDecoration(
              color: colors.border,
              borderRadius: BorderRadius.circular(2),
            ),
          ),
          
          // Header
          Padding(
            padding: const EdgeInsets.all(20),
            child: Row(
              children: [
                Icon(Icons.person_add, color: colors.primary, size: 24),
                const SizedBox(width: 12),
                Text(
                  'Add New Patient',
                  style: TextStyle(
                    fontSize: 20,
                    fontWeight: FontWeight.bold,
                    color: colors.text,
                  ),
                ),
                const Spacer(),
                IconButton(
                  onPressed: () => Navigator.pop(context),
                  icon: Icon(Icons.close, color: colors.secondaryText),
                ),
              ],
            ),
          ),
          
          // Form
          Expanded(
            child: SingleChildScrollView(
              padding: const EdgeInsets.symmetric(horizontal: 20),
              child: Form(
                key: _formKey,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Basic Information',
                      style: TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.bold,
                        color: colors.text,
                      ),
                    ),
                    const SizedBox(height: 16),
                    
                    // Name
                    TextFormField(
                      controller: _nameController,
                      style: TextStyle(
                        color: colors.text,
                        fontSize: 16,
                        fontWeight: FontWeight.w500,
                      ),
                      decoration: InputDecoration(
                        labelText: 'Full Name',
                        labelStyle: TextStyle(
                          color: colors.secondaryText,
                          fontWeight: FontWeight.w500,
                        ),
                        prefixIcon: Icon(Icons.person, color: colors.primary),
                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(12),
                          borderSide: BorderSide(color: colors.border, width: 1.5),
                        ),
                        focusedBorder: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(12),
                          borderSide: BorderSide(color: colors.primary, width: 2),
                        ),
                        enabledBorder: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(12),
                          borderSide: BorderSide(color: colors.border, width: 1.5),
                        ),
                        filled: true,
                        fillColor: colors.card,
                        contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 16),
                      ),
                      validator: (value) {
                        if (value == null || value.isEmpty) {
                          return 'Please enter patient name';
                        }
                        return null;
                      },
                    ),
                    const SizedBox(height: 16),
                    
                    // Age
                    TextFormField(
                      controller: _ageController,
                      style: TextStyle(
                        color: colors.text,
                        fontSize: 16,
                        fontWeight: FontWeight.w500,
                      ),
                      decoration: InputDecoration(
                        labelText: 'Age',
                        labelStyle: TextStyle(
                          color: colors.secondaryText,
                          fontWeight: FontWeight.w500,
                        ),
                        prefixIcon: Icon(Icons.calendar_today, color: colors.primary),
                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(12),
                          borderSide: BorderSide(color: colors.border, width: 1.5),
                        ),
                        focusedBorder: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(12),
                          borderSide: BorderSide(color: colors.primary, width: 2),
                        ),
                        enabledBorder: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(12),
                          borderSide: BorderSide(color: colors.border, width: 1.5),
                        ),
                        filled: true,
                        fillColor: colors.card,
                        contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 16),
                      ),
                      keyboardType: TextInputType.number,
                      validator: (value) {
                        if (value == null || value.isEmpty) {
                          return 'Please enter age';
                        }
                        if (int.tryParse(value) == null) {
                          return 'Please enter a valid age';
                        }
                        return null;
                      },
                    ),
                    const SizedBox(height: 16),
                    
                    // Region
                    TextFormField(
                      controller: _regionController,
                      style: TextStyle(
                        color: colors.text,
                        fontSize: 16,
                        fontWeight: FontWeight.w500,
                      ),
                      decoration: InputDecoration(
                        labelText: 'Region',
                        labelStyle: TextStyle(
                          color: colors.secondaryText,
                          fontWeight: FontWeight.w500,
                        ),
                        prefixIcon: Icon(Icons.location_on, color: colors.primary),
                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(12),
                          borderSide: BorderSide(color: colors.border, width: 1.5),
                        ),
                        focusedBorder: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(12),
                          borderSide: BorderSide(color: colors.primary, width: 2),
                        ),
                        enabledBorder: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(12),
                          borderSide: BorderSide(color: colors.border, width: 1.5),
                        ),
                        filled: true,
                        fillColor: colors.card,
                        contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 16),
                      ),
                      validator: (value) {
                        if (value == null || value.isEmpty) {
                          return 'Please enter region';
                        }
                        return null;
                      },
                    ),
                    const SizedBox(height: 24),
                    
                    Text(
                      'Medical Information',
                      style: TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.bold,
                        color: colors.text,
                      ),
                    ),
                    const SizedBox(height: 16),
                    
                    // Cyst Size
                    TextFormField(
                      controller: _cystSizeController,
                      style: TextStyle(
                        color: colors.text,
                        fontSize: 16,
                        fontWeight: FontWeight.w500,
                      ),
                      decoration: InputDecoration(
                        labelText: 'Cyst Size (cm)',
                        labelStyle: TextStyle(
                          color: colors.secondaryText,
                          fontWeight: FontWeight.w500,
                        ),
                        prefixIcon: Icon(Icons.straighten, color: colors.primary),
                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(12),
                          borderSide: BorderSide(color: colors.border, width: 1.5),
                        ),
                        focusedBorder: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(12),
                          borderSide: BorderSide(color: colors.primary, width: 2),
                        ),
                        enabledBorder: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(12),
                          borderSide: BorderSide(color: colors.border, width: 1.5),
                        ),
                        filled: true,
                        fillColor: colors.card,
                        contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 16),
                      ),
                      keyboardType: TextInputType.number,
                      validator: (value) {
                        if (value == null || value.isEmpty) {
                          return 'Please enter cyst size';
                        }
                        if (double.tryParse(value) == null) {
                          return 'Please enter a valid size';
                        }
                        return null;
                      },
                    ),
                    const SizedBox(height: 16),
                    
                    // CA-125 Level
                    TextFormField(
                      controller: _ca125Controller,
                      style: TextStyle(
                        color: colors.text,
                        fontSize: 16,
                        fontWeight: FontWeight.w500,
                      ),
                      decoration: InputDecoration(
                        labelText: 'CA-125 Level (U/mL)',
                        labelStyle: TextStyle(
                          color: colors.secondaryText,
                          fontWeight: FontWeight.w500,
                        ),
                        prefixIcon: Icon(Icons.science, color: colors.primary),
                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(12),
                          borderSide: BorderSide(color: colors.border, width: 1.5),
                        ),
                        focusedBorder: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(12),
                          borderSide: BorderSide(color: colors.primary, width: 2),
                        ),
                        enabledBorder: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(12),
                          borderSide: BorderSide(color: colors.border, width: 1.5),
                        ),
                        filled: true,
                        fillColor: colors.card,
                        contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 16),
                      ),
                      keyboardType: TextInputType.number,
                      validator: (value) {
                        if (value == null || value.isEmpty) {
                          return 'Please enter CA-125 level';
                        }
                        if (int.tryParse(value) == null) {
                          return 'Please enter a valid level';
                        }
                        return null;
                      },
                    ),
                    const SizedBox(height: 16),
                    
                    // Menopause Stage
                    DropdownButtonFormField<String>(
                      value: _menopauseStage,
                      style: TextStyle(
                        color: colors.text,
                        fontSize: 16,
                        fontWeight: FontWeight.w500,
                      ),
                      decoration: InputDecoration(
                        labelText: 'Menopause Stage',
                        labelStyle: TextStyle(
                          color: colors.secondaryText,
                          fontWeight: FontWeight.w500,
                        ),
                        prefixIcon: Icon(Icons.woman, color: colors.primary),
                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(12),
                          borderSide: BorderSide(color: colors.border, width: 1.5),
                        ),
                        focusedBorder: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(12),
                          borderSide: BorderSide(color: colors.primary, width: 2),
                        ),
                        enabledBorder: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(12),
                          borderSide: BorderSide(color: colors.border, width: 1.5),
                        ),
                        filled: true,
                        fillColor: colors.card,
                        contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 16),
                      ),
                      items: [
                        'Pre-menopausal',
                        'Peri-menopausal',
                        'Post-menopausal',
                      ].map((String value) {
                        return DropdownMenuItem<String>(
                          value: value,
                          child: Text(
                            value,
                            style: TextStyle(
                              color: colors.text,
                              fontWeight: FontWeight.w500,
                            ),
                          ),
                        );
                      }).toList(),
                      onChanged: (String? newValue) {
                        setState(() {
                          _menopauseStage = newValue!;
                        });
                      },
                    ),
                    const SizedBox(height: 16),
                    
                    // Ultrasound Features
                    DropdownButtonFormField<String>(
                      value: _ultrasoundFeatures,
                      style: TextStyle(
                        color: colors.text,
                        fontSize: 16,
                        fontWeight: FontWeight.w500,
                      ),
                      decoration: InputDecoration(
                        labelText: 'Ultrasound Features',
                        labelStyle: TextStyle(
                          color: colors.secondaryText,
                          fontWeight: FontWeight.w500,
                        ),
                        prefixIcon: Icon(Icons.medical_services, color: colors.primary),
                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(12),
                          borderSide: BorderSide(color: colors.border, width: 1.5),
                        ),
                        focusedBorder: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(12),
                          borderSide: BorderSide(color: colors.primary, width: 2),
                        ),
                        enabledBorder: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(12),
                          borderSide: BorderSide(color: colors.border, width: 1.5),
                        ),
                        filled: true,
                        fillColor: colors.card,
                        contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 16),
                      ),
                      items: [
                        'Simple cyst',
                        'Complex cyst',
                        'Solid mass',
                        'Hemorrhagic cyst',
                        'Septated cyst',
                      ].map((String value) {
                        return DropdownMenuItem<String>(
                          value: value,
                          child: Text(
                            value,
                            style: TextStyle(
                              color: colors.text,
                              fontWeight: FontWeight.w500,
                            ),
                          ),
                        );
                      }).toList(),
                      onChanged: (String? newValue) {
                        setState(() {
                          _ultrasoundFeatures = newValue!;
                        });
                      },
                    ),
                    const SizedBox(height: 16),
                    
                    // Symptoms
                    TextFormField(
                      controller: _symptomsController,
                      style: TextStyle(
                        color: colors.text,
                        fontSize: 16,
                        fontWeight: FontWeight.w500,
                      ),
                      decoration: InputDecoration(
                        labelText: 'Symptoms',
                        labelStyle: TextStyle(
                          color: colors.secondaryText,
                          fontWeight: FontWeight.w500,
                        ),
                        hintText: 'e.g., Pelvic pain, bloating, irregular periods',
                        hintStyle: TextStyle(
                          color: colors.secondaryText.withOpacity(0.7),
                          fontSize: 14,
                        ),
                        prefixIcon: Icon(Icons.healing, color: colors.primary),
                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(12),
                          borderSide: BorderSide(color: colors.border, width: 1.5),
                        ),
                        focusedBorder: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(12),
                          borderSide: BorderSide(color: colors.primary, width: 2),
                        ),
                        enabledBorder: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(12),
                          borderSide: BorderSide(color: colors.border, width: 1.5),
                        ),
                        filled: true,
                        fillColor: colors.card,
                        contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 16),
                      ),
                      maxLines: 3,
                      validator: (value) {
                        if (value == null || value.isEmpty) {
                          return 'Please enter symptoms';
                        }
                        return null;
                      },
                    ),
                    const SizedBox(height: 32),
                    
                    // Submit Button
                    SizedBox(
                      width: double.infinity,
                      child: ElevatedButton(
                        onPressed: _isLoading ? null : _addPatient,
                        style: ElevatedButton.styleFrom(
                          backgroundColor: colors.primary,
                          padding: const EdgeInsets.symmetric(vertical: 16),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(12),
                          ),
                        ),
                        child: _isLoading
                            ? SizedBox(
                                height: 20,
                                width: 20,
                                child: CircularProgressIndicator(
                                  strokeWidth: 2,
                                  valueColor: AlwaysStoppedAnimation<Color>(Colors.white),
                                ),
                              )
                            : Text(
                                'Add Patient & Assess Risk',
                                style: TextStyle(
                                  color: Colors.white,
                                  fontSize: 16,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                      ),
                    ),
                    const SizedBox(height: 20),
                  ],
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

// Upload Excel Dialog
class UploadExcelDialog extends ConsumerStatefulWidget {
  final VoidCallback onUploadComplete;

  const UploadExcelDialog({
    Key? key,
    required this.onUploadComplete,
  }) : super(key: key);

  @override
  ConsumerState<UploadExcelDialog> createState() => _UploadExcelDialogState();
}

class _UploadExcelDialogState extends ConsumerState<UploadExcelDialog> {
  bool _isUploading = false;

  Future<void> _uploadExcelFile() async {
    setState(() {
      _isUploading = true;
    });

    try {
      // Simulate file upload - in real implementation, you would use file_picker
      // and send the file to your backend
      await Future.delayed(Duration(seconds: 2));
      
      // Mock successful upload
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Excel file uploaded successfully!'),
          backgroundColor: Colors.green,
        ),
      );
      
      Navigator.pop(context);
      widget.onUploadComplete();
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Upload failed: $e'),
          backgroundColor: Colors.red,
        ),
      );
    } finally {
      setState(() {
        _isUploading = false;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final colors = ref.watch(themeProvider) == ThemeMode.dark 
        ? AppColors.dark 
        : AppColors.light;

    return AlertDialog(
      title: Row(
        children: [
          Icon(Icons.upload_file, color: colors.primary),
          const SizedBox(width: 12),
          Text(
            'Upload Excel File',
            style: TextStyle(
              color: colors.text,
              fontWeight: FontWeight.bold,
            ),
          ),
        ],
      ),
      content: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Upload patient data from Excel file',
            style: TextStyle(
              color: colors.text,
              fontSize: 16,
            ),
          ),
          const SizedBox(height: 16),
          
          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: colors.primary.withOpacity(0.1),
              borderRadius: BorderRadius.circular(12),
              border: Border.all(color: colors.primary.withOpacity(0.3)),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Excel File Requirements:',
                  style: TextStyle(
                    color: colors.primary,
                    fontWeight: FontWeight.bold,
                    fontSize: 14,
                  ),
                ),
                const SizedBox(height: 8),
                Text(
                  '• File format: .xlsx\n'
                  '• Columns: Name, Age, Region, Cyst Size, CA-125 Level, Symptoms\n'
                  '• Maximum 1000 patients per file\n'
                  '• File size: < 10MB',
                  style: TextStyle(
                    color: colors.secondaryText,
                    fontSize: 12,
                  ),
                ),
              ],
            ),
          ),
          
          const SizedBox(height: 16),
          
          Text(
            'Note: The system will automatically assess risk for each patient based on the uploaded data.',
            style: TextStyle(
              color: colors.secondaryText,
              fontSize: 12,
              fontStyle: FontStyle.italic,
            ),
          ),
        ],
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context),
          child: Text(
            'Cancel',
            style: TextStyle(color: colors.secondaryText),
          ),
        ),
        ElevatedButton(
          onPressed: _isUploading ? null : _uploadExcelFile,
          style: ElevatedButton.styleFrom(
            backgroundColor: colors.primary,
            foregroundColor: Colors.white,
          ),
          child: _isUploading
              ? SizedBox(
                  height: 16,
                  width: 16,
                  child: CircularProgressIndicator(
                    strokeWidth: 2,
                    valueColor: AlwaysStoppedAnimation<Color>(Colors.white),
                  ),
                )
              : Text('Upload File'),
        ),
      ],
    );
  }
} 