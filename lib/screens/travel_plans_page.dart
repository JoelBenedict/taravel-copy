import 'package:flutter/material.dart';

class TravelPlansPage extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text('Travel Plans')),
      body: Center(
        child: Text(
          'Welcome to the Travel Plans Page!',
          style: TextStyle(fontSize: 20),
        ),
      ),
    );
  }
}
