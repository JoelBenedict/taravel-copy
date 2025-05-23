import 'dart:convert';

import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:intl/intl.dart';
import 'package:provider/provider.dart';
import 'package:qr_code_scanner_plus/qr_code_scanner_plus.dart';
import 'package:travel_planning_app/models/travel_plan_model.dart';
import 'package:travel_planning_app/providers/travel_plan_provider.dart';
import 'package:travel_planning_app/screens/share_plan_page.dart';
import 'package:travel_planning_app/screens/itinerary_page.dart';
import 'package:travel_planning_app/common/location_autocomplete.dart';

import '../common/drawer.dart';

class TravelPlansPage extends StatefulWidget {
  const TravelPlansPage({super.key});

  @override
  _TravelPlansPageState createState() => _TravelPlansPageState();
}

class _TravelPlansPageState extends State<TravelPlansPage> {
  final TextEditingController _tripNameController = TextEditingController();
  final TextEditingController _locationController = TextEditingController();
  final TextEditingController _flightDetailsController =
      TextEditingController();
  final TextEditingController _accommodationController =
      TextEditingController();
  final TextEditingController _notesController = TextEditingController();

  DateTimeRange? _selectedDateRange;
  bool _showAdditionalFields = false;
  String? _editingPlanId;
  QRViewController? _qrController;
  bool _isScanning = false;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      Provider.of<TravelPlanProvider>(context, listen: false)
          .fetchTravelPlans();
    });
  }

  @override
  void dispose() {
    _tripNameController.dispose();
    _locationController.dispose();
    _flightDetailsController.dispose();
    _accommodationController.dispose();
    _notesController.dispose();
    _qrController?.dispose();
    super.dispose();
  }

  // Function to toggle QR code scanner
  void _toggleScan() {
    setState(() {
      _isScanning = !_isScanning;
    });
  }

  // Function to handle QR code scan
  void _onQRScan(QRViewController controller) {
    _qrController = controller;

    final currentUser = FirebaseAuth.instance.currentUser?.uid;

    // Start scanning
    controller.scannedDataStream.listen((scanData) async {
      if (scanData.code != null) {
        // Check if QR code is not null
        try {
          // Decode the QR code data
          final data = jsonDecode(scanData.code!);
          final planId = data['planId'];
          final userId = data['userId'];

          // Check if planId and userId are valid
          if (planId == currentUser) {
            ScaffoldMessenger.of(context).showSnackBar(
              const SnackBar(content: Text('Cannot share with yourself')),
            );
            return;
          }

          // Share the plan with the user
          final travelPlanProvider =
              Provider.of<TravelPlanProvider>(context, listen: false);
          await travelPlanProvider.sharePlan(planId, currentUser!);

          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(content: Text('Plan shared successfully')),
          );
          Navigator.pop(context);
        } catch (e) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(content: Text('Error sharing plan: $e')),
          );
        }
      }
    });
  }

  String _formatDateRange(DateTimeRange? range) {
    if (range == null) return 'Select Date Range';

    // to check if ang input ni user ay same date
    if (range.start.year == range.end.year &&
        range.start.month == range.end.month &&
        range.start.day == range.end.day) {
      return DateFormat('MMM d, yyyy').format(range.start);
    }

    final startDate = DateFormat('MMM d, yyyy').format(range.start);
    final endDate = DateFormat('MMM d, yyyy').format(range.end);
    return '$startDate - $endDate';
  }

  Future<void> _selectDateRange(BuildContext context) async {
    final DateTimeRange? picked = await showDateRangePicker(
      context: context,
      firstDate: DateTime.now(),
      lastDate: DateTime(2100),
      initialDateRange: _selectedDateRange,
      builder: (context, child) {
        return Theme(
          data: ThemeData.light().copyWith(
            colorScheme: ColorScheme.light(
              primary: Color.fromRGBO(53, 214, 237, 1.000),
              onPrimary: Colors.white,
              surface: Colors.white,
              onSurface: Colors.black,
            ),
          ),
          child: child!,
        );
      },
    );
    if (picked != null) {
      setState(() {
        _selectedDateRange = picked;
      });
    }
  }

  void _saveTravelPlan() async {
    if (_tripNameController.text.isEmpty) {
      ScaffoldMessenger.of(context)
          .showSnackBar(SnackBar(content: Text('Please enter a trip name')));
      return;
    }

    if (_selectedDateRange == null) {
      ScaffoldMessenger.of(context)
          .showSnackBar(SnackBar(content: Text('Please select a date range')));
      return;
    }

    if (_locationController.text.isEmpty) {
      ScaffoldMessenger.of(context)
          .showSnackBar(SnackBar(content: Text('Please enter a location')));
      return;
    }

    try {
      final provider = Provider.of<TravelPlanProvider>(context, listen: false);

      final bool isEdit = _editingPlanId != null;

      if (isEdit) {
        final existingPlan = provider.travelPlans
            .firstWhere((plan) => plan.id == _editingPlanId);

        final updatedPlan = TravelPlan(
          id: existingPlan.id,
          name: _tripNameController.text,
          startDate: _selectedDateRange!.start,
          endDate: _selectedDateRange!.end,
          location: _locationController.text,
          userId: existingPlan.userId,
          sharedWith: existingPlan.sharedWith,
          flightDetails:
              _showAdditionalFields ? _flightDetailsController.text : null,
          accommodation:
              _showAdditionalFields ? _accommodationController.text : null,
          notes: _showAdditionalFields ? _notesController.text : null,
          checklist: existingPlan.checklist,
          itineraries: existingPlan.itineraries,
        );

        await provider.updateTravelPlan(updatedPlan);
        ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(content: Text('Travel plan updated successfully!')));
      } else {
        await provider.addTravelPlan(
          _tripNameController.text,
          _selectedDateRange!.start,
          _selectedDateRange!.end,
          _locationController.text,
          flightDetails:
              _showAdditionalFields ? _flightDetailsController.text : null,
          accommodation:
              _showAdditionalFields ? _accommodationController.text : null,
          notes: _showAdditionalFields ? _notesController.text : null,
        );
        ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(content: Text('Travel plan created successfully!')));
      }

      _tripNameController.clear();
      _locationController.clear();
      _flightDetailsController.clear();
      _accommodationController.clear();
      _notesController.clear();
      setState(() {
        _selectedDateRange = null;
        _showAdditionalFields = false;
        _editingPlanId = null;
      });

      Navigator.pop(context);
    } catch (e) {
      final isEdit = _editingPlanId != null;
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(
          content: Text(
              'Error ${isEdit ? "updating" : "creating"} travel plan: $e')));
    }
  }

  void _deleteTravelPlan(String planId) async {
    try {
      await Provider.of<TravelPlanProvider>(context, listen: false)
          .deleteTravelPlan(planId);
      ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Travel plan deleted successfully!')));
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Error deleting travel plan: $e')));
    }
  }

  // In your _editTravelPlan method in travel_plans_page.dart:
  void _editTravelPlan(TravelPlan plan) {
    final provider = Provider.of<TravelPlanProvider>(context, listen: false);
    if (!provider.isOwner(plan)) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('You can only edit your own plans')),
      );
      return;
    }

    _tripNameController.text = plan.name;
    _locationController.text = plan.location;
    _flightDetailsController.text = plan.flightDetails ?? '';
    _accommodationController.text = plan.accommodation ?? '';
    _notesController.text = plan.notes ?? '';
    setState(() {
      _selectedDateRange =
          DateTimeRange(start: plan.startDate, end: plan.endDate);
      _showAdditionalFields = plan.flightDetails != null ||
          plan.accommodation != null ||
          plan.notes != null;
      _editingPlanId = plan.id;
    });

    _showCreatePlanBottomSheet(isEdit: true);
  }

  void _showCreatePlanBottomSheet({bool isEdit = false}) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (context) => StatefulBuilder(
        builder: (context, setModalState) {
          return Padding(
            padding: EdgeInsets.fromLTRB(
              20,
              20,
              20,
              MediaQuery.of(context).viewInsets.bottom + 20,
            ),
            child: SingleChildScrollView(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(
                    isEdit ? "Edit Travel Plan" : "Create New Travel Plan",
                    style: TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                      color: Colors.black,
                    ),
                  ),
                  SizedBox(height: 20),
                  Container(
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(10),
                      boxShadow: [
                        BoxShadow(
                          color: Color.fromRGBO(63, 202, 227, 0.29),
                          blurRadius: 20,
                          offset: Offset(0, 10),
                          spreadRadius: 5,
                        ),
                      ],
                    ),
                    child: TextField(
                      controller: _tripNameController,
                      decoration: InputDecoration(
                        labelText: "Trip Name",
                        labelStyle: TextStyle(color: Colors.grey),
                        border: InputBorder.none,
                        contentPadding: EdgeInsets.all(15),
                        prefixIcon: Icon(
                          Icons.airplanemode_active,
                          color: Color.fromRGBO(53, 214, 237, 1.000),
                        ),
                      ),
                    ),
                  ),
                  SizedBox(height: 12),
                  Container(
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(10),
                      boxShadow: [
                        BoxShadow(
                          color: Color.fromRGBO(63, 202, 227, 0.29),
                          blurRadius: 20,
                          offset: Offset(0, 10),
                          spreadRadius: 5,
                        ),
                      ],
                    ),
                    child: InkWell(
                      onTap: () async {
                        final DateTimeRange? picked = await showDateRangePicker(
                          context: context,
                          firstDate: DateTime.now(),
                          lastDate: DateTime(2100),
                          initialDateRange: _selectedDateRange,
                          builder: (context, child) {
                            return Theme(
                              data: ThemeData.light().copyWith(
                                colorScheme: ColorScheme.light(
                                  primary: Color.fromRGBO(53, 214, 237, 1.000),
                                  onPrimary: Colors.white,
                                  surface: Colors.white,
                                  onSurface: Colors.black,
                                ),
                              ),
                              child: child!,
                            );
                          },
                        );
                        if (picked != null) {
                          setState(() {
                            _selectedDateRange = picked;
                          });
                          setModalState(() {}); // Refresh modal state
                        }
                      },
                      child: Padding(
                        padding: EdgeInsets.all(15),
                        child: Row(
                          children: [
                            Icon(
                              Icons.calendar_today,
                              color: Color.fromRGBO(53, 214, 237, 1.000),
                            ),
                            SizedBox(width: 10),
                            Text(
                              _formatDateRange(_selectedDateRange),
                              style: TextStyle(
                                color: _selectedDateRange != null
                                    ? Colors.black
                                    : Colors.grey,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                  SizedBox(height: 12),
                  LocationAutocomplete(
                    controller: _locationController,
                    label: "Location",
                    prefixIcon: Icons.location_on,
                  ),
                  SizedBox(height: 12),
                  GestureDetector(
                    onTap: () {
                      setModalState(() {
                        _showAdditionalFields = !_showAdditionalFields;
                      });
                    },
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Icon(
                          _showAdditionalFields
                              ? Icons.arrow_drop_up
                              : Icons.arrow_drop_down,
                          color: Color.fromRGBO(53, 214, 237, 1.000),
                        ),
                        Text(
                          _showAdditionalFields
                              ? "Hide Additional Details"
                              : "Add Additional Details",
                          style: TextStyle(
                            color: Color.fromRGBO(53, 214, 237, 1.000),
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ],
                    ),
                  ),
                  if (_showAdditionalFields) ...[
                    SizedBox(height: 12),
                    Container(
                      decoration: BoxDecoration(
                        color: Colors.white,
                        borderRadius: BorderRadius.circular(10),
                        boxShadow: [
                          BoxShadow(
                            color: Color.fromRGBO(63, 202, 227, 0.29),
                            blurRadius: 20,
                            offset: Offset(0, 10),
                            spreadRadius: 5,
                          ),
                        ],
                      ),
                      child: TextField(
                        controller: _flightDetailsController,
                        decoration: InputDecoration(
                          labelText: "Flight Details",
                          labelStyle: TextStyle(color: Colors.grey),
                          border: InputBorder.none,
                          contentPadding: EdgeInsets.all(15),
                          prefixIcon: Icon(
                            Icons.flight,
                            color: Color.fromRGBO(53, 214, 237, 1.000),
                          ),
                        ),
                      ),
                    ),
                    SizedBox(height: 12),
                    Container(
                      decoration: BoxDecoration(
                        color: Colors.white,
                        borderRadius: BorderRadius.circular(10),
                        boxShadow: [
                          BoxShadow(
                            color: Color.fromRGBO(63, 202, 227, 0.29),
                            blurRadius: 20,
                            offset: Offset(0, 10),
                            spreadRadius: 5,
                          ),
                        ],
                      ),
                      child: TextField(
                        controller: _accommodationController,
                        decoration: InputDecoration(
                          labelText: "Accommodation",
                          labelStyle: TextStyle(color: Colors.grey),
                          border: InputBorder.none,
                          contentPadding: EdgeInsets.all(15),
                          prefixIcon: Icon(
                            Icons.hotel,
                            color: Color.fromRGBO(53, 214, 237, 1.000),
                          ),
                        ),
                      ),
                    ),
                    SizedBox(height: 12),
                    Container(
                      decoration: BoxDecoration(
                        color: Colors.white,
                        borderRadius: BorderRadius.circular(10),
                        boxShadow: [
                          BoxShadow(
                            color: Color.fromRGBO(63, 202, 227, 0.29),
                            blurRadius: 20,
                            offset: Offset(0, 10),
                            spreadRadius: 5,
                          ),
                        ],
                      ),
                      child: TextField(
                        controller: _notesController,
                        maxLines: 3,
                        decoration: InputDecoration(
                          labelText: "Notes",
                          labelStyle: TextStyle(color: Colors.grey),
                          border: InputBorder.none,
                          contentPadding: EdgeInsets.all(15),
                          prefixIcon: Padding(
                            padding: EdgeInsets.only(bottom: 50),
                            child: Icon(
                              Icons.note,
                              color: Color.fromRGBO(53, 214, 237, 1.000),
                            ),
                          ),
                        ),
                      ),
                    ),
                  ],
                  SizedBox(height: 20),
                  MaterialButton(
                    onPressed:
                        _saveTravelPlan, // Directly call save without routing tricks
                    height: 50,
                    minWidth: double.infinity,
                    color: Color.fromARGB(255, 0, 180, 230),
                    elevation: 0,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(15),
                    ),
                    child: Text(
                      isEdit ? 'Update Plan' : 'Save Plan',
                      style: TextStyle(
                        color: Colors.white,
                        fontWeight: FontWeight.w600,
                        fontSize: 16,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          );
        },
      ),
    ).then((_) {
      if (mounted) {
        setState(() {
          _tripNameController.clear();
          _locationController.clear();
          _flightDetailsController.clear();
          _accommodationController.clear();
          _notesController.clear();
          _selectedDateRange = null;
          _showAdditionalFields = false;
          _editingPlanId = null;
        });
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      drawer: const DrawerComponent(),
      body: _isScanning
          ? Stack(
              children: [
                QRView(
                  key: GlobalKey(debugLabel: 'QR'),
                  onQRViewCreated: _onQRScan,
                  overlay: QrScannerOverlayShape(
                    borderColor: Theme.of(context).primaryColor,
                    borderRadius: 10,
                    borderLength: 30,
                    borderWidth: 10,
                    cutOutSize: 300,
                  ),
                ),
                Positioned(
                  top: MediaQuery.of(context).padding.top + 20,
                  left: 20,
                  child: IconButton(
                    icon: const Icon(Icons.arrow_back, size: 30),
                    color: Colors.white,
                    style: IconButton.styleFrom(
                      backgroundColor: Colors.black.withOpacity(0.5),
                      padding: const EdgeInsets.all(12),
                    ),
                    onPressed: () => setState(() => _isScanning = false),
                  ),
                ),
              ],
            )
          : Column(
              children: [
                Container(
                  height: 80 + MediaQuery.of(context).padding.top,
                  decoration: BoxDecoration(
                    gradient: const LinearGradient(
                      colors: [
                        Color.fromRGBO(53, 214, 237, 1.0),
                        Color.fromRGBO(101, 221, 239, 1.0),
                      ],
                      begin: Alignment.topLeft,
                      end: Alignment.bottomRight,
                    ),
                    borderRadius: const BorderRadius.only(
                      bottomLeft: Radius.circular(30),
                      bottomRight: Radius.circular(30),
                    ),
                    boxShadow: [
                      BoxShadow(
                        color: Colors.black.withOpacity(0.1),
                        offset: const Offset(0, 4),
                        blurRadius: 10,
                      ),
                    ],
                  ),
                  padding: EdgeInsets.only(
                    top: MediaQuery.of(context).padding.top,
                    left: 12,
                    right: 12,
                  ),
                  child: Stack(
                    alignment: Alignment.center,
                    children: [
                      Align(
                        alignment: Alignment.centerLeft,
                        child: Builder(
                          builder: (context) => IconButton(
                            icon: const Icon(Icons.menu, color: Colors.white),
                            onPressed: () => Scaffold.of(context).openDrawer(),
                          ),
                        ),
                      ),
                      Text(
                        'Travel Plans',
                        style: GoogleFonts.poppins(
                          fontSize: 24,
                          fontWeight: FontWeight.w700,
                          color: Colors.white,
                        ),
                      ),
                      Align(
                        alignment: Alignment.centerRight,
                        child: IconButton(
                          icon: const Icon(Icons.qr_code_scanner,
                              color: Colors.white),
                          onPressed: _toggleScan,
                        ),
                      ),
                    ],
                  ),
                ),

                // Content
                Expanded(
                  child: Container(
                    color: Colors.white,
                    child: Padding(
                      padding: const EdgeInsets.all(20),
                      child: Consumer<TravelPlanProvider>(
                        builder: (context, travelPlanProvider, child) {
                          if (travelPlanProvider.isLoading) {
                            return const Center(
                              child: CircularProgressIndicator(
                                color: Color.fromRGBO(53, 214, 237, 1.0),
                              ),
                            );
                          }

                          if (travelPlanProvider.travelPlans.isEmpty) {
                            return Center(
                              child: Column(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  Icon(Icons.flight_takeoff,
                                      size: 80, color: Colors.grey[400]),
                                  const SizedBox(height: 16),
                                  Text('No travel plans yet',
                                      style: TextStyle(
                                          fontSize: 18,
                                          color: Colors.grey[600])),
                                  const SizedBox(height: 8),
                                  Text(
                                    'Create your first travel plan by tapping the + button',
                                    textAlign: TextAlign.center,
                                    style: TextStyle(color: Colors.grey[500]),
                                  ),
                                ],
                              ),
                            );
                          }

                          return ListView.builder(
                            itemCount: travelPlanProvider.travelPlans.length,
                            itemBuilder: (context, index) {
                              final plan =
                                  travelPlanProvider.travelPlans[index];

                              // Format date(s) - show single date if start and end are the same
                              String dateText;
                              if (plan.startDate.year == plan.endDate.year &&
                                  plan.startDate.month == plan.endDate.month &&
                                  plan.startDate.day == plan.endDate.day) {
                                dateText = DateFormat('MMM d, yyyy')
                                    .format(plan.startDate);
                              } else {
                                final startDate = DateFormat('MMM d, yyyy')
                                    .format(plan.startDate);
                                final endDate = DateFormat('MMM d, yyyy')
                                    .format(plan.endDate);
                                dateText = '$startDate - $endDate';
                              }

                              return Container(
                                margin:
                                    const EdgeInsets.symmetric(vertical: 10),
                                decoration: BoxDecoration(
                                  color: Colors.white,
                                  borderRadius: BorderRadius.circular(15),
                                  boxShadow: [
                                    BoxShadow(
                                      color: const Color.fromRGBO(
                                          63, 202, 227, 0.29),
                                      blurRadius: 20,
                                      offset: const Offset(0, 10),
                                      spreadRadius: 5,
                                    ),
                                  ],
                                ),
                                child: ListTile(
                                  leading: const Icon(
                                    Icons.location_on,
                                    color: Color.fromRGBO(53, 214, 237, 1.0),
                                  ),
                                  title: Text(plan.name),
                                  subtitle: Column(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    children: [
                                      Text(dateText),
                                      Text(plan.location,
                                          style: TextStyle(
                                              color: Colors.grey[600])),
                                    ],
                                  ),
                                  trailing: Row(
                                    mainAxisSize: MainAxisSize.min,
                                    children: [
                                      if (travelPlanProvider.isOwner(plan))
                                        IconButton(
                                          icon: const Icon(Icons.share,
                                              color: Color.fromRGBO(
                                                  53, 214, 237, 1.0)),
                                          onPressed: () => Navigator.push(
                                            context,
                                            MaterialPageRoute(
                                              builder: (context) =>
                                                  SharePlanPage(
                                                      planId: plan.id),
                                            ),
                                          ),
                                        ),
                                      if (travelPlanProvider.isOwner(plan))
                                        IconButton(
                                          icon: const Icon(Icons.edit,
                                              color: Color.fromRGBO(
                                                  53, 214, 237, 1.0)),
                                          onPressed: () =>
                                              _editTravelPlan(plan),
                                        ),
                                      if (travelPlanProvider.isOwner(plan))
                                        IconButton(
                                          icon: const Icon(Icons.delete,
                                              color: Colors.redAccent),
                                          onPressed: () =>
                                              _deleteTravelPlan(plan.id),
                                        ),
                                    ],
                                  ),
                                  onTap: () {
                                    if (travelPlanProvider.isOwner(plan)) {
                                      Navigator.push(
                                        context,
                                        MaterialPageRoute(
                                          builder: (context) => ItineraryPage(
                                              travelPlanId: plan.id),
                                        ),
                                      );
                                    } else {
                                      ScaffoldMessenger.of(context)
                                          .showSnackBar(
                                        const SnackBar(
                                            content: Text(
                                                'Only the owner can view this itinerary')),
                                      );
                                    }
                                  },
                                ),
                              );
                            },
                          );
                        },
                      ),
                    ),
                  ),
                ),
              ],
            ),
      floatingActionButton: _isScanning
          ? null // Hide when scanning
          : FloatingActionButton(
              onPressed: () => _showCreatePlanBottomSheet(),
              backgroundColor: const Color.fromRGBO(0, 180, 230, 1),
              child: const Icon(Icons.add, color: Colors.white),
            ),
    );
  }
}
