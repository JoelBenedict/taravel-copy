import 'package:flutter/material.dart';

class FindSimilarPeoplePage extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(
          'Sign In',
          style: TextStyle(
            fontWeight: FontWeight.bold,
          ),
        ),
      backgroundColor: const Color.fromRGBO(53, 214, 237, 1.000)),

      body: Center(
        child: Text(
          'Welcome to the Find Similar People Page!',
          style: TextStyle(fontSize: 20),
        ),
      ),
    );
  }
}
