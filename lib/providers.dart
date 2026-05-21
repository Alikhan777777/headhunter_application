import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'data/repositories/db_repository.dart';
import 'models/user_dao.dart';
import 'models/chat_dao.dart';
import 'models/chat_message.dart';

final headhunterRepositoryProvider =
    NotifierProvider<HeadhunterRepository, HeadhunterState>(() {
  throw UnimplementedError();
});

final userDaoProvider = ChangeNotifierProvider<UserDao>((ref) {
  return UserDao();
});

final chatDaoProvider = Provider.family<ChatDao, String>((ref, chatRoomId) {
  return ChatDao(ref.watch(userDaoProvider), chatRoomId);
});

final chatMessagesProvider =
    StreamProvider.family<List<ChatMessage>, String>((ref, chatRoomId) {
  final chatDao = ref.watch(chatDaoProvider(chatRoomId));
  return chatDao.getMessageStream();
});

