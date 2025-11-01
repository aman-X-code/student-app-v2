// lib/core/providers/multimedia_provider.dart

import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../models/chat_model.dart';

final multimediaProvider =
    StateNotifierProvider<MultimediaNotifier, List<Chat>>((ref) {
  return MultimediaNotifier();
});

class MultimediaNotifier extends StateNotifier<List<Chat>> {
  MultimediaNotifier() : super(_getMockChats());

  static List<Chat> _getMockChats() {
    return [
      const Chat(
        groupName: 'St. Theresa\'s College',
        lastMessage: 'Math homework due tomorrow',
        sender: 'Mrs. Smith',
        time: '2:30 PM',
        unreadCount: 3,
        isGroup: true,
        avatarUrl: 'assets/images/school_logo.png',
        chatType: 'class',
      ),
    ];
  }
}
