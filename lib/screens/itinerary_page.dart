import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:intl/intl.dart';
import 'package:provider/provider.dart';
import 'package:travel_planning_app/models/travel_plan_model.dart';
import 'package:travel_planning_app/providers/travel_plan_provider.dart';
import 'package:uuid/uuid.dart';

class ItineraryPage extends StatefulWidget {
  final String travelPlanId;

  const ItineraryPage({
    Key? key,
    required this.travelPlanId,
  }) : super(key: key);

  @override
  _ItineraryPageState createState() => _ItineraryPageState();
}

class _ItineraryPageState extends State<ItineraryPage> {
  late TravelPlan _travelPlan;
  late List<DateTime> _travelDates;
  int _selectedDateIndex = 0;
  bool _isLoading = true;
  bool _isEditing = false;

  final TextEditingController _activityTitleController =
      TextEditingController();
  final TextEditingController _activityLocationController =
      TextEditingController();
  final TextEditingController _activityNotesController =
      TextEditingController();
  TimeOfDay? _activityStartTime;
  TimeOfDay? _activityEndTime;
  Activity? _editingActivity;

  @override
  void initState() {
    super.initState();
    _loadTravelPlan();
  }

  @override
  void dispose() {
    _activityTitleController.dispose();
    _activityLocationController.dispose();
    _activityNotesController.dispose();
    super.dispose();
  }

  void _loadTravelPlan() async {
    setState(() {
      _isLoading = true;
    });

    try {
      final provider = Provider.of<TravelPlanProvider>(context, listen: false);
      if (provider.travelPlans.isEmpty) {
        await provider.fetchTravelPlans();
      }

      final travelPlan = provider.travelPlans.firstWhere(
        (plan) => plan.id == widget.travelPlanId,
      );

      final dates = <DateTime>[];
      final start = travelPlan.startDate;
      final end = travelPlan.endDate;

      for (var date = start;
          !date.isAfter(end);
          date = date.add(Duration(days: 1))) {
        dates.add(DateTime(date.year, date.month, date.day));
      }

      setState(() {
        _travelPlan = travelPlan;
        _travelDates = dates;
        _isLoading = false;
      });
    } catch (e) {
      setState(() {
        _isLoading = false;
      });

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Error loading travel plan: $e')),
      );
    }
  }

  Itinerary _getOrCreateItinerary() {
    final selectedDate = _travelDates[_selectedDateIndex];

    if (_travelPlan.itineraries == null) {
      _travelPlan.itineraries = [];
    }

    final existingItinerary = _travelPlan.itineraries!.firstWhere(
      (itinerary) => isSameDay(itinerary.date, selectedDate),
      orElse: () => Itinerary(
        id: const Uuid().v4(),
        date: selectedDate,
        activities: [],
      ),
    );

    if (!_travelPlan.itineraries!.any((i) => i.id == existingItinerary.id)) {
      _travelPlan.itineraries!.add(existingItinerary);
    }

    return existingItinerary;
  }

  bool isSameDay(DateTime a, DateTime b) {
    return a.year == b.year && a.month == b.month && a.day == b.day;
  }

  void _addActivity() {
    setState(() {
      _isEditing = true;
      _editingActivity = null;
      _activityTitleController.clear();
      _activityLocationController.clear();
      _activityNotesController.clear();
      _activityStartTime = null;
      _activityEndTime = null;
    });

    _showActivityBottomSheet();
  }

  void _editActivity(Activity activity) {
    setState(() {
      _isEditing = true;
      _editingActivity = activity;
      _activityTitleController.text = activity.title;
      _activityLocationController.text = activity.location ?? '';
      _activityNotesController.text = activity.notes ?? '';
      _activityStartTime = activity.startTime;
      _activityEndTime = activity.endTime;
    });

    _showActivityBottomSheet();
  }

  void _deleteActivity(Activity activity) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: Text('Delete Activity'),
        content: Text('Are you sure you want to delete this activity?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: Text('Cancel'),
          ),
          TextButton(
            onPressed: () {
              Navigator.pop(context);
              _performActivityDeletion(activity);
            },
            child: Text('Delete', style: TextStyle(color: Colors.red)),
          ),
        ],
      ),
    );
  }

  void _performActivityDeletion(Activity activity) async {
    try {
      final itinerary = _getOrCreateItinerary();
      itinerary.activities.removeWhere((a) => a.id == activity.id);

      await Provider.of<TravelPlanProvider>(context, listen: false)
          .saveItinerary(widget.travelPlanId, itinerary);

      _loadTravelPlan();

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Activity deleted successfully')),
      );
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Error deleting activity: $e')),
      );
    }
  }

  void _saveActivity() async {
    if (_activityTitleController.text.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Please enter an activity title')),
      );
      return;
    }

    try {
      final itinerary = _getOrCreateItinerary();

      final activity = Activity(
        id: _editingActivity?.id ?? const Uuid().v4(),
        title: _activityTitleController.text,
        location: _activityLocationController.text.isEmpty
            ? null
            : _activityLocationController.text,
        startTime: _activityStartTime,
        endTime: _activityEndTime,
        notes: _activityNotesController.text.isEmpty
            ? null
            : _activityNotesController.text,
      );

      if (_editingActivity != null) {
        final index =
            itinerary.activities.indexWhere((a) => a.id == activity.id);
        if (index != -1) {
          itinerary.activities[index] = activity;
        } else {
          itinerary.activities.add(activity);
        }
      } else {
        itinerary.activities.add(activity);
      }

      itinerary.activities.sort((a, b) {
        if (a.startTime == null && b.startTime == null) return 0;
        if (a.startTime == null) return 1;
        if (b.startTime == null) return -1;
        return a.startTime!.hour * 60 +
            a.startTime!.minute -
            (b.startTime!.hour * 60 + b.startTime!.minute);
      });

      await Provider.of<TravelPlanProvider>(context, listen: false)
          .saveItinerary(widget.travelPlanId, itinerary);

      _activityTitleController.clear();
      _activityLocationController.clear();
      _activityNotesController.clear();
      setState(() {
        _activityStartTime = null;
        _activityEndTime = null;
        _isEditing = false;
      });

      Navigator.pop(context);

      _loadTravelPlan();

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Activity saved successfully')),
      );
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Error saving activity: $e')),
      );
    }
  }

  Future<void> _selectTime(
      BuildContext context, bool isStartTime, StateSetter setModalState) async {
    final initialTime = isStartTime
        ? _activityStartTime ?? TimeOfDay.now()
        : _activityEndTime ?? TimeOfDay.now();

    final TimeOfDay? pickedTime = await showTimePicker(
      context: context,
      initialTime: initialTime,
      builder: (context, child) {
        return Theme(
          data: ThemeData.light().copyWith(
            colorScheme: ColorScheme.light(
              primary: Color.fromRGBO(53, 214, 237, 1.000),
            ),
          ),
          child: child!,
        );
      },
    );

    if (pickedTime != null) {
      setState(() {
        if (isStartTime) {
          _activityStartTime = pickedTime;
        } else {
          _activityEndTime = pickedTime;
        }
      });

      setModalState(() {
        if (isStartTime) {
          _activityStartTime = pickedTime;
        } else {
          _activityEndTime = pickedTime;
        }
      });
    }
  }

  void _showActivityBottomSheet() {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (context) {
        return StatefulBuilder(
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
                      _editingActivity == null
                          ? "Add Activity"
                          : "Edit Activity",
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
                        controller: _activityTitleController,
                        decoration: InputDecoration(
                          labelText: "Activity Title",
                          labelStyle: TextStyle(color: Colors.grey),
                          border: InputBorder.none,
                          contentPadding: EdgeInsets.all(15),
                          prefixIcon: Icon(
                            Icons.event,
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
                        controller: _activityLocationController,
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

                    Row(
                      children: [
                        // Start time
                        Expanded(
                          child: Container(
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
                              onTap: () =>
                                  _selectTime(context, true, setModalState),
                              child: Padding(
                                padding: EdgeInsets.all(15),
                                child: Row(
                                  children: [
                                    Icon(
                                      Icons.access_time,
                                      color:
                                          Color.fromRGBO(53, 214, 237, 1.000),
                                    ),
                                    SizedBox(width: 10),
                                    Text(
                                      _activityStartTime == null
                                          ? "Start Time"
                                          : _activityStartTime!.format(context),
                                      style: TextStyle(
                                        color: _activityStartTime == null
                                            ? Colors.grey
                                            : Colors.black,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            ),
                          ),
                        ),
                        SizedBox(width: 12),
                        Expanded(
                          child: Container(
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
                              onTap: () =>
                                  _selectTime(context, false, setModalState),
                              child: Padding(
                                padding: EdgeInsets.all(15),
                                child: Row(
                                  children: [
                                    Icon(
                                      Icons.access_time,
                                      color:
                                          Color.fromRGBO(53, 214, 237, 1.000),
                                    ),
                                    SizedBox(width: 10),
                                    Text(
                                      _activityEndTime == null
                                          ? "End Time"
                                          : _activityEndTime!.format(context),
                                      style: TextStyle(
                                        color: _activityEndTime == null
                                            ? Colors.grey
                                            : Colors.black,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            ),
                          ),
                        ),
                      ],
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
                        controller: _activityNotesController,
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
                    SizedBox(height: 20),

                    // Save button
                    MaterialButton(
                      onPressed: _saveActivity,
                      height: 50,
                      minWidth: double.infinity,
                      color: Color.fromARGB(255, 0, 180, 230),
                      elevation: 0,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(15),
                      ),
                      child: Text(
                        'Save Activity',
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
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    if (_isLoading) {
      return Scaffold(
        appBar: PreferredSize(
          preferredSize: const Size.fromHeight(80),
          child: Container(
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
            child: SafeArea(
              child: Stack(
                alignment: Alignment.center,
                children: [
                  Align(
                    alignment: Alignment.centerLeft,
                    child: IconButton(
                      icon: const Icon(Icons.arrow_back, color: Colors.white),
                      onPressed: () {
                        Navigator.of(context).pop();
                      },
                    ),
                  ),
                  Text(
                    'Itinerary',
                    style: GoogleFonts.poppins(
                      fontSize: 24,
                      fontWeight: FontWeight.w700,
                      color: Colors.white,
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
        body: Center(
          child: CircularProgressIndicator(
            color: Color.fromRGBO(53, 214, 237, 1.000),
          ),
        ),
      );
    }

    final itinerary = _getOrCreateItinerary();
    final activitiesForDay = itinerary.activities;

    return Scaffold(
      appBar: PreferredSize(
        preferredSize: const Size.fromHeight(80),
        child: Container(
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
          child: SafeArea(
            child: Stack(
              alignment: Alignment.center,
              children: [
                Align(
                  alignment: Alignment.centerLeft,
                  child: IconButton(
                    icon: const Icon(Icons.arrow_back, color: Colors.white),
                    onPressed: () {
                      Navigator.of(context).pop();
                    },
                  ),
                ),
                Text(
                  'Itinerary',
                  style: GoogleFonts.poppins(
                    fontSize: 24,
                    fontWeight: FontWeight.w700,
                    color: Colors.white,
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
      body: Column(
        children: [
          // Date selector
          Container(
            height: 80,
            padding: EdgeInsets.symmetric(vertical: 8),
            decoration: BoxDecoration(
              color: Colors.white,
              boxShadow: [
                BoxShadow(
                  color: Colors.black12,
                  blurRadius: 5,
                  offset: Offset(0, 2),
                ),
              ],
            ),
            child: ListView.builder(
              scrollDirection: Axis.horizontal,
              itemCount: _travelDates.length,
              itemBuilder: (context, index) {
                final date = _travelDates[index];
                final isSelected = index == _selectedDateIndex;

                return GestureDetector(
                  onTap: () {
                    setState(() {
                      _selectedDateIndex = index;
                    });
                  },
                  child: Container(
                    margin: EdgeInsets.symmetric(horizontal: 8),
                    padding: EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                    decoration: BoxDecoration(
                      color: isSelected
                          ? Color.fromRGBO(53, 214, 237, 1.000)
                          : Colors.white,
                      borderRadius: BorderRadius.circular(20),
                      border: Border.all(
                        color: isSelected
                            ? Color.fromRGBO(53, 214, 237, 1.000)
                            : Colors.grey[300]!,
                        width: 1,
                      ),
                    ),
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Text(
                          DateFormat('EEE').format(date),
                          style: TextStyle(
                            color: isSelected ? Colors.white : Colors.grey[700],
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        Text(
                          DateFormat('MMM d').format(date),
                          style: TextStyle(
                            color: isSelected ? Colors.white : Colors.grey[700],
                          ),
                        ),
                      ],
                    ),
                  ),
                );
              },
            ),
          ),

          Expanded(
            child: activitiesForDay.isEmpty
                ? Center(
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Icon(
                          Icons.event_note,
                          size: 60,
                          color: Colors.grey[400],
                        ),
                        SizedBox(height: 16),
                        Text(
                          'No activities planned for this day',
                          style: TextStyle(
                            fontSize: 16,
                            color: Colors.grey[600],
                          ),
                        ),
                        SizedBox(height: 8),
                        Text(
                          'Tap the + button to add an activity',
                          style: TextStyle(
                            color: Colors.grey[500],
                          ),
                        ),
                      ],
                    ),
                  )
                : ListView.builder(
                    padding: EdgeInsets.all(16),
                    itemCount: activitiesForDay.length,
                    itemBuilder: (context, index) {
                      final activity = activitiesForDay[index];
                      return Card(
                        margin: EdgeInsets.only(bottom: 16),
                        elevation: 2,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(15),
                        ),
                        child: Padding(
                          padding: EdgeInsets.all(16),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Row(
                                mainAxisAlignment:
                                    MainAxisAlignment.spaceBetween,
                                children: [
                                  Expanded(
                                    child: Row(
                                      children: [
                                        if (activity.startTime != null) ...[
                                          Container(
                                            padding: EdgeInsets.symmetric(
                                              horizontal: 8,
                                              vertical: 4,
                                            ),
                                            decoration: BoxDecoration(
                                              color: Color.fromRGBO(
                                                  53, 214, 237, 0.2),
                                              borderRadius:
                                                  BorderRadius.circular(5),
                                            ),
                                            child: Text(
                                              activity.startTime!
                                                  .format(context),
                                              style: TextStyle(
                                                fontWeight: FontWeight.bold,
                                                color: Color.fromRGBO(
                                                    53, 214, 237, 1.0),
                                              ),
                                            ),
                                          ),
                                          if (activity.endTime != null) ...[
                                            SizedBox(width: 4),
                                            Text('-'),
                                            SizedBox(width: 4),
                                            Container(
                                              padding: EdgeInsets.symmetric(
                                                horizontal: 8,
                                                vertical: 4,
                                              ),
                                              decoration: BoxDecoration(
                                                color: Color.fromRGBO(
                                                    53, 214, 237, 0.2),
                                                borderRadius:
                                                    BorderRadius.circular(5),
                                              ),
                                              child: Text(
                                                activity.endTime!
                                                    .format(context),
                                                style: TextStyle(
                                                  fontWeight: FontWeight.bold,
                                                  color: Color.fromRGBO(
                                                      53, 214, 237, 1.0),
                                                ),
                                              ),
                                            ),
                                          ],
                                          SizedBox(width: 8),
                                        ],
                                        Expanded(
                                          child: Text(
                                            activity.title,
                                            style: TextStyle(
                                              fontSize: 16,
                                              fontWeight: FontWeight.bold,
                                            ),
                                          ),
                                        ),
                                      ],
                                    ),
                                  ),
                                  Row(
                                    children: [
                                      IconButton(
                                        icon: Icon(Icons.edit,
                                            color: Colors.blue),
                                        onPressed: () =>
                                            _editActivity(activity),
                                        iconSize: 20,
                                        padding: EdgeInsets.zero,
                                        constraints: BoxConstraints(),
                                      ),
                                      SizedBox(width: 12),
                                      IconButton(
                                        icon: Icon(Icons.delete,
                                            color: Colors.red),
                                        onPressed: () =>
                                            _deleteActivity(activity),
                                        iconSize: 20,
                                        padding: EdgeInsets.zero,
                                        constraints: BoxConstraints(),
                                      ),
                                    ],
                                  ),
                                ],
                              ),
                              if (activity.location != null &&
                                  activity.location!.isNotEmpty) ...[
                                SizedBox(height: 8),
                                Row(
                                  children: [
                                    Icon(
                                      Icons.location_on,
                                      size: 16,
                                      color: Colors.grey[600],
                                    ),
                                    SizedBox(width: 4),
                                    Expanded(
                                      child: Text(
                                        activity.location!,
                                        style: TextStyle(
                                          color: Colors.grey[600],
                                        ),
                                      ),
                                    ),
                                  ],
                                ),
                              ],
                              if (activity.notes != null &&
                                  activity.notes!.isNotEmpty) ...[
                                SizedBox(height: 8),
                                Text(
                                  activity.notes!,
                                  style: TextStyle(
                                    color: Colors.grey[700],
                                  ),
                                ),
                              ],
                            ],
                          ),
                        ),
                      );
                    },
                  ),
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: _addActivity,
        backgroundColor: Color.fromRGBO(0, 180, 230, 1),
        child: Icon(Icons.add, color: Colors.white),
      ),
    );
  }
}
