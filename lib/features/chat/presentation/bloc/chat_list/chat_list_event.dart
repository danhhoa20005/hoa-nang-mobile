import 'package:equatable/equatable.dart';
import '../../../domain/entities/chat_contact.dart';

/// Tập hợp sự kiện của [ChatListBloc] quản lý danh sách cuộc trò chuyện và danh bạ.
sealed class ChatListEvent extends Equatable {
  const ChatListEvent();

  @override
  List<Object?> get props => const [];
}

/// Sự kiện tải đồng thời danh sách cuộc trò chuyện và danh bạ liên hệ:
/// - (1) Nguồn kích hoạt: Khởi tạo [ChatListPage] hoặc kéo làm mới tại [ChatListForm].
/// - (2) Dữ liệu truyền vào: Từ khóa tìm kiếm danh bạ [search] (tùy chọn).
/// - (3) Trạng thái/UseCase thực thi: Gọi [GetChatConversationsUseCase] và [GetChatContactsUseCase].
final class ChatListRequested extends ChatListEvent {
  const ChatListRequested({this.search});

  final String? search;

  @override
  List<Object?> get props => [search];
}

/// Sự kiện người dùng chọn một liên hệ trong danh bạ để bắt đầu hoặc mở lại cuộc trò chuyện:
/// - (1) Nguồn kích hoạt: Bấm chọn một liên hệ trong [ChatContactSheet] hoặc [ChatListForm].
/// - (2) Dữ liệu truyền vào: Đối tượng [contact] chứa `userId` người nhận và `studentId` học sinh.
/// - (3) Trạng thái/UseCase thực thi: Chặn bấm trùng bằng `isOpening`, gọi [OpenChatConversationUseCase] để nhận `openedConversationId`.
final class ChatContactConversationOpened extends ChatListEvent {
  const ChatContactConversationOpened(this.contact);

  final ChatContact contact;

  @override
  List<Object?> get props => [contact];
}

/// Sự kiện xóa trạng thái điều hướng sau khi đã mở màn hình phòng chat:
/// - (1) Nguồn kích hoạt: `BlocListener` trong [ChatListForm] sau khi `Navigator.pushNamed` hoàn tất.
/// - (2) Dữ liệu truyền vào: Không có.
/// - (3) Trạng thái/UseCase thực thi: Đặt `openedConversationId = null` để tránh điều hướng lặp.
final class ChatOpenedNavigationCleared extends ChatListEvent {
  const ChatOpenedNavigationCleared();
}
