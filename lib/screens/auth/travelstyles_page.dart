import 'package:animate_do/animate_do.dart';
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

class TravelStylesPage extends StatefulWidget {
  final Function(List<String>) onComplete;

  const TravelStylesPage({
    Key? key,
    required this.onComplete,
  }) : super(key: key);

  @override
  _TravelStylesPageState createState() => _TravelStylesPageState();
}

class _TravelStylesPageState extends State<TravelStylesPage> {
  final List<String> _travelStyles = [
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

  final Map<String, String> _travelStylesImages = {
    'Adventure': 'assets/images/travel_styles/adventure.png',
    'Luxury': 'assets/images/travel_styles/luxury.png',
    'Budget': 'assets/images/travel_styles/budget.png',
    'Educational': 'assets/images/travel_styles/educational.png',
    'Cultural': 'assets/images/travel_styles/cultural.png',
    'Beach': 'assets/images/travel_styles/beach.jpg',
    'Road Trip': 'assets/images/travel_styles/roadtrip.png',
    'Solo': 'assets/images/travel_styles/solo.png',
    'Group': 'assets/images/travel_styles/group.png',
    'Business': 'assets/images/travel_styles/business.png',
  };

  final List<String> _selectedStyles = []; //list of selected styles by the user

  @override
  Widget build(BuildContext context) {
    return Scaffold(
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
          children: [
            const SizedBox(height: 60),
            FadeInDown(
              duration: const Duration(milliseconds: 800),
              child: Image.asset(
                'assets/images/taravel_logo.png',
                fit: BoxFit.fitWidth,
                height: 200,
                width: 200,
              ),
            ),
            const SizedBox(height: 20),
            Expanded(
              child: Stack(
                children: [
                  Container(
                    decoration: const BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.only(
                        topLeft: Radius.circular(40),
                        topRight: Radius.circular(40),
                      ),
                    ),
                    padding: const EdgeInsets.fromLTRB(20, 20, 20, 100),
                    child: ListView(
                      physics: const BouncingScrollPhysics(),
                      children: [
                        const Text(
                          'Travel Style',
                          style: TextStyle(
                            fontSize: 22,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        const SizedBox(height: 10),
                        const Text(
                          'Choose how you like to travel',
                          style: TextStyle(
                            color: Colors.grey,
                            fontSize: 14,
                          ),
                        ),
                        const SizedBox(height: 20),
                        _createStyleList(), // list of selectable styles
                      ],
                    ),
                  ),
                  Positioned(
                    bottom: 20,
                    left: 20,
                    right: 20,
                    child: Container(
                      decoration: BoxDecoration(
                        color: Colors.white,
                        borderRadius: BorderRadius.circular(25),
                        boxShadow: [
                          BoxShadow(
                            color: Colors.black.withOpacity(0.1),
                            blurRadius: 10,
                            offset: const Offset(0, 5),
                          ),
                        ],
                      ),
                      padding: const EdgeInsets.all(10),
                      child: Row(
                        children: [
                          Expanded(
                            child: TextButton(
                              onPressed: () {
                                widget.onComplete([]); //skip returns empty list
                              },
                              child: const Text(
                                'Skip',
                                style: TextStyle(
                                  color: Colors.grey,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                            ),
                          ),
                          const SizedBox(width: 10),
                          Expanded(
                            child: MaterialButton(
                              height: 50,
                              color: const Color.fromARGB(255, 0, 180, 230),
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(25),
                              ),
                              onPressed: () {
                                widget.onComplete(
                                    _selectedStyles); // returns selected styles
                              },
                              child: const Text(
                                'Continue',
                                style: TextStyle(
                                  color: Colors.white,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

// displays the list of travel styles in 2 columns
  Widget _createStyleList() {
    return GridView.builder(
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      itemCount: _travelStyles.length,
      gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: 2,
        mainAxisSpacing: 12,
        crossAxisSpacing: 12,
        mainAxisExtent: 140,
      ),
      itemBuilder: (context, index) {
        return _createStyleCard(_travelStyles[index]);
      },
    );
  }

//creates a card for each travel style
  Widget _createStyleCard(String styles) {
    final isSelected = _selectedStyles.contains(styles);

    return FadeIn(
      child: GestureDetector(
        onTap: () {
          setState(() {
            if (isSelected) {
              _selectedStyles.remove(styles);
            } else {
              _selectedStyles.add(styles);
            }
          });
        },
        child: Card(
          elevation: isSelected ? 4 : 2,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(12),
            side: isSelected
                ? const BorderSide(
                    color: Color.fromRGBO(53, 214, 237, 1), width: 2)
                : BorderSide.none,
          ),
          clipBehavior:
              Clip.antiAlias, // para hindi ma-clip ng borderRadius ung image
          child: Stack(
            fit: StackFit.expand,
            children: [
              Image.asset(
                _travelStylesImages[styles] ?? 'assets/images/placeholder.png',
                fit: BoxFit.cover,
              ),
              // black gradient overlay
              Positioned(
                bottom: 0,
                left: 0,
                right: 0,
                height: 60,
                child: Container(
                  decoration: const BoxDecoration(
                    gradient: LinearGradient(
                      begin: Alignment.topCenter,
                      end: Alignment.bottomCenter,
                      colors: [
                        Colors.transparent,
                        Colors.black87,
                      ],
                    ),
                  ),
                ),
              ),
              // styles name text
              Positioned(
                bottom: 8,
                left: 8,
                child: Text(
                  styles,
                  style: GoogleFonts.poppins(
                    color: Colors.white,
                    fontWeight: FontWeight.bold,
                    fontSize: 14,
                    shadows: [
                      const Shadow(
                        blurRadius: 2,
                        color: Colors.black45,
                        offset: Offset(1, 1),
                      ),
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
}
