import 'package:equatable/equatable.dart';
import '../repositories/chat_repository.dart';

/// Tham số mở cuộc trò chuyện [OpenChatConversationUseCase].
class OpenChatConversationParams extends Equatable {
  const OpenChatConversationParams({
    required this.userId,
    required this.studentId,
  });

  final String userId;
  final String studentId;

  @override
  List<Object?> get props => [userId, studentId];
}

/// Tác vụ nghiệp vụ: Mở hoặc tạo mới cuộc trò chuyện giữa Phụ huynh và Giáo viên (`POST /api/chat/conversations`).
class OpenChatConversationUseCase {
  const OpenChatConversationUseCase(this._repository);

  final ChatRepository _repository;

  Future<String> call(OpenChatConversationParams params) {
    return _repository.openConversation(
      userId: params.userId,
      studentId: params.studentId,
    );
  }
}
