import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/chat_provider.dart';
import '../models/contact_model.dart';

class FriendsScreen extends StatelessWidget {
  const FriendsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return DefaultTabController(
      length: 2,
      child: Scaffold(
        appBar: AppBar(
          title: const Text('Teman & Perangkat'),
          bottom: const TabBar(
            tabs: [
              Tab(text: 'Teman Saya'),
              Tab(text: 'Ditemukan'),
            ],
            labelColor: Colors.white,
            indicatorColor: Colors.white,
          ),
        ),
        body: const TabBarView(
          children: [
            MyFriendsTab(),
            DiscoveredPeersTab(),
          ],
        ),
      ),
    );
  }
}

class MyFriendsTab extends StatelessWidget {
  const MyFriendsTab({super.key});

  @override
  Widget build(BuildContext context) {
    return Consumer<ChatProvider>(
      builder: (context, chatProvider, child) {
        if (chatProvider.friends.isEmpty) {
          return const Center(
            child: Text('Belum ada teman yang disimpan.'),
          );
        }

        return ListView.builder(
          itemCount: chatProvider.friends.length,
          itemBuilder: (context, index) {
            final friend = chatProvider.friends[index];
            return ListTile(
              leading: CircleAvatar(
                backgroundColor: Colors.blueGrey,
                child: Text(friend.name[0].toUpperCase(), style: const TextStyle(color: Colors.white)),
              ),
              title: Text(friend.name),
              subtitle: Text(friend.phoneNumber),
              trailing: const Icon(Icons.chat_bubble_outline),
              onTap: () {
                // Navigate to Private Chat with this friend
              },
            );
          },
        );
      },
    );
  }
}

class DiscoveredPeersTab extends StatelessWidget {
  const DiscoveredPeersTab({super.key});

  @override
  Widget build(BuildContext context) {
    return Consumer<ChatProvider>(
      builder: (context, chatProvider, child) {
        if (chatProvider.connectedDevices.isEmpty) {
          return Center(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                const Text('Tidak ada perangkat di sekitar.'),
                const SizedBox(height: 16),
                ElevatedButton.icon(
                  onPressed: () => chatProvider.startP2P(),
                  icon: const Icon(Icons.refresh),
                  label: const Text('Cari Perangkat'),
                ),
              ],
            ),
          );
        }

        return ListView.builder(
          itemCount: chatProvider.connectedDevices.length,
          itemBuilder: (context, index) {
            final device = chatProvider.connectedDevices[index];
            final isAlreadyFriend = chatProvider.friends.any((f) => f.id == device.id);

            return ListTile(
              leading: const CircleAvatar(
                child: Icon(Icons.devices),
              ),
              title: Text(device.name),
              subtitle: const Text('Perangkat terhubung'),
              trailing: isAlreadyFriend 
                ? const Icon(Icons.check_circle, color: Colors.green)
                : IconButton(
                    icon: const Icon(Icons.person_add),
                    onPressed: () => chatProvider.addFriend(device),
                    tooltip: 'Tambah Teman',
                  ),
            );
          },
        );
      },
    );
  }
}
