import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../providers/auth_provider.dart';
import 'package:animate_do/animate_do.dart';
import 'signup_page.dart';

class SignInPage extends StatefulWidget {
  @override
  _SignInPageState createState() => _SignInPageState();
}

class _SignInPageState extends State<SignInPage> {
  final _idController = TextEditingController();
  final _passwordController = TextEditingController();
  bool _obscurePassword = true;

  @override
  Widget build(BuildContext context) {
    final authProvider = Provider.of<AuthProvider>(context);

    return Scaffold(
      resizeToAvoidBottomInset: true,
      body: Container(
        width: double.infinity,
        decoration: const BoxDecoration(
          // make background a gradient
          gradient: LinearGradient(
            begin: Alignment.topCenter, //top-left to bottom-right
            colors: [
              Color.fromRGBO(53, 214, 237, 1.000),
              Color.fromRGBO(101, 221, 239, 1.000),
              Color.fromRGBO(122, 229, 245, 1.000),
              Color.fromRGBO(151, 235, 244, 1.000),
              Color.fromRGBO(201, 246, 255, 1.000),
            ],
          ),
        ),
        child: SingleChildScrollView(
          child: Column(
              crossAxisAlignment: CrossAxisAlignment.center,
              children: [
                // add logo with fade down animation using animation_do
                Container(
                  height: MediaQuery.of(context).size.height * 0.4,
                  child: Center(
                    child: FadeInDown(
                      duration: const Duration(milliseconds: 800),
                      child: Image.asset(
                        'assets/images/taravel_logo.png',
                        fit: BoxFit.fitWidth,
                        height: 200,
                        width: 200,
                      ),
                    ),
                  ),
                ),
                // login container
                Container(
                  constraints: BoxConstraints(
                    minHeight: MediaQuery.of(context).size.height * 0.6,
                  ),
                  decoration: const BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.only(
                      topLeft: Radius.circular(60),
                      topRight: Radius.circular(60),
                    ),
                  ),
                  child: Padding(
                    padding: const EdgeInsets.all(30),
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        const SizedBox(height: 60),
                        //add animation to text field container
                        BounceInDown(
                          duration: const Duration(milliseconds: 900),
                          child: Container(
                            decoration: BoxDecoration(
                              color: Colors.white,
                              borderRadius: BorderRadius.circular(10),
                              boxShadow: const [
                                BoxShadow(
                                  color: Color.fromRGBO(63, 202, 227, 0.29),
                                  blurRadius: 20,
                                  offset: Offset(0, 10),
                                  spreadRadius: 10,
                                ),
                              ],
                            ),
                            // text fields
                            child: Column(
                              children: [
                                Container(
                                  padding: const EdgeInsets.all(10),
                                  decoration: BoxDecoration(
                                    border: Border(
                                      bottom: BorderSide(
                                        color: Colors.grey.shade200,
                                      ),
                                    ),
                                  ),
                                  // username textfield
                                  child: TextField(
                                    controller: _idController,
                                    decoration: const InputDecoration(
                                      hintText: "Username or E-mail",
                                      hintStyle: TextStyle(color: Colors.grey),
                                      border: InputBorder.none,
                                      prefixIcon: Icon(
                                        Icons.person,
                                        color: Color.fromRGBO(
                                          53,
                                          214,
                                          237,
                                          1.000,
                                        ),
                                      ),
                                    ),
                                  ),
                                ),
                                Container(
                                  padding: const EdgeInsets.all(10),
                                  decoration: BoxDecoration(
                                      border: Border(
                                          bottom: BorderSide(
                                              color: Colors.grey.shade200))),
                                  child: Row(
                                    children: [
                                      Expanded(
                                          child: TextField(
                                        controller: _passwordController,
                                        obscureText: _obscurePassword,
                                        decoration: const InputDecoration(
                                            hintText: "Password",
                                            hintStyle:
                                                TextStyle(color: Colors.grey),
                                            border: InputBorder.none,
                                            prefixIcon: Icon(
                                              Icons.lock,
                                              color: Color.fromRGBO(
                                                  53, 214, 237, 1.0),
                                            )),
                                      )),
                                      GestureDetector(
                                        onTap: () {
                                          setState(
                                            () {
                                              _obscurePassword =
                                                  !_obscurePassword;
                                            },
                                          );
                                        },
                                        child: Padding(
                                          padding: const EdgeInsets.symmetric(
                                              horizontal: 8.0),
                                          child: Icon(
                                            _obscurePassword
                                                ? Icons.visibility_off
                                                : Icons.visibility,
                                            color: const Color.fromRGBO(
                                                53, 214, 237, 1.0),
                                          ),
                                        ),
                                      )
                                    ],
                                  ),
                                )
                              ],
                            ),
                          ),
                        ),
                        const SizedBox(height: 20),
                        // sign in button with animation
                        FadeInUp(
                          duration: const Duration(milliseconds: 800),
                          delay: const Duration(milliseconds: 200),
                          child: MaterialButton(
                            // call signIn function from auth_provider on button press
                            onPressed: () {
                              authProvider.signIn(
                                _idController.text.trim(), // pass given id
                                _passwordController.text
                                    .trim(), // pass given password
                                context,
                              );
                            },
                            height: 50,
                            minWidth: double.infinity,
                            color: const Color.fromARGB(255, 0, 180, 230),
                            elevation: 0,
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(15),
                            ),
                            child: const Text(
                              'Sign In',
                              style: TextStyle(
                                color: Colors.white,
                                fontWeight: FontWeight.w600,
                                fontSize: 16,
                              ),
                            ),
                          ),
                        ),
                        const SizedBox(height: 10),
                        // sign up navigation button with animation
                        FadeInUp(
                            duration: const Duration(milliseconds: 700),
                            delay: const Duration(milliseconds: 300),
                            child: Row(
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: [
                                const Text(
                                  "Don't have an account yet?",
                                  style: TextStyle(
                                    color: Color.fromARGB(255, 16, 82, 105),
                                    fontWeight: FontWeight.bold,
                                  ),
                                ),
                                TextButton(
                                  onPressed: () {
                                    Navigator.of(context).push(
                                      _routeToSignUp(),
                                    ); //use custom page route with animation pag navigate sa signup page
                                  },
                                  child: const Text(
                                    'Sign Up',
                                    style: TextStyle(
                                      color: Color.fromARGB(255, 17, 195, 255),
                                      fontWeight: FontWeight.bold,
                                    ),
                                  ),
                                ),
                              ],
                            )),
                        // add extra space to prevent keyboard overlap when needed
                        SizedBox(height: 20),
                      ],
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
    );
  }

  // custom route for transition effect from sign in to sign up (https://docs.flutter.dev/cookbook/animation/page-route-animation)
  Route _routeToSignUp() {
    return PageRouteBuilder(
      pageBuilder: (context, animation, secondaryAnimation) => SignUpPage(),
      transitionsBuilder: (context, animation, secondaryAnimation, child) {
        const begin = Offset(1.0, 0.0); // slide in from right
        const end = Offset.zero; //end position
        const curve = Curves.ease; //ease in animation

        //in between for defining range ng animation
        final tween = Tween(
          begin: begin,
          end: end,
        ).chain(CurveTween(curve: curve));
        final offsetAnimation = animation.drive(
          tween,
        ); //apply tween to animation

        //return slide transition gamit offset animation
        return SlideTransition(position: offsetAnimation, child: child);
      },
    );
  }
}