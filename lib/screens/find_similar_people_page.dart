import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

class FindSimilarPeoplePage extends StatelessWidget {
  // temp data for similar users
  final List<Map<String, dynamic>> similarUsers = [
    {
      'name': 'Test User',
      'sharedInterests': ['Hiking', 'Beaches'],
      'sharedStyles': ['Budget', 'Adventure']
    },
    {
      'name': 'Abigail Nadua',
      'sharedInterests': ['Food', 'Museums'],
      'sharedStyles': ['Luxury']
    },
  ];

  @override
  Widget build(BuildContext context) {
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
                  'Find Similar People',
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
                    child: CircleAvatar(
                      radius: 22,
                      backgroundColor: Colors.white.withOpacity(0.2),
                      child:
                          const Icon(Icons.person_outline, color: Colors.white),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
      body: Padding(
        padding: const EdgeInsets.all(20.0),
        child: similarUsers.isEmpty // Check if the list is empty
            ? Center(
                child: Text(
                  'No similar users found.',
                  style: TextStyle(
                    fontSize: 18,
                    color: Colors.grey[600],
                  ),
                ),
              )
            // if list is not empty, display ung list of similar users
            : ListView.builder(
                itemCount: similarUsers.length,
                itemBuilder: (context, index) {
                  final user = similarUsers[index];
                  return Container(
                    margin: const EdgeInsets.only(bottom: 20),
                    padding: const EdgeInsets.all(16),
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(16),
                      boxShadow: const [
                        BoxShadow(
                          color: Color.fromRGBO(63, 202, 227, 0.29),
                          blurRadius: 10,
                          offset: Offset(0, 6),
                          spreadRadius: 2,
                        ),
                      ],
                    ),
                    child: Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        // placeholder for user pfp
                        const CircleAvatar(
                          radius: 32,
                          backgroundColor: Color.fromRGBO(53, 214, 237, 1.0),
                          child:
                              Icon(Icons.person, color: Colors.white, size: 32),
                        ),
                        const SizedBox(width: 16),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                user['name'],
                                style: const TextStyle(
                                  fontSize: 20,
                                  fontWeight: FontWeight.bold,
                                  color: Colors.black87,
                                ),
                              ),
                              const SizedBox(height: 12),
                              // placeholder for user interests and travel styles
                              Text(
                                'Shared Interests:',
                                style: TextStyle(
                                  fontWeight: FontWeight.w600,
                                  color: Colors.grey[700],
                                ),
                              ),
                              const SizedBox(height: 4),
                              Text(
                                user['sharedInterests'].join(', '),
                                style: const TextStyle(
                                  fontSize: 16,
                                  color: Color.fromRGBO(37, 137, 152, 1),
                                ),
                              ),
                              const SizedBox(height: 10),
                              Text(
                                'Shared Travel Styles:',
                                style: TextStyle(
                                  fontWeight: FontWeight.w600,
                                  color: Colors.grey[700],
                                ),
                              ),
                              const SizedBox(height: 4),
                              Text(
                                user['sharedStyles'].join(', '),
                                style: const TextStyle(
                                  fontSize: 16,
                                  color: Color.fromRGBO(37, 137, 152, 1),
                                ),
                              ),
                            ],
                          ),
                        ),
                        const SizedBox(width: 8),
                        // add friend button
                        ElevatedButton(
                          onPressed: () {
                            // add friend functionality
                          },
                          style: ElevatedButton.styleFrom(
                            backgroundColor:
                                const Color.fromRGBO(53, 214, 237, 1.0),
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(12),
                            ),
                            padding: const EdgeInsets.symmetric(
                                horizontal: 12, vertical: 8),
                            elevation: 4,
                          ),
                          child: const Icon(Icons.add,
                              color: Colors.white, size: 20),
                        ),
                      ],
                    ),
                  );
                },
              ),
      ),
    );
  }
}
