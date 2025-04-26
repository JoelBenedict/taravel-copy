import 'package:flutter/material.dart';

class ProfilePage extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text('Profile')),
      body: Center(
        child: Padding(
          padding: const EdgeInsets.all(16.0),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              // Display user details (placeholder for now)
              Center(
                child: Text(
                  'Welcome to your Profile!',
                  style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
                ),
              ),
              SizedBox(height: 20),
              // Button to navigate to Travel Plans Page
              ElevatedButton(
                onPressed: () {
                  Navigator.pushNamed(context, '/travelPlans');
                },
                child: Text('Go to Travel Plans'),
              ),
              SizedBox(height: 10),
              // Button to navigate to Find Similar People Page
              ElevatedButton(
                onPressed: () {
                  Navigator.pushNamed(context, '/findSimilarPeople');
                },
                child: Text('Find Similar People'),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
