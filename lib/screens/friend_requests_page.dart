import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:google_fonts/google_fonts.dart';
import '../providers/user_provider.dart';
import 'user_profile_page.dart';

class FriendRequestsPage extends StatefulWidget {
  @override
  _FriendRequestsPageState createState() => _FriendRequestsPageState();
}

class _FriendRequestsPageState extends State<FriendRequestsPage>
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
                SizedBox(height: 20),
                Row(
                  children: [
                    IconButton(
                      icon: const Icon(Icons.arrow_back, color: Colors.white),
                      onPressed: () => Navigator.pop(context),
                    ),
                    Expanded(
                      child: Center(
                        child: Text(
                          'Friend Requests',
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
                    Tab(text: 'Received'),
                    Tab(text: 'Sent'),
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
                _receivedRequestsTab(),
                _sentRequestsTab(),
              ],
            ),
          ),
        ],
      ),
    );
  }

  // Function to create a card for each request
  Widget _createRequestCard(Map<String, dynamic> user, bool isReceived) {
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
        trailing: isReceived
            ? Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  IconButton(
                    icon: Icon(Icons.check, color: Colors.green),
                    onPressed: () async {
                      await userProvider.acceptFriendRequest(user['id']);
                    },
                  ),
                  IconButton(
                    icon: Icon(Icons.close, color: Colors.red),
                    onPressed: () async {
                      await userProvider.declineFriendRequest(user['id']);
                    },
                  ),
                ],
              )
            : IconButton(
                icon: Icon(Icons.hourglass_top, color: Colors.orange),
                onPressed: () async {
                  await userProvider.cancelFriendRequest(user['id']);
                },
              ),
        onTap: () async {
          final completeUser = await userProvider.getUserById(user['id']);
          if (completeUser != null) {
            Navigator.push(
              context,
              MaterialPageRoute(
                builder: (context) => UserProfilePage(user: completeUser),
              ),
            );
          }
        },
      ),
    );
  }

  // Function to show received requests tab
  Widget _receivedRequestsTab() {
    return Consumer<UserProvider>(
      builder: (context, userProvider, _) {
        return FutureBuilder<List<Map<String, dynamic>>>(
          future: userProvider.getFriendRequests(),
          builder: (context, snapshot) {
            if (snapshot.connectionState == ConnectionState.waiting) {
              return const Center(
                  child: CircularProgressIndicator(
                      color: Color.fromRGBO(53, 214, 237, 1.0)));
            }
            if (snapshot.hasError) {
              return Center(child: Text('Error: ${snapshot.error}'));
            }

            final requests = snapshot.data ?? [];
            if (requests.isEmpty) {
              return _emptyState('No received requests');
            }

            return RefreshIndicator(
              onRefresh: () async {
                await userProvider.fetchUserData();
              },
              child: ListView.builder(
                itemCount: requests.length,
                itemBuilder: (context, index) =>
                    _createRequestCard(requests[index], true),
              ),
            );
          },
        );
      },
    );
  }

  // Function to show sent requests tab
  Widget _sentRequestsTab() {
    return Consumer<UserProvider>(
      builder: (context, userProvider, _) {
        return FutureBuilder<List<Map<String, dynamic>>>(
          future: userProvider.getFriendRequests(sent: true),
          builder: (context, snapshot) {
            if (snapshot.connectionState == ConnectionState.waiting) {
              return const Center(
                  child: CircularProgressIndicator(
                      color: Color.fromRGBO(53, 214, 237, 1.0)));
            }
            if (snapshot.hasError) {
              return Center(child: Text('Error: ${snapshot.error}'));
            }

            final requests = snapshot.data ?? [];
            if (requests.isEmpty) {
              return _emptyState('No sent requests');
            }

            return RefreshIndicator(
              onRefresh: () async {
                await userProvider.fetchUserData();
              },
              child: ListView.builder(
                itemCount: requests.length,
                itemBuilder: (context, index) =>
                    _createRequestCard(requests[index], false),
              ),
            );
          },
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
              'You currently have no friend requests in this section.',
              textAlign: TextAlign.center,
              style: TextStyle(color: Colors.grey),
            ),
          ],
        ),
      ),
    );
  }
}
