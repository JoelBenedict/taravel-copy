import 'dart:typed_data';

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'dart:io';
import 'package:image_picker/image_picker.dart';
import 'package:provider/provider.dart';
import 'package:travel_planning_app/providers/travel_plan_provider.dart';
import 'package:travel_planning_app/providers/user_provider.dart';
import 'package:travel_planning_app/services/notification_service.dart';
import '../common/drawer.dart';
import 'package:flutter/services.dart';

class ProfilePage extends StatefulWidget {
  @override
  _ProfilePageState createState() => _ProfilePageState();
}

class _ProfilePageState extends State<ProfilePage> {
  File? imageFile; // Temporary storage for the local image file
  // Add a new variable to store the decoded profile image
  // Uint8List: https://api.flutter.dev/flutter/dart-typed_data/Uint8List-class.html
  // a list of unsigned 8-bit integers
  Uint8List? _profileImageBytes;
  bool _isEditing = false; // Kung in edit mode ba or not
  late TextEditingController _firstNameController; // Controller for firstName
  late TextEditingController _lastNameController; // Controller for lastName
  late TextEditingController _phoneController; // Controller for phoneNumber
  late TextEditingController
      _notificationGapController; // Controller for notifGap (how many days kineme)

  // FOR PHONE NUMBER VALIDATION KINEME
  String _selectedCountryCode = '+63'; // Default ay PH syempre
  List<String> _countryCodes = [
    '+1', // USA/Canada
    '+44', // UK
    '+61', // Australia
    '+63', // Philippines
    '+65', // Singapore
    '+81', // Japan
    '+82', // South Korea
    '+91', // India
    '+86', // China
    '+33', // France
    '+49', // Germany
    '+39', // Italy
    '+34', // Spain
    '+52', // Mexico
    '+55', // Brazil
    '+60', // Malaysia
    '+66', // Thailand
    '+84', // Vietnam
    '+62', // Indonesia
    '+64' // New Zealand
  ];

  int _pendingNotificationsCount = 0;

  final List<String> _predefinedInterests = [
    'Hiking',
    'Food',
    'Photography',
    'History',
    'Aquatic Activities',
    'Shopping',
    'Wildlife',
    'Stargazing',
    'Architecture',
    'Festivals'
  ];

  final List<String> _predefinedTravelStyles = [
    'Adventure',
    'Luxury',
    'Budget',
    'Educational',
    'Cultural',
    'Beach',
    'Road Trip',
    'Solo',
    'Group',
    'Business'
  ];

  // Initialize each controller with the value galing sa userData
  @override
  void initState() {
    super.initState();
    // Initializing text controllers
    _firstNameController = TextEditingController();
    _lastNameController = TextEditingController();
    _phoneController = TextEditingController();
    _notificationGapController = TextEditingController();

    // Get current user ID and set it in the provider
    final currentUser = FirebaseAuth.instance.currentUser;
    if (currentUser != null) {
      // Using microtask to avoid calling setState during build
      // Future.microtask: https://api.flutter.dev/flutter/dart-async/Future/Future.microtask.html
      // In a short explanation: First finish whatever flutter is doing first, then set the user ID and start loading data"

      // https://stackoverflow.com/questions/63070121/what-is-the-difference-in-calling-future-and-future-microtask-in-flutter
      Future.microtask(() async {
        // setUserId: https://firebase.flutter.dev/docs/analytics/userid/
        // in the Provider!
        // https://stackoverflow.com/questions/73408146/how-to-set-user-id-and-propeties-in-firebase-analytics-flutter
        context.read<UserProvider>().setUserId(currentUser.uid);
        print("User ID: ${currentUser.uid}");
        await _loadProfileImage();

        // Load initial pending notifications count
        await _checkPendingNotifications();
        
        // Check notification permissions after loading
        await _checkNotificationPermissions();

        if (mounted) {
          setState(() {});
        }
      });
    }
  }

  // Loading the profile Image
  Future<void> _loadProfileImage() async {
    final imageBytes = await context.read<UserProvider>().getProfileImage();
    // If there's an existing image in the firebase, set it
    if (imageBytes != null) {
      setState(() {
        _profileImageBytes = imageBytes;
      });
    }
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

  // Parsing yung number input sa country code na +63
  void _parsePhoneNumber(String fullPhoneNumber) {
    if (fullPhoneNumber.isNotEmpty) {
      // If the number already starts with +63, tanggalin yon since ang gusto lang phoneController ay yung number w/o country code
      if (fullPhoneNumber.startsWith(_selectedCountryCode)) {
        _phoneController.text = fullPhoneNumber.substring(3).trim();
      } else {
        // Otherwise, just use the number as is
        _phoneController.text = fullPhoneNumber;
      }
    }
  }

  // Method to show image picker options
  void _showImagePickerOptions() {
    // When clicked, show a modal for the user to select if
    // 1: They want to take a picture
    // 2: They want to select a picture
    // showModalBottomSheet: https://api.flutter.dev/flutter/material/showModalBottomSheet.html
    showModalBottomSheet(
      context: context,
      backgroundColor: const Color.fromARGB(255, 239, 247, 249),
      // For Rounder Corners nung modal
      // RoundRectangleBorder: https://api.flutter.dev/flutter/painting/RoundedRectangleBorder-class.html
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),

      builder: (BuildContext context) {
        return Container(
          padding: const EdgeInsets.all(20),
          child: Column(
            mainAxisSize:
                MainAxisSize.min, // Para yung column ay sakto lang sa children
            children: [
              // Header
              const Text(
                'Change Profile Picture',
                style: TextStyle(
                  fontSize: 20,
                  fontWeight: FontWeight.bold,
                  color: Color.fromARGB(255, 64, 148, 187),
                ),
              ),

              const SizedBox(height: 20),

              // TAKE A PHOTO
              ListTile(
                leading: const Icon(Icons.camera_alt,
                    color: Color.fromARGB(255, 64, 148, 187)),
                title: const Text('Take a Photo'),
                onTap: () async {
                  Navigator.pop(context);
                  final image = await ImagePicker().pickImage(
                    source: ImageSource.camera,
                  );
                  if (image != null) {
                    setState(() {
                      imageFile = File(image.path);
                    });
                    // Upload image to Firestore
                    await _uploadProfileImage(File(image.path));
                  }
                },
              ),

              // SELECT A PHOTO FROM GALLERY
              ListTile(
                leading: const Icon(Icons.photo_library,
                    color: Color.fromARGB(255, 64, 148, 187)),
                title: const Text('Choose from Gallery'),
                onTap: () async {
                  Navigator.pop(context);
                  final image = await ImagePicker().pickImage(
                    source: ImageSource.gallery,
                  );
                  if (image != null) {
                    setState(() {
                      imageFile = File(image.path);
                    });
                    // Upload image to Firestore
                    await _uploadProfileImage(File(image.path));
                  }
                },
              ),

              // If image exists, create a way to delete it
              if (imageFile != null && _profileImageBytes != null)
                ListTile(
                  leading: const Icon(Icons.delete,
                      color: Color.fromARGB(255, 18, 92, 123)),
                  title: const Text('Remove Photo'),
                  onTap: () async {
                    Navigator.pop(context);
                    setState(() {
                      imageFile = null;
                      _profileImageBytes = null;
                    });
                    // Clear the profile image in Firestore
                    await context
                        .read<UserProvider>()
                        .updateUserField('profileImageBase64', null);
                  },
                ),
            ],
          ),
        );
      },
    );
  }

  // Add a method to handle image upload
  Future<void> _uploadProfileImage(File imageFile) async {
    // imageFile = image file that the user selected or taken kung camera ginamit
    try {
      // Show loading indicator
      showDialog(
        context: context,
        barrierDismissible:
            false, // user can;t dismiss the dialog ket mag tap outside
        builder: (BuildContext context) {
          return const Center(
            child: CircularProgressIndicator(), //Loading
          );
        },
      );

      // Uploading the image
      String result =
          await context.read<UserProvider>().uploadProfileImage(imageFile);

      // Close loading indicator na screen
      Navigator.pop(context);

      // Reload the profile image
      // After saving the image to Firestore
      // Kunin yung updated data sa firestore
      // Convert it to binary
      // Display the new Image
      // Done para makita agad ni user yung changes, kanina kasi ayaw like need pang logout then login
      await _loadProfileImage();
    } catch (e) {
      // Close loading indicator
      Navigator.pop(context);

      // Show error message
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Failed to update profile image: $e'),
        ),
      );
    }
  }

  // Method to save edited user data (Updated version)
  void _saveUserData(Map<String, dynamic> userData) async {
    try {
      final userProvider = context.read<UserProvider>();
      final travelPlanProvider = context.read<TravelPlanProvider>();

      // Combine country code with phone number
      String fullPhoneNumber = '+63' + _phoneController.text;

      // Get the new notification gap
      int newNotificationGap = int.tryParse(_notificationGapController.text) ?? 3;
      
      // Check if notification gap has changed
      bool notificationGapChanged = (userData['notificationGap'] ?? 3) != newNotificationGap;

      // Creating a Map of attributes na updateable
      Map<String, dynamic> updatedFields = {
        'firstName': _firstNameController.text,
        'lastName': _lastNameController.text,
        'phoneNumber': fullPhoneNumber,
        'notificationGap': newNotificationGap,
        'isPublic': userData['isPublic'] ?? true,
      };

      // Updating all fields
      await userProvider.updateMultipleFields(updatedFields);

      // If notification gap changed, reschedule all notifications
      if (notificationGapChanged) {
        await travelPlanProvider.rescheduleNotifications();
        
        // Show a snackbar for the user to know that editing is done, AND NOTIF RESCHED
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: const Row(
              children: [
                Icon(Icons.notifications, color: Colors.white),
                SizedBox(width: 12),
                Expanded(
                  child: Text('Profile updated and notifications rescheduled!'),
                ),
              ],
            ),

            // Adding Design for the snackBar
            backgroundColor: const Color.fromARGB(255, 37, 137, 152),
            duration: const Duration(seconds: 3),
            behavior: SnackBarBehavior.floating,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(10),
            ),
          ),
        );
      } else {
        // Show regular success message
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: const Row(
              children: [
                Icon(Icons.check_circle, color: Colors.white),
                SizedBox(width: 12),
                Text('Profile updated successfully!'),
              ],
            ),
            backgroundColor: const Color.fromARGB(255, 37, 137, 152),
            duration: const Duration(seconds: 3),
            behavior: SnackBarBehavior.floating,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(10),
            ),
          ),
        );
      }

      setState(() {
        _isEditing = false;
      });

    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Failed to update profile: $e')),
      );
    }
  }

// Method to show dialog for adding new interest
  void _AddInterestDialog() {
    // List of interests to be selected
    List<String> selectedInterests = [];

    showDialog(
        context: context,
        builder: (BuildContext context) {
          // AlertDialog: https://api.flutter.dev/flutter/material/AlertDialog-class.html
          return StatefulBuilder(
            builder: (BuildContext context, StateSetter setModalState) {
              return AlertDialog(
                // https://stackoverflow.com/questions/53683429/flutter-change-dialog-background-color
                backgroundColor: Colors.white,
                // Header for the typing field
                title: const Row(
                  children: [
                    Icon(Icons.interests,
                        color: Color.fromARGB(255, 37, 137, 152)),
                    SizedBox(width: 10),
                    Text('Add Interests'),
                  ],
                ),
                // TextField for User Inputs na ito
                content: Container(
                  width: double.maxFinite,
                  child: GridView.builder(
                    shrinkWrap: true,
                    physics: const NeverScrollableScrollPhysics(),
                    itemCount: _predefinedInterests.length,
                    gridDelegate:
                        const SliverGridDelegateWithFixedCrossAxisCount(
                      crossAxisCount: 2,
                      mainAxisSpacing: 8,
                      crossAxisSpacing: 8,
                      childAspectRatio: 3,
                    ),
                    itemBuilder: (context, index) {
                      final interest = _predefinedInterests[index];
                      final isSelected = selectedInterests.contains(interest);

                      // AnimatedContainer: https://api.flutter.dev/flutter/widgets/AnimatedContainer-class.html
                      // Used to animate the changes in the container
                      return AnimatedContainer(
                        duration: const Duration(milliseconds: 200),
                        curve: Curves.easeInOut, // Animation curve
                        transform: isSelected // Transform property
                            ? (Matrix4.identity()..scale(1.03))
                            : Matrix4.identity(),
                        decoration: BoxDecoration(
                          borderRadius: BorderRadius.circular(20),
                          border: isSelected
                              ? Border.all(
                                  color: const Color.fromRGBO(53, 214, 237, 1),
                                  width: 2,
                                )
                              : Border.all(color: Colors.transparent),
                          boxShadow: isSelected
                              ? [
                                  BoxShadow(
                                    color: Colors.teal.withOpacity(0.3),
                                    blurRadius: 8,
                                    offset: const Offset(0, 3),
                                  )
                                ]
                              : [],
                          color:
                              isSelected ? Colors.blue[50] : Colors.grey[100],
                        ),
                        child: InkWell(
                          borderRadius: BorderRadius.circular(20),
                          // onTap event
                          onTap: () {
                            setModalState(() {
                              // toggle the selection
                              if (isSelected) {
                                selectedInterests.remove(interest);
                              } else {
                                selectedInterests.add(interest);
                              }
                            });
                          },
                          child: Center(
                            child: Row(
                              mainAxisAlignment: MainAxisAlignment.center,
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                // AnimatedOpacity: https://api.flutter.dev/flutter/widgets/AnimatedOpacity-class.html
                                // Used to animate the opacity of the check icon
                                AnimatedOpacity(
                                  opacity: isSelected ? 1.0 : 0.0,
                                  duration: const Duration(milliseconds: 200),
                                  child: const Icon(Icons.check_circle,
                                      color: Color.fromARGB(255, 37, 137, 152),
                                      size: 18),
                                ),
                                if (isSelected) const SizedBox(width: 6),
                                // display interest name
                                Text(
                                  interest,
                                  style: TextStyle(
                                    color: isSelected
                                        ? const Color.fromARGB(
                                            255, 37, 137, 152)
                                        : Colors.grey[800],
                                    fontWeight: isSelected
                                        ? FontWeight.bold
                                        : FontWeight.normal,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
                      );
                    },
                  ),
                ),
                // Button to Cancel Editing
                actions: [
                  TextButton(
                    onPressed: () => Navigator.pop(context),
                    child: const Text('CANCEL'),
                  ),
                  // Button to add interest
                  ElevatedButton(
                    onPressed: () async {
                      if (selectedInterests.isNotEmpty) {
                        for (final interest in selectedInterests) {
                          await context
                              .read<UserProvider>()
                              .addInterest(interest);
                        }
                      }
                      Navigator.pop(context);
                    },
                    // Styling the button for Add Interest
                    style: ElevatedButton.styleFrom(
                      backgroundColor: const Color.fromARGB(255, 37, 137, 152),
                      foregroundColor: Colors.white,
                    ),
                    child: const Text('ADD SELECTED'),
                  ),
                ],
              );
            },
          );
        });
  }

  // Method to show dialog for adding new travel style
  void _AddTravelStyleDialog() {
    // List of travel styles to be selected
    List<String> selectedStyles = [];

    showDialog(
        context: context,
        builder: (BuildContext context) {
          // AlertDialog: https://api.flutter.dev/flutter/material/AlertDialog-class.html
          return StatefulBuilder(
            builder: (BuildContext context, StateSetter setModalState) {
              return AlertDialog(
                // https://stackoverflow.com/questions/53683429/flutter-change-dialog-background-color
                backgroundColor: Colors.white,
                // Header for the typing field
                title: const Row(
                  children: [
                    Icon(Icons.luggage,
                        color: Color.fromARGB(255, 37, 137, 152)),
                    SizedBox(width: 10),
                    Text('Add Travel Styles'),
                  ],
                ),
                // TextField for User Inputs na ito
                content: Container(
                  width: double.maxFinite,
                  child: GridView.builder(
                    shrinkWrap: true,
                    physics: const NeverScrollableScrollPhysics(),
                    itemCount: _predefinedTravelStyles.length,
                    gridDelegate:
                        const SliverGridDelegateWithFixedCrossAxisCount(
                      crossAxisCount: 2,
                      mainAxisSpacing: 8,
                      crossAxisSpacing: 8,
                      childAspectRatio: 3,
                    ),
                    itemBuilder: (context, index) {
                      final style = _predefinedTravelStyles[index];
                      final isSelected = selectedStyles.contains(style);

                      // AnimatedContainer: https://api.flutter.dev/flutter/widgets/AnimatedContainer-class.html
                      // animate changes in container
                      return AnimatedContainer(
                        duration: const Duration(milliseconds: 200),
                        curve: Curves.easeInOut, // Animation curve
                        transform: isSelected // Transform property
                            ? (Matrix4.identity()..scale(1.03))
                            : Matrix4.identity(),
                        decoration: BoxDecoration(
                          borderRadius: BorderRadius.circular(20),
                          border: isSelected
                              ? Border.all(
                                  color: const Color.fromRGBO(53, 214, 237, 1),
                                  width: 2,
                                )
                              : Border.all(color: Colors.transparent),
                          // create a shadow effect
                          boxShadow: isSelected
                              ? [
                                  BoxShadow(
                                    color: Colors.teal.withOpacity(0.3),
                                    blurRadius: 8,
                                    offset: const Offset(0, 3),
                                  )
                                ]
                              : [],
                          color:
                              isSelected ? Colors.blue[50] : Colors.grey[100],
                        ),
                        child: InkWell(
                          borderRadius: BorderRadius.circular(20),
                          // onTap event
                          onTap: () {
                            setModalState(() {
                              // toggle the selection
                              if (isSelected) {
                                selectedStyles.remove(style);
                              } else {
                                selectedStyles.add(style);
                              }
                            });
                          },
                          child: Center(
                            child: Row(
                              mainAxisAlignment: MainAxisAlignment.center,
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                // AnimatedOpacity: https://api.flutter.dev/flutter/widgets/AnimatedOpacity-class.html
                                // animate the opacity of the check icon
                                AnimatedOpacity(
                                  opacity: isSelected ? 1.0 : 0.0,
                                  duration: const Duration(milliseconds: 200),
                                  child: const Icon(Icons.check_circle,
                                      color: Color.fromARGB(255, 37, 137, 152),
                                      size: 18),
                                ),
                                if (isSelected) const SizedBox(width: 6),
                                // display travel style name
                                Text(
                                  style,
                                  style: TextStyle(
                                    color: isSelected
                                        ? const Color.fromARGB(
                                            255, 37, 137, 152)
                                        : Colors.grey[800],
                                    fontWeight: isSelected
                                        ? FontWeight.bold
                                        : FontWeight.normal,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
                      );
                    },
                  ),
                ),
                // Button to Cancel Editing
                actions: [
                  TextButton(
                    onPressed: () => Navigator.pop(context),
                    child: const Text('CANCEL'),
                  ),
                  // Button to add interest
                  ElevatedButton(
                    onPressed: () async {
                      if (selectedStyles.isNotEmpty) {
                        for (final style in selectedStyles) {
                          await context
                              .read<UserProvider>()
                              .addTravelStyle(style);
                        }
                      }
                      Navigator.pop(context);
                    },
                    // Styling the button for Add Interest
                    style: ElevatedButton.styleFrom(
                      backgroundColor: const Color.fromARGB(255, 37, 137, 152),
                      foregroundColor: Colors.white,
                    ),
                    child: const Text('ADD SELECTED'),
                  ),
                ],
              );
            },
          );
        });
  }

  // Widget to display user interests
  Widget _buildInterestsList(List<dynamic> interests) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // Title
        const Row(
          children: [
            Icon(Icons.interests,
                size: 18, color: Color.fromARGB(255, 37, 137, 152)),
            SizedBox(width: 6),
            Text(
              'Interests',
              style: TextStyle(
                fontSize: 16,
                color: Color.fromARGB(255, 37, 137, 152),
                fontWeight: FontWeight.w600,
              ),
            ),
          ],
        ),

        const SizedBox(height: 12),

        Wrap(
          spacing: 8,
          runSpacing: 8,
          children: List.generate(
            // Creates a list of Chip Widgets
            interests.length,
            // Chip: https://api.flutter.dev/flutter/material/Chip-class.html

            (index) => Chip(
              backgroundColor: Colors.blue[50],
              side: BorderSide(color: Colors.blue[100]!),
              elevation: 1,
              shadowColor: Colors.blue[200],
              // CircleAvatar: https://api.flutter.dev/flutter/material/CircleAvatar-class.html
              avatar: CircleAvatar(
                backgroundColor: Colors.blue[100],
                child: const Icon(
                  Icons.star,
                  size: 12,
                  color: Color.fromARGB(255, 37, 137, 152),
                ),
              ),

              label: Text(
                interests[index],
                style: const TextStyle(
                  color: Color.fromARGB(255, 37, 137, 152),
                  fontWeight: FontWeight.w500,
                ),
              ),
              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),

              // Button to delete an interest
              deleteIcon: _isEditing
                  ? Container(
                      decoration: BoxDecoration(
                        color: Colors.red[50],
                        shape: BoxShape.circle,
                      ),
                      child:
                          Icon(Icons.close, size: 16, color: Colors.red[700]),
                    )
                  : null,
              onDeleted: _isEditing
                  ? () async {
                      final interest = interests[index];
                      await context
                          .read<UserProvider>()
                          .removeInterest(interest);
                    }
                  : null,
            ),
          )..add(
              // Appedning of one more widget, which is the ActionChip nga
              // When editing, add an actionChip for users to add their interests
              // ActionChip: https://api.flutter.dev/flutter/material/ActionChip-class.html
              _isEditing
                  ? ActionChip(
                      avatar: Container(
                        padding: const EdgeInsets.all(4),
                        decoration: const BoxDecoration(
                          shape: BoxShape.circle,
                          color: Color.fromARGB(255, 37, 137, 152),
                        ),
                        child: const Icon(Icons.add,
                            color: Colors.white, size: 12),
                      ),
                      backgroundColor: Colors.blue[50],
                      side: BorderSide(color: Colors.blue[100]!),
                      elevation: 2,
                      shadowColor: Colors.blue[200],
                      label: const Text(
                        'Add Interest',
                        style: TextStyle(
                          color: Color.fromARGB(255, 37, 137, 152),
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      onPressed: () {
                        _AddInterestDialog();
                      },
                    )
                  : const SizedBox.shrink(),
            ),
        ),
      ],
    );
  }

  // Widget to display travel styles
  Widget _buildTravelStylesList(List<dynamic> travelStyles) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // Title
        const Row(
          children: [
            Icon(Icons.luggage,
                size: 18, color: Color.fromARGB(255, 37, 137, 152)),
            SizedBox(width: 6),
            Text(
              'Travel Styles',
              style: TextStyle(
                  fontSize: 16,
                  color: Color.fromARGB(255, 37, 137, 152),
                  fontWeight: FontWeight.w600),
            ),
          ],
        ),

        const SizedBox(height: 12),

        Wrap(
          spacing: 8,
          runSpacing: 8,
          children: List.generate(
            // Creates a list of Chip Widgets
            travelStyles.length,
            // Chip: https://api.flutter.dev/flutter/material/Chip-class.html

            (index) => Chip(
              backgroundColor: Colors.blue[50],
              side: BorderSide(color: Colors.blue[100]!),
              elevation: 1,
              shadowColor: Colors.blue[200],
              // CircleAvatar: https://api.flutter.dev/flutter/material/CircleAvatar-class.html
              avatar: CircleAvatar(
                backgroundColor: Colors.blue[100],
                child: const Icon(
                  Icons.airplanemode_active,
                  size: 12,
                  color: Color.fromARGB(255, 37, 137, 152),
                ),
              ),

              label: Text(
                travelStyles[index],
                style: const TextStyle(
                  color: Color.fromARGB(255, 37, 137, 152),
                  fontWeight: FontWeight.w500,
                ),
              ),
              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),

              // Button to delete an interest
              deleteIcon: _isEditing
                  ? Container(
                      decoration: BoxDecoration(
                        color: Colors.red[50],
                        shape: BoxShape.circle,
                      ),
                      child:
                          Icon(Icons.close, size: 16, color: Colors.red[700]),
                    )
                  : null,
              onDeleted: _isEditing
                  ? () async {
                      final style = travelStyles[index];
                      await context
                          .read<UserProvider>()
                          .removeTravelStyle(style);
                    }
                  : null,
            ),
          )..add(
              // Appedning of one more widget, which is the ActionChip nga
              // When editing, add an actionChip for users to add their interests
              // ActionChip: https://api.flutter.dev/flutter/material/ActionChip-class.html
              _isEditing
                  ? ActionChip(
                      avatar: Container(
                        padding: const EdgeInsets.all(4),
                        decoration: const BoxDecoration(
                          shape: BoxShape.circle,
                          color: Color.fromARGB(255, 37, 137, 152),
                        ),
                        child: const Icon(Icons.add,
                            color: Colors.white, size: 12),
                      ),
                      backgroundColor: Colors.blue[50],
                      side: BorderSide(color: Colors.blue[100]!),
                      elevation: 2,
                      shadowColor: Colors.blue[200],
                      label: const Text(
                        'Add Travel Style',
                        style: TextStyle(
                          color: Color.fromARGB(255, 37, 137, 152),
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      onPressed: () {
                        _AddTravelStyleDialog();
                      },
                    )
                  : const SizedBox.shrink(),
            ),
        ),
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    // Get the user stream from the provider
    Stream<QuerySnapshot> userStream = context.watch<UserProvider>().user;
    // Yung watch method, pinarerebuild nya yung widgets whenver there are streap updates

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
                  child: Builder(
                    builder: (context) => IconButton(
                      icon: const Icon(Icons.menu, color: Colors.white),
                      onPressed: () => Scaffold.of(context).openDrawer(),
                    ),
                  ),
                ),
                Text(
                  'Profile Page',
                  style: GoogleFonts.poppins(
                    fontSize: 24,
                    fontWeight: FontWeight.w700,
                    color: Colors.white,
                  ),
                ),
                Align(
                  alignment: Alignment.centerRight,
                  child: Padding(
                    padding: const EdgeInsets.only(right: 12.0),
                    child: StreamBuilder<QuerySnapshot>(
                      stream: userStream,
                      builder: (context, snapshot) {
                        if (snapshot.connectionState ==
                                ConnectionState.waiting ||
                            !snapshot.hasData) {
                          return const SizedBox();
                        }
                        // Upper Right Icon to know if the profile fage is editable or not.
                        return IconButton(
                          icon: Icon(
                            _isEditing
                                ? Icons.save_rounded
                                : Icons.edit_rounded,
                            color: Colors.white,
                          ),
                          onPressed: () {
                            if (_isEditing) {
                              // If in edit mode, save the data
                              if (snapshot.data!.docs.isNotEmpty) {
                                final userData = snapshot.data!.docs.first
                                    .data() as Map<String, dynamic>;
                                _saveUserData(userData);
                              }
                            } else {
                              // Enter edit mode slayy
                              setState(() {
                                _isEditing = true;
                              });
                            }
                          },
                          tooltip: _isEditing
                              ? 'Save Profile'
                              : 'Edit Profile', // To show kung para san yung button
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

      drawer: const DrawerComponent(),
      // BODY
      body: StreamBuilder<QuerySnapshot>(
        stream: userStream,
        builder: (context, snapshot) {
          // Handling sa Stream States
          // Error Found
          if (snapshot.hasError) {
            return Center(child: Text("Error encountered! ${snapshot.error}"));
            // Loading kineme
          } else if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
            // Empty
          } else if (!snapshot.hasData || snapshot.data!.docs.isEmpty) {
            return const Center(child: Text("No User Data Found"));
          }

          // Get the user data from the first document
          final doc = snapshot.data!.docs.first;
          final userData = doc.data() as Map<String, dynamic>;

          // Set text controller values
          _firstNameController.text = userData['firstName'] ?? '';
          _lastNameController.text = userData['lastName'] ?? '';

          if (userData['phoneNumber'] != null &&
              userData['phoneNumber'].toString().isNotEmpty) {
            _parsePhoneNumber(userData['phoneNumber']);
          } else {
            _phoneController.text = '';
          }

          _notificationGapController.text =
              (userData['notificationGap'] ?? 3).toString();

          // Get interests and travel styles
          List<dynamic> interests = userData['interests'] ?? [];
          List<dynamic> travelStyles = userData['travelStyles'] ?? [];

          return SingleChildScrollView(
            child: Column(
              children: [
                // Icon for Profile Picture
                Container(
                  // Gradienting the background of the AVATAR
                  // https://stackoverflow.com/questions/50412484/gradient-background-on-flutter-appbar
                  decoration: const BoxDecoration(
                    gradient: LinearGradient(
                      begin: Alignment.topRight,
                      colors: [
                        Color.fromRGBO(53, 214, 237, 1.000),
                        Color.fromRGBO(101, 221, 239, 1.000),
                        Color.fromRGBO(122, 229, 245, 1.000),
                        Color.fromRGBO(151, 235, 244, 1.000),
                        Color.fromRGBO(201, 246, 255, 1.000),
                      ],
                    ),
                  ),

                  padding: const EdgeInsets.symmetric(vertical: 32),

                  // AVATAR IN THE MIDDLE
                  child: Center(
                    child: Stack(
                      children: [
                        GestureDetector(
                          // onTap, give the user the option to select image, or take image.
                          onTap: _isEditing ? _showImagePickerOptions : null,
                          // CircleAvatar: https://api.flutter.dev/flutter/material/CircleAvatar-class.html
                          child: CircleAvatar(
                            radius: 60,
                            backgroundColor: Colors.white,

                            // if merong profileImage, set it, otherwise, check if may imageFile
                            backgroundImage: _profileImageBytes != null
                                // MemoryImage: https://api.flutter.dev/flutter/painting/MemoryImage-class.html
                                // Decodes the given Uint8List buffer as an image
                                // Used for loading images from a remote URL
                                ? MemoryImage(_profileImageBytes!)
                                // if may imageFile, set it, otherwise, set it to null
                                : (imageFile != null
                                    ? FileImage(imageFile!)
                                    : null) as ImageProvider?,

                            // casting of as ImageProvider? since the backgroundImage property expects an ImageProvider
                            // With the conditions, it can be a networkImage, fileImage, or null
                            // This cast tells the dart compiler na kung anuman ung result of this expression,
                            // it will treated as ImageProvider

                            // if imageFile == null, just put initials inside the circle
                            child: (_profileImageBytes == null &&
                                    imageFile == null)
                                ? Text(
                                    userData['firstName'] != null &&
                                            userData['lastName'] != null
                                        ? '${userData['firstName'][0]}${userData['lastName'][0]}'
                                        : '',
                                    style: const TextStyle(
                                      fontSize: 40,
                                      color:
                                          Color.fromRGBO(53, 214, 237, 1.000),
                                      fontWeight: FontWeight.bold,
                                    ),
                                  )
                                : null,
                          ),
                        ),

                        // If Editing, create a small icon of camera
                        if (_isEditing)
                          // Positioned: https://api.flutter.dev/flutter/widgets/Positioned-class.html
                          Positioned(
                            right: 0,
                            bottom: 0,

                            // Container for the Icon Button
                            child: Container(
                              decoration: BoxDecoration(
                                color: const Color.fromARGB(255, 70, 164, 183),
                                shape: BoxShape.circle,
                                border:
                                    Border.all(color: Colors.white, width: 2),
                                boxShadow: const [
                                  BoxShadow(
                                    color: Colors.black38,
                                    blurRadius: 6,
                                    offset: Offset(0, 2),
                                  ),
                                ],
                              ),

                              // IconButton for camera
                              child: IconButton(
                                icon: const Icon(Icons.camera_alt),
                                color: Colors.white,
                                iconSize: 20,
                                padding: const EdgeInsets.all(8),
                                constraints: const BoxConstraints(),
                                onPressed: _showImagePickerOptions,
                                tooltip: "Set profile picture",
                              ),
                            ),
                          ),
                      ],
                    ),
                  ),
                ),

                // User details section
                Padding(
                  padding: const EdgeInsets.all(16.0),
                  // Card: https://api.flutter.dev/flutter/material/Card-class.html
                  child: Card(
                    elevation: 4,
                    shadowColor: Colors.black26,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(16),
                    ),
                    child: Padding(
                      padding: const EdgeInsets.all(20.0),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          // Header of the Infos
                          const Row(
                            children: [
                              Icon(Icons.person,
                                  color: Color.fromARGB(255, 37, 137, 152)),
                              SizedBox(width: 10),
                              Text(
                                'Personal Information',
                                style: TextStyle(
                                  fontSize: 18,
                                  fontWeight: FontWeight.bold,
                                  color: Color.fromARGB(255, 37, 137, 152),
                                ),
                              ),
                            ],
                          ),

                          const SizedBox(height: 20),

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
                              const SizedBox(width: 16),
                              Expanded(
                                child: _buildEditableField(
                                  'Last Name',
                                  _lastNameController,
                                  enabled: _isEditing,
                                ),
                              ),
                            ],
                          ),

                          const SizedBox(height: 20),

                          // Username (not editable)
                          _buildNotEditableField(
                              'Username', userData['userName'] ?? ''),
                          const SizedBox(height: 20),

                          // Phone Number
                          _buildPhoneFieldWithCountryCode(_isEditing),

                          const SizedBox(height: 20),

                          // Email (non-editable)
                          _buildNotEditableField(
                              'Email', userData['email'] ?? ''),

                          // Divider : https://api.flutter.dev/flutter/material/Divider-class.html
                          Divider(
                              height: 40,
                              thickness: 1,
                              color: Colors.grey[200]),

                          // Interests section
                          _buildInterestsList(interests),

                          Divider(
                              height: 40,
                              thickness: 1,
                              color: Colors.grey[200]),

                          // Travel Styles section
                          _buildTravelStylesList(travelStyles),

                          Divider(
                              height: 40,
                              thickness: 1,
                              color: Colors.grey[200]),

                          // Header for the notification eme
                          const Row(
                            children: [
                              Icon(Icons.notifications,
                                  color: Color.fromARGB(255, 37, 137, 152)),
                              SizedBox(width: 10),
                              Text(
                                'Notification Settings',
                                style: TextStyle(
                                  fontSize: 18,
                                  fontWeight: FontWeight.bold,
                                  color: Color.fromARGB(255, 37, 137, 152),
                                ),
                              ),
                            ],
                          ),

                          const SizedBox(height: 20),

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
                              const SizedBox(width: 16),
                              GestureDetector(
                                onTap: _checkPendingNotifications,
                                child: Container(
                                  padding: const EdgeInsets.all(12),
                                  decoration: BoxDecoration(
                                    color: Colors.blue[50],
                                    borderRadius: BorderRadius.circular(12),
                                    border: Border.all(
                                      color: const Color.fromARGB(255, 37, 137, 152),
                                      width: 1,
                                    ),
                                  ),
                                  child: Column(
                                    children: [
                                      const Icon(
                                        Icons.notifications_active,
                                        color: Color.fromARGB(255, 37, 137, 152),
                                        size: 28,
                                      ),
                                      const SizedBox(height: 4),
                                      Text(
                                        '$_pendingNotificationsCount',
                                        style: const TextStyle(
                                          fontWeight: FontWeight.bold,
                                          color: Color.fromARGB(255, 37, 137, 152),
                                          fontSize: 16,
                                        ),
                                      ),
                                      const Text(
                                        'pending',
                                        style: TextStyle(
                                          color: Color.fromARGB(255, 37, 137, 152),
                                          fontSize: 10,
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                              ),
                            ],
                          ),

                          const SizedBox(height: 12),

                          // Add this helper text
                          Text(
                            'Tap the notification icon to check pending notifications',
                            style: TextStyle(
                              fontSize: 12,
                              color: Colors.grey[600],
                              fontStyle: FontStyle.italic,
                            ),
                          ),

                          const SizedBox(height: 20),

                          // PRIVACY SETTINGS
                          const Row(
                            children: [
                              Icon(Icons.privacy_tip,
                                  color: Color.fromARGB(255, 37, 137, 152)),
                              SizedBox(width: 10),
                              Text(
                                'Privacy Settings',
                                style: TextStyle(
                                  fontSize: 18,
                                  fontWeight: FontWeight.bold,
                                  color: Color.fromARGB(255, 37, 137, 152),
                                ),
                              ),
                            ],
                          ),

                          const SizedBox(height: 20),

                          // Public/Private profile toggle
                          Row(
                            children: [
                              Expanded(
                                // TEXTS SA LEFT
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    const Text(
                                      'Profile Visibility',
                                      style: TextStyle(
                                        fontSize: 14,
                                        color:
                                            Color.fromARGB(255, 37, 137, 152),
                                        fontWeight: FontWeight.w500,
                                      ),
                                    ),
                                    const SizedBox(height: 8),
                                    Text(
                                      userData['isPublic'] ?? true
                                          ? 'Your profile is visible to other users'
                                          : 'Your profile is private',
                                      style: TextStyle(
                                        fontSize: 16,
                                        color: Colors.grey[800],
                                      ),
                                    ),
                                  ],
                                ),
                              ),

                              // SWITCH SA RIGHT
                              Switch(
                                value: userData['isPublic'] ?? true,
                                onChanged: _isEditing
                                    ? (value) async {
                                        await context
                                            .read<UserProvider>()
                                            .updateUserField('isPublic', value);
                                      }
                                    : null,
                                activeColor:
                                    const Color.fromARGB(255, 37, 137, 152),
                                activeTrackColor: Colors.blue[100],
                              ),
                            ],
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              ],
            ),
          );
        },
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
          style: const TextStyle(
              fontSize: 14,
              color: Color.fromARGB(255, 37, 137, 152),
              fontWeight: FontWeight.w500),
        ),

        const SizedBox(height: 8),

        // 2nd anak: TextField
        TextField(
          controller: controller,
          enabled: enabled,
          keyboardType: keyboardType,
          style: TextStyle(
            fontSize: 16,
            color: Colors.grey[800],
          ),
          decoration: InputDecoration(
            // BorderCases: https://api.flutter.dev/flutter/material/InputDecoration/border.html
            border: OutlineInputBorder(
              borderRadius: BorderRadius.circular(12),
              borderSide: BorderSide(color: Colors.blue[200]!),
            ),

            enabledBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(12),
              borderSide: BorderSide(color: Colors.blue[200]!),
            ),

            focusedBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(12),
              borderSide: BorderSide(color: Colors.blue[700]!, width: 2),
            ),

            disabledBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(12),
              borderSide: BorderSide(color: Colors.grey[300]!),
            ),

            filled: true,
            fillColor: enabled ? Colors.blue[50] : Colors.grey[100],
            contentPadding:
                const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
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
          style: const TextStyle(
              fontSize: 14,
              color: Color.fromARGB(255, 37, 137, 152),
              fontWeight: FontWeight.w500),
        ),

        const SizedBox(height: 8),

        // 2nd anak: Container
        Container(
          width: double.infinity,
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),

          decoration: BoxDecoration(
            border: Border.all(color: Colors.grey[300]!),
            borderRadius: BorderRadius.circular(12),
            color: Colors.grey[100],
          ),

          // Content inside
          child: Row(
            children: [
              Text(
                value,
                style: TextStyle(
                  fontSize: 16,
                  color: Colors.grey[800],
                ),
              ),
              // Spacer: https://api.flutter.dev/flutter/widgets/Spacer-class.html
              const Spacer(),
              Icon(
                label == 'Email' ? Icons.email : Icons.person,
                color: Colors.grey[400],
                size: 18,
              ),
            ],
          ),
        ),

        // Message to see that the box is not editable
        Padding(
          padding: const EdgeInsets.only(top: 6, left: 4),
          child: Row(
            children: [
              Icon(
                Icons.info_outline,
                size: 12,
                color: Colors.grey[500],
              ),
              const SizedBox(width: 4),
              Text(
                'Cannot be changed',
                style: TextStyle(
                  fontSize: 12,
                  color: Colors.grey[500],
                  fontStyle: FontStyle.italic,
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }

  // Widget para sa phone input na may +63 sa gilid
  Widget _buildPhoneFieldWithCountryCode(bool enabled) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // Unang anak: Label
        const Text(
          'Phone Number',
          style: TextStyle(
            fontSize: 14,
            color: Color.fromARGB(255, 37, 137, 152),
            fontWeight: FontWeight.w500,
          ),
        ),

        const SizedBox(height: 8),

        Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Container of +63
            Container(
              height: 48,
              padding: const EdgeInsets.symmetric(horizontal: 12),
              decoration: BoxDecoration(
                border: Border.all(
                  color: enabled ? Colors.blue[200]! : Colors.grey[300]!,
                ),
                borderRadius: const BorderRadius.only(
                  topLeft: Radius.circular(12),
                  bottomLeft: Radius.circular(12),
                ),
                color: enabled ? Colors.blue[50] : Colors.grey[100],
              ),

              // Center the +63 text vertically
              child: Center(
                child: Text(
                  '+63',
                  style: TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.w500,
                    color: enabled ? Colors.grey[800] : Colors.grey[600],
                  ),
                ),
              ),
            ),

            // Phone number field
            Expanded(
              child: TextField(
                controller: _phoneController,
                enabled: enabled,
                keyboardType: TextInputType.phone,
                // Para numbers lang
                inputFormatters: [
                  FilteringTextInputFormatter.digitsOnly,
                ],

                style: TextStyle(
                  fontSize: 16,
                  color: Colors.grey[800],
                ),

                decoration: InputDecoration(
                  hintText: 'Phone number',
                  border: OutlineInputBorder(
                    borderRadius: const BorderRadius.only(
                      topRight: Radius.circular(12),
                      bottomRight: Radius.circular(12),
                    ),
                    borderSide: BorderSide(color: Colors.blue[200]!),
                  ),

                  // BorderCases: https://api.flutter.dev/flutter/material/InputDecoration/border.html
                  enabledBorder: OutlineInputBorder(
                    borderRadius: const BorderRadius.only(
                      topRight: Radius.circular(12),
                      bottomRight: Radius.circular(12),
                    ),
                    borderSide: BorderSide(color: Colors.blue[200]!),
                  ),

                  focusedBorder: OutlineInputBorder(
                    borderRadius: const BorderRadius.only(
                      topRight: Radius.circular(12),
                      bottomRight: Radius.circular(12),
                    ),
                    borderSide: BorderSide(color: Colors.blue[700]!, width: 2),
                  ),

                  disabledBorder: OutlineInputBorder(
                    borderRadius: const BorderRadius.only(
                      topRight: Radius.circular(12),
                      bottomRight: Radius.circular(12),
                    ),
                    borderSide: BorderSide(color: Colors.grey[300]!),
                  ),

                  filled: true,
                  fillColor: enabled ? Colors.blue[50] : Colors.grey[100],
                  contentPadding:
                      const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
                ),
              ),
            ),
          ],
        ),

        // Showing a format na pwedeng sundan ni user
        if (enabled)
          const Padding(
            padding: EdgeInsets.only(top: 6, left: 4),
            child: Text(
              'Enter number without the country code (e.g. 9123456789)',
              style: TextStyle(
                fontSize: 12,
                color: Color.fromARGB(255, 39, 164, 206),
                fontStyle: FontStyle.italic,
              ),
            ),
          ),
      ],
    );
  }

  Future<void> _checkPendingNotifications() async {
  try {
    final pending = await NotificationService.getPendingNotifications();
    setState(() {
      _pendingNotificationsCount = pending.length;
    });
    
    // SHOWING ALL NOTIFICATION INFO
    if (mounted) {
      showDialog(
        context: context,
        builder: (BuildContext context) {

          return AlertDialog(
            // HEADER
            title: Row(
              children: [
                const Icon(Icons.notifications_active, 
                    color: Color.fromARGB(255, 37, 137, 152)),
                const SizedBox(width: 10),
                const Text('Notification Status'),
              ],
            ),

            content: SingleChildScrollView(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [

                  Text(
                    'Pending Notifications: $_pendingNotificationsCount',
                    style: const TextStyle(
                      fontWeight: FontWeight.bold,
                      fontSize: 16,
                    ),
                  ),

                  const SizedBox(height: 16),

                  // EMPTY PENDING NOTIFS
                  if (pending.isEmpty)
                    const Text(
                      'No notifications are currently scheduled.',
                      style: TextStyle(color: Colors.grey),
                    )

                  else
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [

                        const Text(
                          'Scheduled notifications:',
                          style: TextStyle(fontWeight: FontWeight.w500),
                        ),

                        const SizedBox(height: 8),

                        ...pending.take(5).map((notification) => Padding(
                          padding: const EdgeInsets.only(bottom: 8),
                          child: Container(
                            padding: const EdgeInsets.all(8),
                            decoration: BoxDecoration(
                              color: Colors.blue[50],
                              borderRadius: BorderRadius.circular(8),
                              border: Border.all(color: Colors.blue[200]!),
                            ),

                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [

                                Text(
                                  notification.title ?? 'No title',
                                  style: const TextStyle(fontWeight: FontWeight.bold),
                                ),

                                Text(
                                  notification.body ?? 'No body',
                                  style: TextStyle(color: Colors.grey[700]),
                                ),

                              ],
                            ),
                          ),
                        )),

                        // KUNG MAS MARAMI SA 5, AND MORE NA LANG HAHAHA
                        if (pending.length > 5)
                          Text(
                            '... and ${pending.length - 5} more',
                            style: TextStyle(
                              color: Colors.grey[600],
                              fontStyle: FontStyle.italic,
                            ),
                          ),
                      ],
                    ),

                  const SizedBox(height: 16),

                  Row(
                    children: [
                      Expanded(

                        child: ElevatedButton.icon(

                          onPressed: () async {
                            await NotificationService.showTestNotification();
                            Navigator.pop(context);
                            ScaffoldMessenger.of(context).showSnackBar(
                              const SnackBar(
                                content: Text('Test notification sent!'),
                                backgroundColor: Color.fromARGB(255, 37, 137, 152),
                              ),
                            );
                          },

                          icon: const Icon(Icons.send),
                          label: const Text('Send Test'),
                          style: ElevatedButton.styleFrom(
                            backgroundColor: const Color.fromARGB(255, 37, 137, 152),
                            foregroundColor: Colors.white,
                          ),
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
            actions: [
              TextButton(
                onPressed: () => Navigator.pop(context),
                child: const Text(
                  'Close',
                  style: TextStyle(color: Color.fromARGB(255, 6, 84, 99))),
              ),
            ],
          );
        },
      );
    }
  } catch (e) {
    print('Error checking notifications: $e');
    if (mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Error checking notifications: $e'),
          backgroundColor: Colors.red,
        ),
      );
    }
  }
}

  // Checking notification permissions
  Future<void> _checkNotificationPermissions() async {
    final enabled = await NotificationService.areNotificationsEnabled();
    
    if (!enabled && mounted) {
      showDialog(
        context: context,
        builder: (BuildContext context) {

          return AlertDialog(

            title: const Row(
              children: [
                Icon(Icons.warning, color: Colors.orange),
                SizedBox(width: 10),
                Text('Notifications Disabled'),
              ],
            ),

            content: const Text(
              'Notifications are currently disabled for this app. '
              'You won\'t receive travel reminders. Would you like to enable them?'
            ),


            actions: [
              TextButton(
                onPressed: () => Navigator.pop(context),
                child: const Text('Cancel'),
              ),

              ElevatedButton(
                onPressed: () async {
                  Navigator.pop(context);
                  final granted = await NotificationService.requestPermissions();
                  if (mounted) {
                    ScaffoldMessenger.of(context).showSnackBar(
                      SnackBar(
                        content: Text(
                          granted 
                            ? 'Notifications enabled successfully!' 
                            : 'Failed to enable notifications. Please check your device settings.'
                        ),
                        backgroundColor: granted 
                          ? const Color.fromARGB(255, 37, 137, 152)
                          : Colors.red,
                      ),
                    );
                  }
                },
                
                style: ElevatedButton.styleFrom(
                  backgroundColor: const Color.fromARGB(255, 37, 137, 152),
                  foregroundColor: Colors.white,
                ),
                child: const Text('Enable'),
              ),
            ],
          );
        },
      );
    }
  }
}
