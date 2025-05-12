import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:google_fonts/google_fonts.dart';
import '../providers/user_provider.dart';
import 'user_profile_page.dart';

class FindSimilarPeoplePage extends StatefulWidget {
  @override
  _FindSimilarPeoplePageState createState() => _FindSimilarPeoplePageState();
}

class _FindSimilarPeoplePageState extends State<FindSimilarPeoplePage>
    with SingleTickerProviderStateMixin {
  late TabController _tabController;
  late UserProvider userProvider;

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 2, vsync: this);
  }

  @override
  void dispose() {
    _tabController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    userProvider = Provider.of<UserProvider>(context);

    return Scaffold(
      body: Column(
        children: [
          Container(
            decoration: const BoxDecoration(
              gradient: LinearGradient(
                colors: [
                  Color.fromRGBO(53, 214, 237, 1.0),
                  Color.fromRGBO(101, 221, 239, 1.0),
                ],
              ),
            ),
            padding: EdgeInsets.only(top: MediaQuery.of(context).padding.top),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    IconButton(
                      icon: const Icon(Icons.arrow_back, color: Colors.white),
                      onPressed: () => Navigator.pop(context),
                    ),
                    Expanded(
                      child: Center(
                        child: Text(
                          'Find People',
                          style: GoogleFonts.poppins(
                            fontSize: 22,
                            fontWeight: FontWeight.w700,
                            color: Colors.white,
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(width: 48),
                  ],
                ),
                TabBar(
                  controller: _tabController,
                  tabs: const [
                    Tab(text: 'Similar Users'),
                    Tab(text: 'Friends'),
                  ],
                  labelColor: Colors.white,
                  unselectedLabelColor: Colors.white70,
                  indicatorColor: Colors.white,
                ),
              ],
            ),
          ),
          Expanded(
            child: TabBarView(
              controller: _tabController,
              children: [
                _similarUsersTab(),
                _friendsTab(),
              ],
            ),
          ),
        ],
      ),
    );
  }

  // Function to create a card for each user
  Widget _createCard(Map<String, dynamic> user, {bool showAddFriend = true}) {
    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(15),
        boxShadow: const [
          BoxShadow(
            color: Color.fromRGBO(63, 202, 227, 0.15),
            blurRadius: 10,
            offset: Offset(0, 6),
            spreadRadius: 3,
          ),
        ],
      ),
      child: ListTile(
        leading: CircleAvatar(
          backgroundColor: const Color.fromRGBO(53, 214, 237, 1.0),
          child: Text(user['firstName']?[0] ?? '?',
              style: const TextStyle(color: Colors.white)),
        ),
        title: Text('${user['firstName']} ${user['lastName']}'),
        subtitle: Text('@${user['userName']}'),
        trailing: IconButton(
          icon: Icon(
            showAddFriend ? Icons.person_add : Icons.person_remove,
            color: const Color.fromRGBO(53, 214, 237, 1.0),
          ),
          // Add or remove friend based on the button state
          onPressed: () {
            if (showAddFriend) {
              userProvider.addFriend(user['id']);
            } else {
              userProvider.removeFriend(user['id']);
            }
          },
        ),
        // Navigate to user profile page on tap
        onTap: () => Navigator.push(
          context,
          MaterialPageRoute(builder: (context) => UserProfilePage(user: user)),
        ),
      ),
    );
  }

  // Function to show similar users tab
  Widget _similarUsersTab() {
    return FutureBuilder<List<Map<String, dynamic>>>(
      future: userProvider.findSimilarUsers(),
      builder: (context, snapshot) {
        if (snapshot.connectionState == ConnectionState.waiting) {
          return const Center(
              child: CircularProgressIndicator(
                  color: Color.fromRGBO(53, 214, 237, 1.0)));
        }
        if (snapshot.hasError) {
          return Center(child: Text('Error: ${snapshot.error}'));
        }
        if (!snapshot.hasData || snapshot.data!.isEmpty) {
          return _emptyState('No similar users found');
        }

        final users = snapshot.data!; // List of similar users
        return ListView.builder(
          itemCount: users.length,
          itemBuilder: (context, index) => _createCard(users[index]),
        );
      },
    );
  }

  // Function to show friends tab
  Widget _friendsTab() {
    return FutureBuilder<List<Map<String, dynamic>>>(
      future: userProvider.getCurrentUserFriends(),
      builder: (context, snapshot) {
        if (snapshot.connectionState == ConnectionState.waiting) {
          return const Center(
              child: CircularProgressIndicator(
                  color: Color.fromRGBO(53, 214, 237, 1.0)));
        }
        if (snapshot.hasError) {
          return Center(child: Text('Error: ${snapshot.error}'));
        }
        if (!snapshot.hasData || snapshot.data!.isEmpty) {
          return _emptyState('No friends found');
        }

        return ListView.builder(
          // ListView to display friends
          itemCount: snapshot.data!.length,
          itemBuilder: (context, index) =>
              _createCard(snapshot.data![index], showAddFriend: false),
        );
      },
    );
  }

  // Function to show empty state when no data is available
  Widget _emptyState(String message) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 40),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Icon(Icons.group_outlined, size: 80, color: Colors.grey),
            const SizedBox(height: 16),
            Text(message,
                style: const TextStyle(fontSize: 18, color: Colors.grey)),
            const SizedBox(height: 8),
            const Text(
              'Discover and add people to build your travel circle.',
              textAlign: TextAlign.center,
              style: TextStyle(color: Colors.grey),
            ),
          ],
        ),
      ),
    );
  }
}
