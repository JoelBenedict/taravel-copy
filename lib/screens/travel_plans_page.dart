import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:provider/provider.dart';
import 'package:travel_planning_app/models/travel_plan_model.dart';
import 'package:travel_planning_app/providers/travel_plan_provider.dart';
import 'package:uuid/uuid.dart';
import 'package:travel_planning_app/screens/itinerary_page.dart';

class TravelPlansPage extends StatefulWidget {
  const TravelPlansPage({super.key});

  @override
  _TravelPlansPageState createState() => _TravelPlansPageState();
}

class _TravelPlansPageState extends State<TravelPlansPage> {
  final TextEditingController _tripNameController = TextEditingController();
  final TextEditingController _locationController = TextEditingController();
  final TextEditingController _flightDetailsController = TextEditingController();
  final TextEditingController _accommodationController = TextEditingController();
  final TextEditingController _notesController = TextEditingController();
  
  DateTimeRange? _selectedDateRange;
  bool _showAdditionalFields = false;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      Provider.of<TravelPlanProvider>(context, listen: false).fetchTravelPlans();
    });
  }

  @override
  void dispose() {
    _tripNameController.dispose();
    _locationController.dispose();
    _flightDetailsController.dispose();
    _accommodationController.dispose();
    _notesController.dispose();
    super.dispose();
  }

  String _formatDateRange(DateTimeRange? range) {
    if (range == null) return 'Select Date Range';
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
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Please enter a trip name'))
      );
      return;
    }
    
    if (_selectedDateRange == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Please select a date range'))
      );
      return;
    }
    
    if (_locationController.text.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Please enter a location'))
      );
      return;
    }
    
    try {
      await Provider.of<TravelPlanProvider>(context, listen: false).addTravelPlan(
        _tripNameController.text,
        _selectedDateRange!.start,
        _selectedDateRange!.end,
        _locationController.text,
        flightDetails: _showAdditionalFields ? _flightDetailsController.text : null,
        accommodation: _showAdditionalFields ? _accommodationController.text : null,
        notes: _showAdditionalFields ? _notesController.text : null,
      );
      
      _tripNameController.clear();
      _locationController.clear();
      _flightDetailsController.clear();
      _accommodationController.clear();
      _notesController.clear();
      setState(() {
        _selectedDateRange = null;
        _showAdditionalFields = false;
      });
      
      Navigator.pop(context);
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Travel plan created successfully!'))
      );
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Error creating travel plan: $e'))
      );
    }
  }

  void _deleteTravelPlan(String planId) async {
    try {
      await Provider.of<TravelPlanProvider>(context, listen: false).deleteTravelPlan(planId);
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Travel plan deleted successfully!'))
      );
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Error deleting travel plan: $e'))
      );
    }
  }

  void _editTravelPlan(TravelPlan plan) {
    _tripNameController.text = plan.name;
    _locationController.text = plan.location;
    _flightDetailsController.text = plan.flightDetails ?? '';
    _accommodationController.text = plan.accommodation ?? '';
    _notesController.text = plan.notes ?? '';
    setState(() {
      _selectedDateRange = DateTimeRange(start: plan.startDate, end: plan.endDate);
      _showAdditionalFields = plan.flightDetails != null || 
                             plan.accommodation != null || 
                             plan.notes != null;
    });
    
    _showCreatePlanBottomSheet(isEdit: true, planId: plan.id);
  }

  void _showCreatePlanBottomSheet({bool isEdit = false, String? planId}) {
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
              20, 20, 20, MediaQuery.of(context).viewInsets.bottom + 20,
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
                        await _selectDateRange(context);
                        setModalState(() {}); // Refresh modal state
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
                                color: _selectedDateRange != null ? Colors.black : Colors.grey,
                              ),
                            ),
                          ],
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
                      controller: _locationController,
                      decoration: InputDecoration(
                        labelText: "Location",
                        labelStyle: TextStyle(color: Colors.grey),
                        border: InputBorder.none,
                        contentPadding: EdgeInsets.all(15),
                        prefixIcon: Icon(
                          Icons.location_on,
                          color: Color.fromRGBO(53, 214, 237, 1.000),
                        ),
                      ),
                    ),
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
                    onPressed: _saveTravelPlan,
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
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Container(
        width: double.infinity,
        decoration: BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            colors: const [
              Color.fromRGBO(53, 214, 237, 1.000),
              Color.fromRGBO(101, 221, 239, 1.000),
              Color.fromRGBO(122, 229, 245, 1.000),
              Color.fromRGBO(151, 235, 244, 1.000),
              Color.fromRGBO(201, 246, 255, 1.000),
            ],
          ),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            AppBar(
              title: Text(
                'Travel Plans',
                style: TextStyle(
                  fontWeight: FontWeight.bold,
                  color: Colors.black,
                ),
              ),
              backgroundColor: Colors.transparent,
              elevation: 0,
            ),
            Expanded(
              child: Container(
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.only(
                    topLeft: Radius.circular(30),
                    topRight: Radius.circular(30),
                  ),
                ),
                child: Padding(
                  padding: EdgeInsets.all(20),
                  child: Consumer<TravelPlanProvider>(
                    builder: (context, travelPlanProvider, child) {
                      if (travelPlanProvider.isLoading) {
                        return Center(
                          child: CircularProgressIndicator(
                            color: Color.fromRGBO(53, 214, 237, 1.000),
                          ),
                        );
                      }
                      
                      if (travelPlanProvider.travelPlans.isEmpty) {
                        return Center(
                          child: Column(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Icon(
                                Icons.flight_takeoff,
                                size: 80,
                                color: Colors.grey[400],
                              ),
                              SizedBox(height: 16),
                              Text(
                                'No travel plans yet',
                                style: TextStyle(
                                  fontSize: 18,
                                  color: Colors.grey[600],
                                ),
                              ),
                              SizedBox(height: 8),
                              Text(
                                'Create your first travel plan by tapping the + button',
                                textAlign: TextAlign.center,
                                style: TextStyle(
                                  color: Colors.grey[500],
                                ),
                              ),
                            ],
                          ),
                        );
                      }
                      
                      return ListView.builder(
                        itemCount: travelPlanProvider.travelPlans.length,
                        itemBuilder: (context, index) {
                          final plan = travelPlanProvider.travelPlans[index];
                          final startDate = DateFormat('MMM d, yyyy').format(plan.startDate);
                          final endDate = DateFormat('MMM d, yyyy').format(plan.endDate);
                          
                          return Container(
                            margin: EdgeInsets.symmetric(vertical: 10),
                            decoration: BoxDecoration(
                              color: Colors.white,
                              borderRadius: BorderRadius.circular(15),
                              boxShadow: [
                                BoxShadow(
                                  color: Color.fromRGBO(63, 202, 227, 0.29),
                                  blurRadius: 20,
                                  offset: Offset(0, 10),
                                  spreadRadius: 5,
                                ),
                              ],
                            ),
                            child: ListTile(
                              leading: Icon(
                                Icons.location_on,
                                color: Color.fromRGBO(53, 214, 237, 1.000),
                              ),
                              title: Text(plan.name),
                              subtitle: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text('$startDate - $endDate'),
                                  Text(
                                    plan.location,
                                    style: TextStyle(
                                      color: Colors.grey[600],
                                    ),
                                  ),
                                ],
                              ),
                              trailing: Row(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  if (travelPlanProvider.isOwner(plan))
                                    IconButton(
                                      icon: Icon(
                                        Icons.edit,
                                        color: Color.fromRGBO(53, 214, 237, 1.000),
                                      ),
                                      onPressed: () => _editTravelPlan(plan),
                                    ),
                                  if (travelPlanProvider.isOwner(plan))
                                    IconButton(
                                      icon: Icon(
                                        Icons.delete,
                                        color: Colors.redAccent,
                                      ),
                                      onPressed: () => _deleteTravelPlan(plan.id),
                                    ),
                                ],
                              ),
                              onTap: () {
                                // Navigate to travel plan details
                                Navigator.push(
                                  context,
                                  MaterialPageRoute(
                                    builder: (context) => ItineraryPage(
                                      travelPlanId: plan.id,
                                    ),
                                  ),
                                );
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
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: () => _showCreatePlanBottomSheet(),
        backgroundColor: Color.fromRGBO(0, 180, 230, 1),
        child: Icon(Icons.add, color: Colors.white),
      ),
    );
  }
}
