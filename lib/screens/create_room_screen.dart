import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:golpo/models/user_model.dart';
import 'package:golpo/state_management/auth_provider.dart';
import 'package:golpo/state_management/user_provider.dart';
import 'package:golpo/state_management/room_provider.dart';
import 'package:golpo/screens/room_chat_screen.dart';
import 'package:golpo/widgets/glass_card.dart';
import 'package:golpo/widgets/glossy_button.dart';

class CreateRoomScreen extends StatefulWidget {
  const CreateRoomScreen({super.key});

  @override
  State<CreateRoomScreen> createState() => _CreateRoomScreenState();
}

class _CreateRoomScreenState extends State<CreateRoomScreen> {
  final TextEditingController roomNameController = TextEditingController();
  UserModel? selectedUser;
  bool isCreating = false;

  void createRoom() async {
    final authProvider = Provider.of<AuthProvider>(context, listen: false);
    final roomProvider = Provider.of<RoomProvider>(context, listen: false);

    if (roomNameController.text.trim().isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text("Please enter a room name")),
      );
      return;
    }

    if (selectedUser == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text("Please select a person")),
      );
      return;
    }

    setState(() {
      isCreating = true;
    });

    final String currentUserId = authProvider.currentUser!.id;

    final String roomId = await roomProvider.createRoom(
      name: roomNameController.text.trim(),
      createdBy: currentUserId,
      otherUserId: selectedUser!.id,
    );

    if (!mounted) return;

    Navigator.of(context).pushReplacement(
      MaterialPageRoute(
        builder: (context) => RoomChatScreen(
          roomId: roomId,
          otherUser: selectedUser!,
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final authProvider = Provider.of<AuthProvider>(context, listen: false);
    final userProvider = Provider.of<UserProvider>(context, listen: false);

    final String currentUserId = authProvider.currentUser!.id;

    return Scaffold(
      backgroundColor: const Color(0xFF160B2E),
      appBar: AppBar(
        title: Text(
          "New Room",
          style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold),
        ),
        backgroundColor: Colors.transparent,
        elevation: 0,
      ),
      body: Stack(
        children: [
          // Deep purple base gradient
          Container(
            decoration: const BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.topCenter,
                end: Alignment.bottomCenter,
                colors: [
                  Color(0xFF160B2E),
                  Color(0xFF2A1049),
                  Color(0xFF3B1454),
                ],
              ),
            ),
          ),

          // Glow - top right
          Positioned(
            top: -80,
            right: -60,
            child: Container(
              width: 260,
              height: 260,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                gradient: RadialGradient(
                  colors: [
                    Color(0xFFFF5677).withValues(alpha: 0.25),
                    Color(0xFFFF5677).withValues(alpha: 0.0),
                  ],
                ),
              ),
            ),
          ),

          SafeArea(
            child: Padding(
              padding: EdgeInsets.all(20.00),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    "Room name",
                    style: TextStyle(
                      fontWeight: FontWeight.bold,
                      fontSize: 16.00,
                      color: Colors.white,
                    ),
                  ),

                  SizedBox(height: 10.00),

                  GlassCard(
                    borderRadius: BorderRadius.circular(14),
                    tintOpacity: 0.14,
                    child: TextField(
                      controller: roomNameController,
                      style: TextStyle(color: Colors.white),
                      decoration: InputDecoration(
                        hintText: "e.g. Study Group, Trip Planning",
                        hintStyle: TextStyle(color: Colors.white54),
                        border: InputBorder.none,
                        contentPadding: EdgeInsets.symmetric(
                          horizontal: 16.00,
                          vertical: 14.00,
                        ),
                      ),
                    ),
                  ),

                  SizedBox(height: 25.00),

                  Text(
                    "Choose a person",
                    style: TextStyle(
                      fontWeight: FontWeight.bold,
                      fontSize: 16.00,
                      color: Colors.white,
                    ),
                  ),

                  SizedBox(height: 10.00),

                  Expanded(
                    child: StreamBuilder<List<UserModel>>(
                      stream: userProvider.getAllUsersExcept(currentUserId),
                      builder: (context, snapshot) {
                        if (snapshot.connectionState == ConnectionState.waiting) {
                          return Center(
                            child: CircularProgressIndicator(color: Colors.white70),
                          );
                        }

                        final users = snapshot.data ?? [];

                        if (users.isEmpty) {
                          return Center(
                            child: Text(
                              "No other users registered yet",
                              style: TextStyle(color: Colors.white54),
                            ),
                          );
                        }

                        return ListView.builder(
                          itemCount: users.length,
                          itemBuilder: (context, index) {
                            final UserModel user = users[index];
                            final bool isSelected = selectedUser?.id == user.id;

                            return Padding(
                              padding: EdgeInsets.only(bottom: 10.00),
                              child: GlassCard(
                                borderRadius: BorderRadius.circular(18),
                                tintOpacity: isSelected ? 0.22 : 0.12,
                                child: Material(
                                  color: Colors.transparent,
                                  child: InkWell(
                                    borderRadius: BorderRadius.circular(18),
                                    onTap: () {
                                      setState(() {
                                        selectedUser = user;
                                      });
                                    },
                                    child: Padding(
                                      padding: EdgeInsets.symmetric(
                                        horizontal: 14.00,
                                        vertical: 10.00,
                                      ),
                                      child: Row(
                                        children: [
                                          CircleAvatar(
                                            backgroundColor: Color(0xFFFF5677),
                                            child: Text(
                                              user.name.isNotEmpty
                                                  ? user.name[0].toUpperCase()
                                                  : "?",
                                              style: TextStyle(color: Colors.white),
                                            ),
                                          ),
                                          SizedBox(width: 14.00),
                                          Expanded(
                                            child: Column(
                                              crossAxisAlignment: CrossAxisAlignment.start,
                                              children: [
                                                Text(
                                                  user.name,
                                                  style: TextStyle(
                                                    color: Colors.white,
                                                    fontWeight: FontWeight.w600,
                                                  ),
                                                ),
                                                SizedBox(height: 3.00),
                                                Text(
                                                  user.email,
                                                  style: TextStyle(
                                                    color: Colors.white60,
                                                    fontSize: 12.50,
                                                  ),
                                                ),
                                              ],
                                            ),
                                          ),
                                          if (isSelected)
                                            Icon(
                                              Icons.check_circle,
                                              color: Color(0xFFFF5677),
                                            ),
                                        ],
                                      ),
                                    ),
                                  ),
                                ),
                              ),
                            );
                          },
                        );
                      },
                    ),
                  ),

                  SizedBox(height: 15.00),

                  GlossyButton(
                    label: "Create Room",
                    isLoading: isCreating,
                    onPressed: createRoom,
                    gradientColors: [Color(0xFFFF8C6B), Color(0xFFFF5677)],
                    shadowColor: Colors.black.withOpacity(0.30),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}