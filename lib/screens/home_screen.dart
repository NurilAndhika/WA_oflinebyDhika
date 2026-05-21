import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/chat_provider.dart';
import 'global_chat_screen.dart';
import 'friends_screen.dart';
import '../models/contact_model.dart';
import 'private_chat_screen.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  int _currentIndex = 0;

  final List<Widget> _screens = [
    const ChatListTab(),
    const GlobalChatScreen(),
    const FriendsScreen(),
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: _screens[_currentIndex],
      bottomNavigationBar: BottomNavigationBar(
        currentIndex: _currentIndex,
        onTap: (index) {
          setState(() {
            _currentIndex = index;
          });
        },
        items: const [
          BottomNavigationBarItem(
            icon: Icon(Icons.chat),
            label: 'Chat',
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.public),
            label: 'Global',
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.people),
            label: 'Teman',
          ),
        ],
      ),
    );
  }
}

class ChatListTab extends StatelessWidget {
  const ChatListTab({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('NgoChat'),
        actions: [
          IconButton(
            icon: const Icon(Icons.search),
            onPressed: () {},
          ),
        ],
      ),
      body: Consumer<ChatProvider>(
        builder: (context, chatProvider, child) {
          final privateChats = chatProvider.chatHistory.keys
              .where((key) => key != 'global')
              .toList();

          if (privateChats.isEmpty) {
            return const Center(
              child: Text('Belum ada chat pribadi.'),
            );
          }

          return ListView.builder(
            itemCount: privateChats.length,
            itemBuilder: (context, index) {
              final endpointId = privateChats[index];
              final messages = chatProvider.chatHistory[endpointId]!;
              final lastMessage = messages.last;
              
              ContactModel device;
              try {
                device = chatProvider.connectedDevices.firstWhere(
                  (d) => d.id == endpointId,
                );
              } catch (_) {
                try {
                  device = chatProvider.friends.firstWhere(
                    (f) => f.id == endpointId,
                  );
                } catch (_) {
                  device = ContactModel(id: endpointId, name: "Unknown", phoneNumber: "");
                }
              }

              return ListTile(
                leading: CircleAvatar(
                  backgroundColor: Theme.of(context).primaryColor,
                  child: Text(device.name[0].toUpperCase(), style: const TextStyle(color: Colors.white)),
                ),
                title: Text(device.name),
                subtitle: Text(lastMessage.content, maxLines: 1, overflow: TextOverflow.ellipsis),
                trailing: Text(
                  "${lastMessage.timestamp.hour}:${lastMessage.timestamp.minute.toString().padLeft(2, '0')}",
                  style: const TextStyle(fontSize: 12),
                ),
                onTap: () {
                  Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (context) => PrivateChatScreen(contact: device),
                    ),
                  );
                },
              );
            },
          );
        },
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: () {
          context.read<ChatProvider>().startP2P();
        },
        child: const Icon(Icons.wifi_tethering),
      ),
    );
  }
}
