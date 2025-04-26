import 'package:flutter/material.dart';

class FindSimilarPeoplePage extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text('Find Similar People')),
      body: Center(
        child: Text(
          'Welcome to the Find Similar People Page!',
          style: TextStyle(fontSize: 20),
        ),
      ),
    );
  }
}
