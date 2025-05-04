import 'package:flutter/material.dart';
import 'package:email_validator/email_validator.dart';
import 'package:travel_planning_app/providers/auth_provider.dart';
import 'package:flutter_pw_validator/flutter_pw_validator.dart';
import 'package:provider/provider.dart';

import 'travelinterests_page.dart';
import 'travelstyles_page.dart';

class SignUpPage extends StatefulWidget {
  @override
  _SignUpPageState createState() => _SignUpPageState();
}

class _SignUpPageState extends State<SignUpPage> {
  final _formKey = GlobalKey<FormState>();
  String? email;
  String? password;
  String? firstName;
  String? lastName;
  String? userName;
  final _passwordController = TextEditingController();
  bool _isPasswordValid = false;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
          leading: IconButton(
            icon: const Icon(Icons.arrow_back, color: Colors.white),
            onPressed: () {
              Navigator.of(context).pushNamed('/');
            },
            tooltip: 'Back', // To show kung para san yung button
          ),
          title: const Text(
            'Sign In',
            style: TextStyle(fontWeight: FontWeight.bold, color: Colors.white),
          ),
          backgroundColor: const Color.fromRGBO(53, 214, 237, 1.000)),
      body: Container(
        width: double.infinity,
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            colors: [
              Color.fromRGBO(53, 214, 237, 1.000),
              Color.fromRGBO(101, 221, 239, 1.000),
              Color.fromRGBO(122, 229, 245, 1.000),
              Color.fromRGBO(151, 235, 244, 1.000),
              Color.fromRGBO(201, 246, 255, 1.000),
            ],
          ),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.center,
          children: [
            const Padding(
              padding: EdgeInsets.all(20),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.center,
                children: <Widget>[
                  Text(
                    "Sign Up",
                    style: TextStyle(
                      color: Colors.white,
                      fontSize: 40,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  SizedBox(height: 10),
                  Text(
                    "join TARAvel now",
                    style: TextStyle(color: Colors.white, fontSize: 18),
                  ),
                ],
              ),
            ),
            Expanded(
              child: Container(
                decoration: const BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.only(
                    topLeft: Radius.circular(60),
                    topRight: Radius.circular(60),
                  ),
                ),
                child: SingleChildScrollView(
                  padding: const EdgeInsets.all(30),
                  child: Form(
                    key: _formKey,
                    child: Column(
                      children: [
                        const SizedBox(height: 30),
                        Container(
                          decoration: BoxDecoration(
                            color: Colors.white,
                            borderRadius: BorderRadius.circular(10),
                            boxShadow: const [
                              BoxShadow(
                                color: Color.fromRGBO(63, 202, 227, 0.29),
                                blurRadius: 20,
                                offset: Offset(0, 10),
                              ),
                            ],
                          ),
                          child: Column(
                            children: [
                              firstNameField,
                              lastNameField,
                              userNameField,
                              emailField,
                              passwordField,
                            ],
                          ),
                        ),
                        const SizedBox(height: 30),
                        submitButton,
                        const SizedBox(height: 10),
                      ],
                    ),
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget get firstNameField => Container(
        padding: const EdgeInsets.all(10),
        decoration: BoxDecoration(
          border: Border(bottom: BorderSide(color: Colors.grey.shade200)),
        ),
        child: TextFormField(
          decoration: const InputDecoration(
            hintText: "First Name",
            hintStyle: TextStyle(color: Colors.grey),
            border: InputBorder.none,
          ),
          onSaved: (value) => setState(() => firstName = value),
          validator: (value) {
            if (value == null || value.isEmpty) {
              return "First name is required";
            }
            return null;
          },
        ),
      );

  Widget get lastNameField => Container(
        padding: const EdgeInsets.all(10),
        decoration: BoxDecoration(
          border: Border(bottom: BorderSide(color: Colors.grey.shade200)),
        ),
        child: TextFormField(
          decoration: const InputDecoration(
            hintText: "Last Name",
            hintStyle: TextStyle(color: Colors.grey),
            border: InputBorder.none,
          ),
          onSaved: (value) => setState(() => lastName = value),
          validator: (value) {
            if (value == null || value.isEmpty) {
              return "Last name is required";
            }
            return null;
          },
        ),
      );
  Widget get emailField => Container(
        padding: const EdgeInsets.all(10),
        decoration: BoxDecoration(
          border: Border(bottom: BorderSide(color: Colors.grey.shade200)),
        ),
        child: TextFormField(
          decoration: const InputDecoration(
            hintText: "Email",
            hintStyle: TextStyle(color: Colors.grey),
            border: InputBorder.none,
          ),
          onSaved: (value) => setState(() => email = value),
          validator: (value) {
            if (value == null || value.isEmpty) {
              return "Please enter an email address";
            }
            //use package EmailValidator to check if email is a valid email
            if (!EmailValidator.validate(value)) {
              return "Please enter a valid email address";
            }
            return null;
          },
        ),
      );

  Widget get passwordField => Container(
        padding: const EdgeInsets.all(10),
        child: Column(
          children: [
            TextFormField(
              controller: _passwordController,
              autovalidateMode: AutovalidateMode.onUserInteraction,
              decoration: const InputDecoration(
                hintText: "Password",
                hintStyle: TextStyle(color: Colors.grey),
                border: InputBorder.none,
              ),
              obscureText: true,
              onChanged: (value) {
                setState(() {
                  password = value;
                });
              },
              validator: (value) {
                if (value == null || value.isEmpty) {
                  return "Please enter a password";
                }
                if (!_isPasswordValid) {
                  return "Password must meet requirements";
                }
                return null;
              },
            ),

            // Password requires one upperchase character, one lowercase character, one special character, and one numeric character
            FlutterPwValidator(
              controller: _passwordController,
              minLength: 6,
              uppercaseCharCount: 1,
              numericCharCount: 1,
              specialCharCount: 1,
              width: 0,
              height: 0,
              successColor: const Color.fromARGB(255, 26, 77, 46),
              failureColor: Colors.red,
              onSuccess: () {
                setState(() {
                  _isPasswordValid = true;
                });
              },
              onFail: () {
                setState(() {
                  _isPasswordValid = false;
                });
              },
            ),
          ],
        ),
      );

  Widget get userNameField => Container(
        padding: const EdgeInsets.all(10),
        decoration: BoxDecoration(
          border: Border(bottom: BorderSide(color: Colors.grey.shade200)),
        ),
        child: TextFormField(
          decoration: const InputDecoration(
            hintText: "Username",
            hintStyle: TextStyle(color: Colors.grey),
            border: InputBorder.none,
          ),
          onSaved: (value) => setState(() => userName = value),
          validator: (value) {
            if (value == null || value.isEmpty) {
              return "Username is required";
            }
            return null;
          },
        ),
      );

  Widget get submitButton => MaterialButton(
        onPressed: () async {
          if (_formKey.currentState!.validate()) {
            _formKey.currentState!.save();

            try {
              String result = await context.read<AuthProvider>().signUp(
                    email: email!,
                    password: password!,
                    firstName: firstName!,
                    lastName: lastName!,
                    userName: userName!,
                  );

              if (result == "Username already taken") {
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(content: Text('Username already taken')),
                );
              } else if (result.startsWith("Successfully")) {
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(content: Text('Account created successfully')),
                );

                // go to travel styles page after sign up
                Navigator.pushReplacement(
                  context,
                  MaterialPageRoute(
                    builder: (context) => TravelStylesPage(
                      onComplete: (styles) {
                        // go to interests page after
                        Navigator.pushReplacement(
                          context,
                          MaterialPageRoute(
                            builder: (context) => InterestsPage(
                              onComplete: (interests) async {
                                // update user with preferences
                                await context
                                    .read<AuthProvider>()
                                    .updateUserPreferences(
                                      travelStyles: styles,
                                      interests: interests,
                                    );
                                // go back sa sign in page
                                Navigator.pushReplacementNamed(context, '/');
                              },
                            ),
                          ),
                        );
                      },
                    ),
                  ),
                );
              } else {
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(content: Text(result)),
                );
              }
            } catch (e) {
              print(e);
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(content: Text('Failed to create account')),
              );
            }
          }
        },
        height: 50,
        minWidth: double.infinity,
        color: const Color.fromARGB(255, 0, 180, 230),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(50)),
        child: const Text(
          'Sign Up',
          style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold),
        ),
      );
}
