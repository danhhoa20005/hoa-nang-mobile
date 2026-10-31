import '../entities/chat_contact.dart';
import '../repositories/chat_repository.dart';

/// Tác vụ nghiệp vụ: Lấy danh bạ liên hệ được phép trò chuyện (`GET /api/chat/contacts`).
class GetChatContactsUseCase {
  const GetChatContactsUseCase(this._repository);

  final ChatRepository _repository;

  Future<List<ChatContact>> call({String? search}) {
    return _repository.getContacts(search: search);
  }
}
