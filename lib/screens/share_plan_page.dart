import 'dart:convert';
import 'dart:ui';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:qr_flutter/qr_flutter.dart';
import 'package:image_gallery_saver_plus/image_gallery_saver_plus.dart';
import 'package:permission_handler/permission_handler.dart';
import 'package:provider/provider.dart';
import 'package:travel_planning_app/providers/travel_plan_provider.dart';
import 'package:qr_code_scanner_plus/qr_code_scanner_plus.dart';

class SharePlanPage extends StatefulWidget {
  final String planId;

  const SharePlanPage({super.key, required this.planId});

  @override
  _SharePlanPageState createState() => _SharePlanPageState();
}

class _SharePlanPageState extends State<SharePlanPage> {
  final TextEditingController _usernameController =
      TextEditingController(); // Controller for username input
  QRViewController? _qrController; // QR code scanner controller
  bool _isScanning = false; // Flag to toggle QR code scanner

  @override
  void dispose() {
    _usernameController.dispose();
    _qrController?.dispose();
    super.dispose();
  }

  // Function to save QR code to gallery
  Future<void> _saveQR() async {
    try {
      // data of displayed QR
      final data = jsonEncode({
        'planId': widget.planId,
        'userId': FirebaseAuth.instance.currentUser?.uid ?? ''
      });

      final qrPainter = QrPainter(
        // qr code painter
        data: data,
        version: QrVersions.auto,
        color: Colors.black,
        emptyColor: Colors.white,
      );

      // generate qr code
      final image = await qrPainter.toImage(400);
      final byteData = await image.toByteData(format: ImageByteFormat.png);

      //
      if (byteData == null) {
        throw Exception('Failed to generate QR code bytes');
      }

      final buffer = byteData.buffer.asUint8List();

      final status =
          await Permission.storage.request(); // Request storage permission

      if (!status.isGranted) {
        if (!mounted) return;
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
              content: Text('Storage permission is required to save QR code')),
        );
        return;
      }

      // sav image to gallery
      final result = await ImageGallerySaverPlus.saveImage(
        buffer,
        name: 'travel_plan_qr_${widget.planId}',
        quality: 100,
      );

      if (!mounted) return;

      if (result['isSuccess']) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('QR code saved to gallery')),
        );
      } else {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Failed to save QR code')),
        );
      }
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Error saving QR code: ${e.toString()}')),
      );
    }
  }

  // Function to share plan with username
  Future<void> _shareWithUsername() async {
    // Check if username is empty
    if (_usernameController.text.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Please enter a username')),
      );
      return;
    }

    // Check if username is valid
    try {
      final travelPlanProvider =
          Provider.of<TravelPlanProvider>(context, listen: false);

      // Find user by username using provider
      final user = await travelPlanProvider
          .findUserByUsername(_usernameController.text.trim());

      // Check if user exists
      if (user == null) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('User not found')),
        );
        return;
      }

      await travelPlanProvider.sharePlan(
          widget.planId, user['id']); // Share plan with user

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
          if (planId == widget.planId) {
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

  @override
  Widget build(BuildContext context) {
    // Get the travel plan from the provider
    final travelPlan = Provider.of<TravelPlanProvider>(context)
        .travelPlans
        .firstWhere((plan) => plan.id == widget.planId);

    // Get the current user ID
    final currentUser = FirebaseAuth.instance.currentUser?.uid;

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
          padding: EdgeInsets.only(
            top: MediaQuery.of(context).padding.top,
            left: 12,
            right: 12,
          ),
          child: SafeArea(
            child: Stack(
              alignment: Alignment.center,
              children: [
                Align(
                  alignment: Alignment.centerLeft,
                  child: IconButton(
                    icon: const Icon(Icons.arrow_back, color: Colors.white),
                    onPressed: () => Navigator.of(context).pop(),
                  ),
                ),
                Text(
                  'Share Travel Plan',
                  style: GoogleFonts.poppins(
                    fontSize: 24,
                    fontWeight: FontWeight.w700,
                    color: Colors.white,
                  ),
                ),
                Align(
                  alignment: Alignment.centerRight,
                  child: IconButton(
                    icon:
                        const Icon(Icons.qr_code_scanner, color: Colors.white),
                    onPressed: _toggleScan,
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
      body: _isScanning
          ? QRView(
              key: GlobalKey(debugLabel: 'QR'),
              onQRViewCreated: _onQRScan,
              overlay: QrScannerOverlayShape(
                borderColor: Theme.of(context).primaryColor,
                borderRadius: 10,
                borderLength: 30,
                borderWidth: 10,
                cutOutSize: 300,
              ),
            )
          : SingleChildScrollView(
              padding: const EdgeInsets.all(16),
              child: Column(
                children: [
                  _createSectionCard(
                    title: 'Share via QR Code',
                    child: Column(
                      children: [
                        QrImageView(
                          data: jsonEncode({
                            'planId': widget.planId,
                            'userId': currentUser ?? ''
                          }),
                          version: QrVersions.auto,
                          size: 200,
                        ),
                        const SizedBox(height: 16),
                        SizedBox(
                          width: double.infinity,
                          height: 50,
                          child: ElevatedButton(
                            onPressed: () => _saveQR,
                            style: ElevatedButton.styleFrom(
                              backgroundColor:
                                  const Color.fromARGB(255, 0, 180, 230),
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(15),
                              ),
                              elevation: 5,
                            ),
                            child: Text(
                              'Save QR Code',
                              style: GoogleFonts.poppins(
                                color: Colors.white,
                                fontWeight: FontWeight.w600,
                                fontSize: 16,
                              ),
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 20),
                  _createSectionCard(
                    title: 'Share via Username',
                    child: Column(
                      children: [
                        Container(
                          decoration: BoxDecoration(
                            color: Colors.white,
                            borderRadius: BorderRadius.circular(10),
                            boxShadow: const [
                              BoxShadow(
                                color: Color.fromRGBO(63, 202, 227, 0.29),
                                blurRadius: 20,
                                offset: Offset(0, 10),
                                spreadRadius: 5,
                              ),
                            ],
                          ),
                          child: TextField(
                            controller: _usernameController,
                            decoration: const InputDecoration(
                              labelText: "Friend's Username",
                              labelStyle: TextStyle(color: Colors.grey),
                              border: InputBorder.none,
                              contentPadding: EdgeInsets.all(15),
                              prefixIcon: Icon(
                                Icons.person,
                                color: Color.fromRGBO(53, 214, 237, 1.000),
                              ),
                            ),
                          ),
                        ),
                        const SizedBox(height: 16),
                        SizedBox(
                          width: double.infinity,
                          height: 50,
                          child: ElevatedButton(
                            onPressed: _shareWithUsername,
                            style: ElevatedButton.styleFrom(
                              backgroundColor:
                                  const Color.fromARGB(255, 0, 180, 230),
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(15),
                              ),
                              elevation: 5,
                            ),
                            child: Text(
                              'Share Plan',
                              style: GoogleFonts.poppins(
                                color: Colors.white,
                                fontWeight: FontWeight.w600,
                                fontSize: 16,
                              ),
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 20),
                  _createSectionCard(
                    title: 'Share With',
                    child: travelPlan.sharedWith.isEmpty
                        ? const Text('Not shared with anyone yet')
                        : Column(
                            children: travelPlan.sharedWith.map((userId) {
                              return FutureBuilder(
                                future: Provider.of<TravelPlanProvider>(context,
                                        listen: false)
                                    .getUserById(userId),
                                builder: (context, snapshot) {
                                  if (snapshot.connectionState ==
                                      ConnectionState.waiting) {
                                    return const ListTile(
                                        title: Text('Loading...'));
                                  }
                                  if (!snapshot.hasData) {
                                    return _createSharedUsersSection(
                                        userId, userId);
                                  }
                                  final user = snapshot.data!;
                                  return _createSharedUsersSection(
                                    user['userName'],
                                    '${user['firstName']} ${user['lastName']}',
                                    userId: userId,
                                  );
                                },
                              );
                            }).toList(),
                          ),
                  ),
                ],
              ),
            ),
    );
  }

  // Function to create a section card
  Widget _createSectionCard({required String title, required Widget child}) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(15),
        boxShadow: const [
          BoxShadow(
            color: Color.fromRGBO(63, 202, 227, 0.15),
            blurRadius: 15,
            offset: Offset(0, 5),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(title,
              style: GoogleFonts.poppins(
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
                  color: Colors.black)),
          const SizedBox(height: 12),
          child,
        ],
      ),
    );
  }

  // Function to create section where shared users are displayed
  Widget _createSharedUsersSection(String title, String subtitle,
      {String? userId}) {
    return ListTile(
      leading:
          const Icon(Icons.person, color: Color.fromRGBO(53, 214, 237, 1.0)),
      title: Text(title),
      subtitle: Text(subtitle),
      trailing: IconButton(
        icon: const Icon(Icons.remove_circle, color: Colors.red),
        // Remove user button
        onPressed: () async {
          if (userId != null) {
            try {
              // Remove the user from the sharedWith list
              await Provider.of<TravelPlanProvider>(context, listen: false)
                  .unsharePlan(widget.planId, userId);
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(content: Text('User removed')),
              );
            } catch (e) {
              ScaffoldMessenger.of(context).showSnackBar(
                SnackBar(content: Text('Error removing user: $e')),
              );
            }
          }
        },
      ),
    );
  }
}
