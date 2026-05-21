import 'dart:convert';
import 'dart:typed_data';
import 'package:flutter/foundation.dart';
import 'package:nearby_connections/nearby_connections.dart';
import '../models/message_model.dart';
import '../models/contact_model.dart';

class ChatProvider extends ChangeNotifier {
  final Strategy strategy = Strategy.P2P_STAR;
  final String userName = "User_${DateTime.now().millisecond}"; // Placeholder
  
  // Perangkat yang saat ini terhubung (P2P)
  List<ContactModel> connectedDevices = [];
  
  // Riwayat chat: Key 'global' untuk chat global, ID endpoint untuk chat pribadi
  Map<String, List<MessageModel>> chatHistory = {
    'global': [],
  };
  
  // List teman yang disimpan secara permanen
  List<ContactModel> friends = [];
  
  bool isAdvertising = false;
  bool isDiscovering = false;

  late Box<ContactModel> _friendsBox;

  ChatProvider() {
    _initHive();
  }

  Future<void> _initHive() async {
    _friendsBox = await Hive.openBox<ContactModel>('friends');
    friends = _friendsBox.values.toList();
    notifyListeners();
  }

  void startP2P() async {
    try {
      // Start Advertising
      bool a = await Nearby().startAdvertising(
        userName,
        strategy,
        onConnectionInitiated: onConnectionInitiated,
        onConnectionResult: (id, status) {
          if (status == Status.CONNECTED) {
            debugPrint("Connected to $id");
          }
        },
        onDisconnected: (id) {
          connectedDevices.removeWhere((element) => element.id == id);
          notifyListeners();
        },
      );
      isAdvertising = a;

      // Start Discovery
      bool d = await Nearby().startDiscovery(
        userName,
        strategy,
        onEndpointFound: (id, name, serviceId) {
          debugPrint("Found endpoint: $name ($id)");
          // Auto request connection for demo
          Nearby().requestConnection(
            userName,
            id,
            onConnectionInitiated: onConnectionInitiated,
            onConnectionResult: (id, status) {
               if (status == Status.CONNECTED) {
                 debugPrint("Connected result: Success for $id");
               }
            },
            onDisconnected: (id) {
               connectedDevices.removeWhere((element) => element.id == id);
               notifyListeners();
            },
          );
        },
        onEndpointLost: (id) {},
      );
      isDiscovering = d;
      notifyListeners();
    } catch (e) {
      debugPrint("Error starting P2P: $e");
    }
  }

  void onConnectionInitiated(String id, ConnectionInfo info) {
    Nearby().acceptConnection(
      id,
      onPayLoadRecieved: (endpointId, payload) {
        if (payload.type == PayloadType.BYTES) {
          String str = String.fromCharCodes(payload.bytes!);
          var data = jsonDecode(str);
          
          MessageModel msg = MessageModel(
            id: data['id'],
            senderId: endpointId,
            senderName: data['senderName'],
            content: data['content'],
            timestamp: DateTime.parse(data['timestamp']),
            isMe: false,
            isGlobal: data['isGlobal'] ?? false,
          );
          
          if (msg.isGlobal) {
            _addMessage('global', msg);
          } else {
            _addMessage(endpointId, msg);
          }
        }
      },
    );
    
    // Tambahkan ke perangkat yang terhubung
    if (!connectedDevices.any((d) => d.id == id)) {
      connectedDevices.add(ContactModel(
        id: id, 
        name: info.endpointName, 
        phoneNumber: "P2P Device", 
        isOnline: true
      ));
    }
    notifyListeners();
  }

  // Kirim pesan ke teman tertentu (Private Chat)
  void sendMessage(String endpointId, String content) async {
    MessageModel msg = MessageModel.text(
      senderId: "me",
      senderName: userName,
      content: content,
      isMe: true,
      isGlobal: false,
    );

    String data = jsonEncode({
      'id': msg.id,
      'senderName': msg.senderName,
      'content': msg.content,
      'timestamp': msg.timestamp.toIso8601String(),
      'isGlobal': false,
    });

    Nearby().sendBytesPayload(endpointId, Uint8List.fromList(data.codeUnits));
    _addMessage(endpointId, msg);
  }

  // Kirim pesan ke semua orang yang terhubung (Global Chat)
  void sendGlobalMessage(String content) async {
    MessageModel msg = MessageModel.text(
      senderId: "me",
      senderName: userName,
      content: content,
      isMe: true,
      isGlobal: true,
    );

    String data = jsonEncode({
      'id': msg.id,
      'senderName': msg.senderName,
      'content': msg.content,
      'timestamp': msg.timestamp.toIso8601String(),
      'isGlobal': true,
    });

    // Broadcast ke semua perangkat yang terhubung
    for (var device in connectedDevices) {
      Nearby().sendBytesPayload(device.id, Uint8List.fromList(data.codeUnits));
    }

    _addMessage('global', msg);
  }

  // Simpan teman ke database lokal
  void addFriend(ContactModel contact) async {
    if (!friends.any((f) => f.id == contact.id)) {
      await _friendsBox.add(contact);
      friends = _friendsBox.values.toList();
      notifyListeners();
    }
  }

  void _addMessage(String chatKey, MessageModel msg) {
    if (!chatHistory.containsKey(chatKey)) {
      chatHistory[chatKey] = [];
    }
    chatHistory[chatKey]!.add(msg);
    notifyListeners();
  }
}
