import 'package:flutter_bloc/flutter_bloc.dart';
import '../core/network/api_client.dart';
import '../features/chat/data/datasources/chat_remote_data_source.dart';
import '../features/chat/data/repositories/chat_repository_impl.dart';
import '../features/chat/domain/usecases/get_chat_contacts_usecase.dart';
import '../features/chat/domain/usecases/get_chat_conversations_usecase.dart';
import '../features/chat/domain/usecases/get_chat_messages_usecase.dart';
import '../features/chat/domain/usecases/mark_chat_conversation_read_usecase.dart';
import '../features/chat/domain/usecases/open_chat_conversation_usecase.dart';
import '../features/chat/domain/usecases/send_chat_message_usecase.dart';
import '../features/feedback/data/datasources/feedback_remote_data_source.dart';
import '../features/feedback/data/repositories/feedback_repository_impl.dart';
import '../features/feedback/domain/usecases/create_parent_feedback_usecase.dart';
import '../features/feedback/domain/usecases/create_teacher_evaluation_usecase.dart';
import '../features/feedback/domain/usecases/get_evaluation_context_usecase.dart';
import '../features/feedback/domain/usecases/get_parent_feedbacks_usecase.dart';
import '../features/profile_change/data/datasources/profile_change_remote_data_source.dart';
import '../features/profile_change/data/repositories/profile_change_repository_impl.dart';
import '../features/profile_change/domain/usecases/create_profile_change_request_usecase.dart';
import '../features/profile_change/domain/usecases/get_profile_change_requests_usecase.dart';

/// Nhóm khởi tạo các `RepositoryProvider` cho 3 phân hệ mở rộng giai đoạn P1
/// (`chat`, `profile_change`, `feedback`) nhằm giữ `AppDependencies` ngắn gọn.
abstract final class P1FeatureProviders {
  static List<RepositoryProvider<dynamic>> build(ApiClient apiClient) {
    final chatRepo = ChatRepositoryImpl(
      remoteDataSource: ChatRemoteDataSourceImpl(apiClient),
    );
    final profileChangeRepo = ProfileChangeRepositoryImpl(
      remoteDataSource: ProfileChangeRemoteDataSourceImpl(apiClient),
    );
    final feedbackRepo = FeedbackRepositoryImpl(
      remoteDataSource: FeedbackRemoteDataSourceImpl(apiClient),
    );

    final providers = [
      RepositoryProvider.value(value: GetChatContactsUseCase(chatRepo)),
      RepositoryProvider.value(value: GetChatConversationsUseCase(chatRepo)),
      RepositoryProvider.value(value: OpenChatConversationUseCase(chatRepo)),
      RepositoryProvider.value(value: GetChatMessagesUseCase(chatRepo)),
      RepositoryProvider.value(value: SendChatMessageUseCase(chatRepo)),
      RepositoryProvider.value(
        value: MarkChatConversationReadUseCase(chatRepo),
      ),
      RepositoryProvider.value(
        value: GetProfileChangeRequestsUseCase(profileChangeRepo),
      ),
      RepositoryProvider.value(
        value: CreateProfileChangeRequestUseCase(profileChangeRepo),
      ),
      RepositoryProvider.value(value: GetParentFeedbacksUseCase(feedbackRepo)),
      RepositoryProvider.value(
        value: CreateParentFeedbackUseCase(feedbackRepo),
      ),
      RepositoryProvider.value(
        value: GetEvaluationContextUseCase(feedbackRepo),
      ),
      RepositoryProvider.value(
        value: CreateTeacherEvaluationUseCase(feedbackRepo),
      ),
    ];
    return providers;
  }
}
