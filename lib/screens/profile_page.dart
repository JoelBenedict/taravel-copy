import 'package:flutter/material.dart';

class ProfilePage extends StatefulWidget {
  @override
  _ProfilePageState createState() => _ProfilePageState();
}

class _ProfilePageState extends State<ProfilePage> {
  // Sample user data
  Map<String, dynamic> userData = {
    'firstName': 'Nathaniel',
    'lastName': 'Cunanan',
    'username': 'nscunanan',
    'phoneNumber': '09451483359',
    'email': 'nath@gmail.com',
    'interests': ['Hiking', 'Photography', 'Local Cuisine'],
    'travelStyles': ['Adventure', 'Budget', 'Cultural'],
    'notificationGap': 3, // days before travel date
  };

  bool _isEditing = false;
  late TextEditingController _firstNameController; // Controller for firstName
  late TextEditingController _lastNameController; // Controller for lastName
  late TextEditingController _phoneController; // Controller for phoneNumber
  late TextEditingController _notificationGapController; // Controller for notifGap (how many days kineme)

  // Initialize each controller with the value galing sa userData
  @override
  void initState() {
    super.initState();
    _firstNameController = TextEditingController(text: userData['firstName']);
    _lastNameController = TextEditingController(text: userData['lastName']);
    _phoneController = TextEditingController(text: userData['phoneNumber']);
    _notificationGapController = TextEditingController(text: userData['notificationGap'].toString());
  }

  // Disposing to prevent any leaks sa pipe, emeee sa memory
  @override
  void dispose() {
    _firstNameController.dispose();
    _lastNameController.dispose();
    _phoneController.dispose();
    _notificationGapController.dispose();
    super.dispose();
  }

  // Method to save edited user data
  void _saveUserData() {
    // Setting each field with the latest input
    setState(() {
      userData['firstName'] = _firstNameController.text;
      userData['lastName'] = _lastNameController.text;
      userData['phoneNumber'] = _phoneController.text;
      // tryParse: https://api.flutter.dev/flutter/dart-core/int/tryParse.html
      userData['notificationGap'] = int.tryParse(_notificationGapController.text) ?? 3;
      _isEditing = false;
    });

    // Show a snackbar for the user to know that editing is done
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text('Profile updated successfully!'),
        backgroundColor: const Color.fromARGB(255, 28, 8, 87),
        duration: Duration(seconds: 3),
      ),
    );
  }

// Method to show dialog for adding new interest
  void _AddInterestDialog() {
    final TextEditingController interestController = TextEditingController();
    
    showDialog(
      context: context,
      builder: (BuildContext context) {

        // AlertDialog: https://api.flutter.dev/flutter/material/AlertDialog-class.html
        return AlertDialog(
          title: Text('Add New Interest'),
          content: TextField(
            controller: interestController,

            // Header for the typing field
            decoration: InputDecoration(
              hintText: 'Enter your interest',
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(8),
              ),
            ),
            // textCapitaliation: https://api.flutter.dev/flutter/material/TextField/textCapitalization.html
            // automatic capilation of first letter <3
            textCapitalization: TextCapitalization.words,
          ),

          actions: [
            // Button to Cancel Editing
            TextButton(
              onPressed: () {
                Navigator.of(context).pop();
              },
              child: Text('CANCEL'),
            ),

            // Button to add interest
            TextButton(
              onPressed: () {
                // If there's a text, and it's not just spaces,
                // .trim: https://api.flutter.dev/flutter/dart-core/String/trim.html
                if (interestController.text.trim().isNotEmpty) {
                  setState(() {
                    userData['interests'].add(interestController.text.trim());
                  });
                }
                Navigator.of(context).pop();
              },

              style: TextButton.styleFrom(
                foregroundColor: Colors.blue,
              ),
              child: Text('ADD'),
            ),
          ],
        );
      },
    );
  }

  // Method to show dialog for adding new travel style
  void _AddTravelStyleDialog() {
    final TextEditingController styleController = TextEditingController();
    
    showDialog(
      context: context,
      builder: (BuildContext context) {

        // AlertDialog: https://api.flutter.dev/flutter/material/AlertDialog-class.html
        return AlertDialog(
          title: Text('Add New Travel Style'),
          content: TextField(
            controller: styleController,

            // Header for the typing field
            decoration: InputDecoration(
              hintText: 'Enter your travel style',
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(8),
              ),
            ),
            // textCapitaliation: https://api.flutter.dev/flutter/material/TextField/textCapitalization.html
            // automatic capilation of first letter <3
            textCapitalization: TextCapitalization.words,
          ),

          actions: [
            // Button to Cancel Editing
            TextButton(
              onPressed: () {
                Navigator.of(context).pop();
              },
              child: Text('CANCEL'),
            ),

            // Button to add interest
            TextButton(
              onPressed: () {
                // If there's a text, and it's not just spaces,
                // .trim: https://api.flutter.dev/flutter/dart-core/String/trim.html
                if (styleController.text.trim().isNotEmpty) {
                  setState(() {
                    userData['travelStyles'].add(styleController.text.trim());
                  });
                }
                Navigator.of(context).pop();
              },

              style: TextButton.styleFrom(
                foregroundColor: Colors.blue,
              ),
              child: Text('ADD'),
            ),
          ],
        );
      },
    );
  }

  // Widget to display user interests
  Widget _buildInterestsList() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [

        // Title
        Text(
          'Interests',
          style: TextStyle(fontSize: 14, color: Colors.grey[600], fontWeight: FontWeight.w500),
        ),

        SizedBox(height: 8),
        
        Wrap(
          spacing: 8,
          runSpacing: 8,
          children: List.generate( // Creates a list of Chip Widgets
            userData['interests'].length,
            // Chip: https://api.flutter.dev/flutter/material/Chip-class.html
            (index) => Chip(
              backgroundColor: Colors.blue[100],
              label: Text(
                userData['interests'][index],
                style: TextStyle(color: Colors.blue[800]),
              ),

              // Button to delete an interest
              deleteIcon: _isEditing ? Icon(Icons.close, size: 18) : null,
              onDeleted: _isEditing
                  ? () {
                      setState(() {
                        userData['interests'].removeAt(index);
                      });
                    }
                  : null,
            ),
          )..add( // Appedning of one more widget, which is the ActionChip nga
              // When editing, add an actionChip for users to add their interests
              // ActionChip: https://api.flutter.dev/flutter/material/ActionChip-class.html
              _isEditing
                  ? ActionChip(
                      avatar: Icon(Icons.add, color: Colors.blue),
                      label: Text('Add'),
                      onPressed: () {
                        _AddInterestDialog();
                      },
                    )
                  : SizedBox.shrink(),
            ),
        ),
      ],
    );
  }

  // Widget to display travel styles
  Widget _buildTravelStylesList() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [

        // Title
        Text(
          'Travel Styles',
          style: TextStyle(fontSize: 14, color: Colors.grey[600], fontWeight: FontWeight.w500),
        ),

        SizedBox(height: 8),

        Wrap(
          spacing: 8,
          runSpacing: 8,
          children: List.generate( // Creates a list of Chip Widgets
            userData['travelStyles'].length,
            // Chip: https://api.flutter.dev/flutter/material/Chip-class.html
            (index) => Chip(
              backgroundColor: Colors.blue[100],
              label: Text(
                userData['travelStyles'][index],
                style: TextStyle(color: Colors.blue[800]),
              ),

              // Button to delete an interest
              deleteIcon: _isEditing ? Icon(Icons.close, size: 18) : null,
              onDeleted: _isEditing
                  ? () {
                      setState(() {
                        userData['travelStyles'].removeAt(index);
                      });
                    }
                  : null,
            ),
          )..add( // Appedning of one more widget, which is the ActionChip nga
              // When editing, add an actionChip for users to add their interests
              // ActionChip: https://api.flutter.dev/flutter/material/ActionChip-class.html
              _isEditing
                  ? ActionChip(
                      avatar: Icon(Icons.add, color: Colors.blue),
                      label: Text('Add'),
                      onPressed: () {
                        _AddTravelStyleDialog();
                      },
                    )
                  : SizedBox.shrink(),
            ),
        ),
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      // APPBAR
      appBar: AppBar(
        // LOGOUT BUTTON
          leading: IconButton(
            icon: Icon(Icons.logout),
            onPressed: () {
              Navigator.of(context).pushNamed('/');
            },
          ),

        // Title
        title: Text('Profile Page'),
        backgroundColor: const Color.fromARGB(255, 142, 192, 229),
        elevation: 2,

        actions: [
          // Upper Right Icon to know if the profile fage is editable or not.
          IconButton(
            icon: Icon(_isEditing ? Icons.save : Icons.edit),
            onPressed: () {
              if (_isEditing) {
                _saveUserData();
              } else {
                setState(() {
                  _isEditing = true;
                });
              }
            },
          ),
        ],
      ),

      // BODY
      body: SingleChildScrollView(
        child: Column(
          children: [
            
            // Creating lowkey an icon, where image picker and taker will be implemented later
            // TO DO: Picture and Camera thing in prev exer.
            Container(
              color: const Color.fromARGB(255, 33, 77, 112),
              padding: EdgeInsets.symmetric(vertical: 24),
              child: Center(
                // Creating an alternative avatar using initials of fname and lname
                child: CircleAvatar(
                  radius: 60,
                  backgroundColor: Colors.white,
                  child: Text(
                    '${userData['firstName'][0]}${userData['lastName'][0]}',
                    style: TextStyle(fontSize: 40, color: Colors.blue),
                  ),
                ),
              ),
            ),
            
            // User details section
            Padding(
              padding: const EdgeInsets.all(16.0),
              // Card: https://api.flutter.dev/flutter/material/Card-class.html
              child: Card(
                elevation: 2,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12),
                ),

                child: Padding(
                  padding: const EdgeInsets.all(16.0),

                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      // Header of the Infos
                      Text(
                        'Personal Information',
                        style: TextStyle(
                          fontSize: 18,
                          fontWeight: FontWeight.bold,
                          color: Colors.blue[800],
                        ),
                      ),

                      SizedBox(height: 16),
                      
                      // First Name and Last Name row
                      Row(
                        children: [
                          Expanded(
                            child: _buildEditableField(
                              'First Name',
                              _firstNameController,
                              enabled: _isEditing,
                            ),
                          ),
                          SizedBox(width: 16),
                          Expanded(
                            child: _buildEditableField(
                              'Last Name',
                              _lastNameController,
                              enabled: _isEditing,
                            ),
                          ),
                        ],
                      ),

                      SizedBox(height: 16),
                      
                      // Username (not editable)
                      _buildNotEditableField('Username', userData['username']),
                      SizedBox(height: 16),
                      
                      // Phone Number
                      _buildEditableField(
                        'Phone Number',
                        _phoneController,
                        enabled: _isEditing,
                      ),
                      SizedBox(height: 16),
                      
                      // Email (non-editable)
                      _buildNotEditableField('Email', userData['email']),
                      SizedBox(height: 24),

                      // Interests section
                      _buildInterestsList(),
                      SizedBox(height: 24),
                      
                      // Travel Styles section
                      _buildTravelStylesList(),
                      SizedBox(height: 24),
                        
                      // Header for the notification eme
                      Text(
                        'Notification Settings',
                        style: TextStyle(
                          fontSize: 18,
                          fontWeight: FontWeight.bold,
                          color: Colors.blue[800],
                        ),
                      ),

                      SizedBox(height: 16),

                      Row(
                        children: [
                          Expanded(
                            child: _buildEditableField(
                              'Days before travel to notify',
                              _notificationGapController,
                              enabled: _isEditing,
                              keyboardType: TextInputType.number,
                            ),
                          ),

                          SizedBox(width: 16),

                          Icon(Icons.notifications, color: Colors.blue),

                        ],
                      ),
                    ],
                  ),
                ),
              ),
            ),
            
            // Buttons for navigation
            Padding(
              padding: const EdgeInsets.all(16.0),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [

                  // Button to navigate to Travel Plans Page
                  ElevatedButton.icon(
                    icon: Icon(Icons.map),
                    label: Text('Go to Travel Plans'),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: Colors.blue,
                      foregroundColor: Colors.white,
                      padding: EdgeInsets.symmetric(vertical: 14),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(8),
                      ),
                    ),
                    onPressed: () {
                      Navigator.pushNamed(context, '/travelPlans');
                    },
                  ),

                  SizedBox(height: 12),

                  // Button to navigate to Find Similar People Page
                  ElevatedButton.icon(
                    icon: Icon(Icons.people),
                    label: Text('Find Similar People'),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: Colors.blue,
                      foregroundColor: Colors.white,
                      padding: EdgeInsets.symmetric(vertical: 14),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(8),
                      ),
                    ),
                    onPressed: () {
                      Navigator.pushNamed(context, '/findSimilarPeople');
                    },
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  // textFields for data that are editable EDITABLE?!?!?
  Widget _buildEditableField(
    // PARAMETERS:
    String label, // Text sa taas nung input Field
    // Controller for the text
    TextEditingController controller, {
    bool enabled = true, // Will determine if the page is editable
    TextInputType keyboardType = TextInputType.text,
  }) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start, // Children starts sa left

      children: [
        // Unang anak: Label
        Text(
          label,
          style: TextStyle(fontSize: 14, color: Colors.grey[600], fontWeight: FontWeight.w500),
        ),

        SizedBox(height: 4),

        // 2nd anak: TextField
        TextField(
          controller: controller,
          enabled: enabled,
          keyboardType: keyboardType,
          decoration: InputDecoration(

            // BorderCases: https://api.flutter.dev/flutter/material/InputDecoration/border.html
            border: OutlineInputBorder(
              borderRadius: BorderRadius.circular(8),
              borderSide: BorderSide(color: Colors.grey[300]!),
            ),

            enabledBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(8),
              borderSide: BorderSide(color: Colors.grey[300]!),
            ),

            focusedBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(8),
              borderSide: BorderSide(color: Colors.blue, width: 2),
            ),

            disabledBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(8),
              borderSide: BorderSide(color: Colors.grey[200]!),
            ),

            filled: !enabled,
            fillColor: enabled ? null : Colors.grey[100],
            contentPadding: EdgeInsets.symmetric(horizontal: 12, vertical: 12),

          ),
        ),
      ],
    );
  }

  // Builder of field that are not editable
  Widget _buildNotEditableField(String label, String value) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,

      children: [
        // Unang anak: Label
        Text(
          label,
          style: TextStyle(fontSize: 14, color: Colors.grey[600], fontWeight: FontWeight.w500),
        ),

        SizedBox(height: 4),

        // 2nd anak: Container
        Container(
          width: double.infinity,
          padding: EdgeInsets.symmetric(horizontal: 12, vertical: 14),

          decoration: BoxDecoration(
            border: Border.all(color: Colors.grey[300]!),
            borderRadius: BorderRadius.circular(8),
            color: Colors.grey[100],
          ),

          // Content inside
          child: Text(
            value,
            style: TextStyle(fontSize: 16),
          ),
        ),

        // Message to see that the box is not editable
        Padding(
          padding: const EdgeInsets.only(top: 4),
          child: Text(
            'Cannot be changed',
            style: TextStyle(
              fontSize: 12,
              color: Colors.grey[600],
              fontStyle: FontStyle.italic,
            ),
         ),
        ),
      ],
    );
  }
}