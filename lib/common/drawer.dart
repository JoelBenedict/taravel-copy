import 'package:animate_do/animate_do.dart';
import 'package:flutter/material.dart';

class DrawerComponent extends StatelessWidget {
  const DrawerComponent({super.key});

  @override
  Widget build(BuildContext context) {
    return Drawer(
      backgroundColor: Colors.white,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.only(
          topRight: Radius.circular(60),
        ),
      ),
      child: Column(
        children: [
          Container(
            height: 200,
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
              borderRadius: BorderRadius.only(
                topRight: Radius.circular(60),
              ),
            ),
            child: Center(
              child: Container(
                height: MediaQuery.of(context).size.height * 0.4,
                child: Center(
                  child: FadeInDown(
                    duration: const Duration(milliseconds: 800),
                    child: Image.asset(
                      'assets/images/taravel_logo.png',
                      fit: BoxFit.fitWidth,
                      height: 120,
                      width: 120,
                    ),
                  ),
                ),
              ),
            ),
          ),
          Expanded(
            child: ListView(
              padding: EdgeInsets.zero,
              children: [
                ListTile(
                  leading: const Icon(Icons.person,
                      color: Color.fromRGBO(53, 214, 237, 1.000)),
                  title: const Text('Profile Page'),
                  onTap: () {
                    Navigator.pop(context);
                    Navigator.pushNamed(context, '/profile');
                  },
                ),
                ListTile(
                  leading: const Icon(Icons.map,
                      color: Color.fromRGBO(53, 214, 237, 1.000)),
                  title: const Text('Travel Plans'),
                  onTap: () {
                    Navigator.pop(context);
                    Navigator.pushNamed(context, '/travelPlans');
                  },
                ),
                ListTile(
                  leading: const Icon(Icons.people,
                      color: Color.fromRGBO(53, 214, 237, 1.000)),
                  title: const Text('Find Similar People'),
                  onTap: () {
                    Navigator.pop(context);
                    Navigator.pushNamed(context, '/findSimilarPeople');
                  },
                ),
                const Divider(),
                ListTile(
                  leading: const Icon(Icons.logout,
                      color: Color.fromRGBO(53, 214, 237, 1.000)),
                  title: const Text('Logout'),
                  onTap: () {
                    Navigator.pop(context);
                    Navigator.of(context).pushNamed('/');
                  },
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
