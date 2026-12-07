/// Bộ nhớ đệm bản nháp tin nhắn theo phiên đăng nhập (CHỈ lưu trong RAM, không ghi xuống đĩa).
///
/// SECURITY:
/// - Tuân thủ `.agents/rules/03-security-and-privacy.md`: tuyệt đối không lưu nội dung trao đổi
///   về trẻ em xuống `SharedPreferences`, SQLite hay tệp cục bộ.
/// - Xóa trắng ngay lập tức qua [clearAll] mỗi khi đăng xuất hoặc đổi tài khoản/trường.
abstract final class ChatDraftMemory {
  static final Map<String, String> _drafts = <String, String>{};

  static String read(String conversationId) {
    if (conversationId.isEmpty) return '';
    return _drafts[conversationId] ?? '';
  }

  static void write(String conversationId, String text) {
    if (conversationId.isEmpty) return;
    if (text.trim().isEmpty) {
      _drafts.remove(conversationId);
    } else {
      _drafts[conversationId] = text;
    }
  }

  static void remove(String conversationId) {
    if (conversationId.isEmpty) return;
    _drafts.remove(conversationId);
  }

  static void clearAll() => _drafts.clear();
}
