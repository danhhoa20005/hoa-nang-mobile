/// Bộ nhớ đệm bản nháp tin nhắn theo phiên đăng nhập (CHỈ lưu trong RAM, không ghi xuống đĩa).
///
/// SECURITY:
/// - Tuân thủ `.agents/rules/03-security-and-privacy.md`: tuyệt đối không lưu nội dung trao đổi
///   về trẻ em xuống `SharedPreferences`, SQLite hay tệp cục bộ.
/// - Xóa trắng ngay lập tức qua [clearAll] mỗi khi đăng xuất hoặc đổi tài khoản/trường.
abstract final class ChatDraftMemory {
  static const int maxCachedConversations = 64;
  static final Map<String, String> _drafts = <String, String>{};
  static int _generation = 0;

  static int get generation => _generation;

  static String read(String conversationId) {
    if (conversationId.isEmpty) return '';
    return _drafts[conversationId] ?? '';
  }

  static void write(String conversationId, String text, {int? expectedGeneration}) {
    if (conversationId.isEmpty) return;
    if (expectedGeneration != null && expectedGeneration != _generation) return;
    if (text.trim().isEmpty) {
      _drafts.remove(conversationId);
      return;
    }
    _drafts.remove(conversationId);
    while (_drafts.length >= maxCachedConversations) {
      _drafts.remove(_drafts.keys.first);
    }
    _drafts[conversationId] = text;
  }

  static void remove(String conversationId) {
    if (conversationId.isEmpty) return;
    _drafts.remove(conversationId);
  }

  static void clearAll() {
    _generation++;
    _drafts.clear();
  }
}
