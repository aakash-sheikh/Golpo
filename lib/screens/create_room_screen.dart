import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:golpo/models/user_model.dart';
import 'package:golpo/state_management/auth_provider.dart';
import 'package:golpo/state_management/user_provider.dart';
import 'package:golpo/state_management/room_provider.dart';
import 'package:golpo/screens/room_chat_screen.dart';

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
      appBar: AppBar(
        title: Text(
          "New Room",
          style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold),
        ),
        backgroundColor: Color(0xFFFF5677),
      ),
      body: Padding(
        padding: EdgeInsets.all(20.00),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              "Room name",
              style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16.00),
            ),

            SizedBox(height: 10.00),

            TextField(
              controller: roomNameController,
              decoration: InputDecoration(
                hintText: "e.g. Study Group, Trip Planning",
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
              ),
            ),

            SizedBox(height: 25.00),

            Text(
              "Choose a person",
              style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16.00),
            ),

            SizedBox(height: 10.00),

            Expanded(
              child: StreamBuilder<List<UserModel>>(
                stream: userProvider.getAllUsersExcept(currentUserId),
                builder: (context, snapshot) {
                  if (snapshot.connectionState == ConnectionState.waiting) {
                    return Center(child: CircularProgressIndicator());
                  }

                  final users = snapshot.data ?? [];

                  if (users.isEmpty) {
                    return Center(child: Text("No other users registered yet"));
                  }

                  return ListView.builder(
                    itemCount: users.length,
                    itemBuilder: (context, index) {
                      final UserModel user = users[index];
                      final bool isSelected = selectedUser?.id == user.id;

                      return Card(
                        color: isSelected ? Color(0xFFFF5677).withValues(alpha: 0.15) : null,
                        child: ListTile(
                          leading: CircleAvatar(
                            backgroundColor: Color(0xFFFF5677),
                            child: Text(
                              user.name.isNotEmpty ? user.name[0].toUpperCase() : "?",
                              style: TextStyle(color: Colors.white),
                            ),
                          ),
                          title: Text(user.name),
                          subtitle: Text(user.email),
                          trailing: isSelected
                              ? Icon(Icons.check_circle, color: Color(0xFFFF5677))
                              : null,
                          onTap: () {
                            setState(() {
                              selectedUser = user;
                            });
                          },
                        ),
                      );
                    },
                  );
                },
              ),
            ),

            SizedBox(height: 15.00),

            SizedBox(
              width: double.infinity,
              child: ElevatedButton(
                onPressed: isCreating ? null : createRoom,
                style: ElevatedButton.styleFrom(
                  padding: EdgeInsets.symmetric(vertical: 15.00),
                  backgroundColor: Color(0xFFFF5677),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                ),
                child: isCreating
                    ? CircularProgressIndicator(color: Colors.white)
                    : Text(
                        "Create Room",
                        style: TextStyle(color: Colors.white, fontSize: 16.00, fontWeight: FontWeight.bold),
                      ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}