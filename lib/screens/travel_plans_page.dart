import 'package:flutter/material.dart';

// no function only ui draft
class TravelPlansPage extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Container(
        width: double.infinity,
        decoration: BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            colors: const [
              Color.fromRGBO(53, 214, 237, 1.000),
              Color.fromRGBO(101, 221, 239, 1.000),
              Color.fromRGBO(122, 229, 245, 1.000),
              Color.fromRGBO(151, 235, 244, 1.000),
              Color.fromRGBO(201, 246, 255, 1.000),
            ],
          ),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            AppBar(
              title: Text(
                'Travel Plans',
                style: TextStyle(
                  fontWeight: FontWeight.bold,
                  color: Colors.black,
                ),
              ),
              backgroundColor: Colors.transparent,
              elevation: 0,
            ),
            Expanded(
              child: Container(
                decoration: BoxDecoration(color: Colors.white),
                child: Padding(
                  padding: EdgeInsets.all(30),
                  child: Column(
                    children: [
                      Expanded(
                        child: ListView.builder(
                          itemCount: 3, // temp count for list item
                          itemBuilder: (context, index) {
                            //create list items
                            return Container(
                              margin: EdgeInsets.symmetric(vertical: 10),
                              decoration: BoxDecoration(
                                color: Colors.white,
                                borderRadius: BorderRadius.circular(15),
                                boxShadow: [
                                  BoxShadow(
                                    color: Color.fromRGBO(63, 202, 227, 0.29),
                                    blurRadius: 20,
                                    offset: Offset(0, 10),
                                    spreadRadius: 5,
                                  ),
                                ],
                              ),
                              child: ListTile(
                                leading: Icon(
                                  Icons.location_on,
                                  color: Color.fromRGBO(53, 214, 237, 1.000),
                                ),
                                // placeholder data
                                title: Text('Trip to LB'),
                                subtitle: Text('April 29 - May 01'),
                                trailing: Row(
                                  mainAxisSize: MainAxisSize.min,
                                  children: [
                                    // edit button
                                    IconButton(
                                      icon: Icon(
                                        Icons.edit,
                                        color: Color.fromRGBO(
                                          53,
                                          214,
                                          237,
                                          1.000,
                                        ),
                                      ),
                                      onPressed:
                                          () {}, //no function for edit button yet
                                    ),
                                    //delete button
                                    IconButton(
                                      icon: Icon(
                                        Icons.delete,
                                        color: Colors.redAccent,
                                      ),
                                      onPressed:
                                          () {}, //no function yet for delet button
                                    ),
                                  ],
                                ),
                              ),
                            );
                          },
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
      // non-functional add travel plan floating action button
      floatingActionButton: FloatingActionButton(
        onPressed: () {
          // https://api.flutter.dev/flutter/material/showModalBottomSheet.html
          showModalBottomSheet(
            context: context,
            isScrollControlled: true, //allow scrolling since maraming fields
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
            ),
            builder: (context) => _createPlan(context), //build create plan form
          );
        },
        backgroundColor: Color.fromRGBO(0, 180, 230, 1),
        child: Icon(Icons.add, color: Colors.white),
      ),
    );
  }

  // create new travel plan widget (bottom sheet)
  Widget _createPlan(BuildContext context) {
    return Padding(
      padding: EdgeInsets.fromLTRB(
        20,
        20,
        20,
        // keyboard height
        MediaQuery.of(context).viewInsets.bottom + 20,
      ),
      child: SingleChildScrollView(
        child: Column(
          mainAxisSize: MainAxisSize.min, //needed space lang itake
          children: [
            Text(
              "Create New Travel Plan",
              style: TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.bold,
                color: Colors.black,
              ),
            ),
            SizedBox(height: 20),
            // trip name field
            Container(
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(10),
                boxShadow: [
                  //add shadow
                  BoxShadow(
                    color: Color.fromRGBO(63, 202, 227, 0.29),
                    blurRadius: 20,
                    offset: Offset(0, 10),
                    spreadRadius: 5,
                  ),
                ],
              ),
              child: TextField(
                decoration: InputDecoration(
                  labelText: "Trip Name",
                  labelStyle: TextStyle(color: Colors.grey),
                  border: InputBorder.none, // no border
                  contentPadding: EdgeInsets.all(15), //inner padding
                  prefixIcon: Icon(
                    //airplane icon
                    Icons.airplanemode_active,
                    color: Color.fromRGBO(53, 214, 237, 1.000),
                  ),
                ),
              ),
            ),
            SizedBox(height: 12),
            //date range field
            Container(
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(10),
                boxShadow: [
                  BoxShadow(
                    color: Color.fromRGBO(63, 202, 227, 0.29),
                    blurRadius: 20,
                    offset: Offset(0, 10),
                    spreadRadius: 5,
                  ),
                ],
              ),
              child: TextField(
                decoration: InputDecoration(
                  labelText: "Date Range",
                  hintText: "e.g., Jan 1 - Jan 3", //example text
                  labelStyle: TextStyle(color: Colors.grey),
                  border: InputBorder.none,
                  contentPadding: EdgeInsets.all(15),
                  prefixIcon: Icon(
                    //calendar icon
                    Icons.calendar_today,
                    color: Color.fromRGBO(53, 214, 237, 1.000),
                  ),
                ),
              ),
            ),
            SizedBox(height: 12),

            //location field
            Container(
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(10),
                boxShadow: [
                  BoxShadow(
                    color: Color.fromRGBO(63, 202, 227, 0.29),
                    blurRadius: 20,
                    offset: Offset(0, 10),
                    spreadRadius: 5,
                  ),
                ],
              ),

              child: TextField(
                decoration: InputDecoration(
                  labelText: "Location",
                  hintText: "Type to search...",
                  labelStyle: TextStyle(color: Colors.grey),
                  border: InputBorder.none,
                  contentPadding: EdgeInsets.all(15),
                  prefixIcon: Icon(
                    //location pin icon
                    Icons.location_on,
                    color: Color.fromRGBO(53, 214, 237, 1.000),
                  ),
                ),
              ),
            ),
            SizedBox(height: 20),
            // non-functional add plan button
            MaterialButton(
              onPressed: () {},
              height: 50,
              minWidth: double.infinity, //make button cover width of screen
              color: Color.fromARGB(255, 0, 180, 230),
              elevation: 0, // button has no shadow
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(
                  15,
                ), //rounded corners for button
              ),
              child: Text(
                'Save Plan',
                style: TextStyle(
                  color: Colors.white,
                  fontWeight: FontWeight.w600,
                  fontSize: 16,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
