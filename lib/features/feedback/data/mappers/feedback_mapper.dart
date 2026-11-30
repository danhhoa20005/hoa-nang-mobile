import '../../../../core/network/api_response.dart';
import '../../domain/entities/parent_feedback.dart';

/// Mapper `/parent-feedback` — đối chiếu response local đã kiểm chứng:
/// `{_id,studentId,studentName,category,subject,message,status,response,responderName,respondedAt,createdAt}`.
abstract final class FeedbackMapper {
  static ParentFeedback fromJson(JsonMap json) => ParentFeedback(
    id: json.id('_id') ?? '',
    subject: json.strOr('subject'),
    message: json.strOr('message'),
    category: FeedbackCategory.fromApi(json.str('category')),
    status: json.strOr('status', 'pending'),
    studentId: json.id('studentId'),
    studentName: json.strOr('studentName'),
    response: json.strOr('response'),
    responderName: json.strOr('responderName'),
    respondedAt: json.dateTime('respondedAt'),
    createdAt: json.dateTime('createdAt'),
  );

  static JsonMap toJson(FeedbackDraft draft) => {
    'studentId': draft.studentId,
    'category': draft.category.name,
    'subject': draft.subject,
    'message': draft.message,
  };
}
