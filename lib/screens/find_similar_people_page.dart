import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:travel_planning_app/screens/friend_requests_page.dart';
import '../providers/user_provider.dart';
import 'user_profile_page.dart';
import '../common/drawer.dart';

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
      drawer: const DrawerComponent(),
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
                SizedBox(
                  height: 20,
                ),
                Row(
                  children: [
                    Builder(
                      builder: (context) => IconButton(
                        icon: const Icon(Icons.menu, color: Colors.white),
                        onPressed: () => Scaffold.of(context).openDrawer(),
                      ),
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
                    // red notification at friend requests navigation button if there are pending received requests
                    Consumer<UserProvider>(
                      builder: (context, userProvider, _) {
                        final hasRequests = userProvider
                                .userData?.receivedFriendRequests.isNotEmpty ??
                            false;
                        return Stack(
                          alignment: Alignment.center,
                          children: [
                            IconButton(
                              icon: const Icon(Icons.person_search,
                                  color: Colors.white),
                              onPressed: () => Navigator.push(
                                context,
                                MaterialPageRoute(
                                    builder: (context) => FriendRequestsPage()),
                              ),
                            ),
                            if (hasRequests)
                              Positioned(
                                top: 10,
                                right: 10,
                                child: Container(
                                  width: 8,
                                  height: 8,
                                  decoration: BoxDecoration(
                                    color: Colors.red,
                                    shape: BoxShape.circle,
                                    border: Border.all(
                                      color: Color.fromRGBO(53, 214, 237, 1.0),
                                      width: 1.5,
                                    ),
                                  ),
                                ),
                              ),
                          ],
                        );
                      },
                    ),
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

  // Function to create a card for each user with friend request status
  Widget _createCard(Map<String, dynamic> user) {
    return Consumer<UserProvider>(
      builder: (context, userProvider, _) {
        // track if this user is already a friend
        bool isFriend =
            userProvider.userData?.friends.contains(user['id']) ?? false;
        // track if current user sent a request to this user
        bool hasSentRequest =
            userProvider.userData?.sentFriendRequests.contains(user['id']) ??
                false;
        // track if current user received request from this user
        bool hasReceivedRequest = userProvider.userData?.receivedFriendRequests
                .contains(user['id']) ??
            false;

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
            // display name of this user
            title: Text('${user['firstName']} ${user['lastName']}'),
            subtitle: Text('@${user['userName']}'),
            trailing: isFriend
                // if this user is a friend show remove friend button
                ? IconButton(
                    icon: Icon(Icons.person_remove, color: Colors.red),
                    onPressed: () async {
                      await userProvider.removeFriend(user['id']);
                    },
                  )
                // else if this user is sent a request, show cancel friend requuest button
                : hasSentRequest
                    ? IconButton(
                        icon: Icon(Icons.hourglass_top, color: Colors.orange),
                        onPressed: () async {
                          await userProvider.cancelFriendRequest(user['id']);
                        },
                      )
                    // else if received a request from this user, show accept/decline button
                    : hasReceivedRequest
                        ? Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              IconButton(
                                icon: Icon(Icons.check, color: Colors.green),
                                onPressed: () async {
                                  await userProvider
                                      .acceptFriendRequest(user['id']);
                                },
                              ),
                              IconButton(
                                icon: Icon(Icons.close, color: Colors.red),
                                onPressed: () async {
                                  await userProvider
                                      .declineFriendRequest(user['id']);
                                },
                              ),
                            ],
                          )
                        // else show add friend button
                        : IconButton(
                            icon: Icon(Icons.person_add,
                                color: Color.fromRGBO(53, 214, 237, 1.0)),
                            onPressed: () async {
                              await userProvider.sendFriendRequest(user['id']);
                            },
                          ),
            onTap: () => Navigator.push(
              context,
              MaterialPageRoute(
                  builder: (context) => UserProfilePage(user: user)),
            ),
          ),
        );
      },
    );
  }

  // Function to show similar users tab
  Widget _similarUsersTab() {
    return Consumer<UserProvider>(
      builder: (context, userProvider, _) {
        if (userProvider.userData != null) {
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

              final allUsers = snapshot.data ?? [];

              // Filter out users that we are already friends w/
              final users = allUsers.where((user) {
                final isFriend =
                    userProvider.userData!.friends.contains(user['id']);
                final hasSentRequest = userProvider.userData!.sentFriendRequests
                    .contains(user['id']);
                final hasReceivedRequest = userProvider
                    .userData!.receivedFriendRequests
                    .contains(user['id']);

                // only show if not friend and not pending request
                return !isFriend && !hasSentRequest && !hasReceivedRequest;
              }).toList();

              if (users.isEmpty) {
                return _emptyState('No similar users found');
              }

              return RefreshIndicator(
                onRefresh: () async {
                  await userProvider.fetchUserData();
                },
                child: ListView.builder(
                  itemCount: users.length,
                  itemBuilder: (context, index) => _createCard(users[index]),
                ),
              );
            },
          );
        }
        return const Center(
            child: CircularProgressIndicator(
                color: Color.fromRGBO(53, 214, 237, 1.0)));
      },
    );
  }

  // Function to show friends tab
  Widget _friendsTab() {
    return Consumer<UserProvider>(
      builder: (context, userProvider, _) {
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

            final friends = snapshot.data ?? [];
            if (friends.isEmpty) {
              return _emptyState('No friends found');
            }

            return ListView.builder(
              itemCount: friends.length,
              itemBuilder: (context, index) => _createCard(friends[index]),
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
