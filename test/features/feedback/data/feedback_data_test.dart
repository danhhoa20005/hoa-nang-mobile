import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:school_mobile/core/errors/app_exception.dart';
import 'package:school_mobile/core/errors/failure.dart';
import 'package:school_mobile/core/network/api_client.dart';
import 'package:school_mobile/core/network/api_endpoints.dart';
import 'package:school_mobile/core/result/cancellation.dart';
import 'package:school_mobile/features/feedback/data/mappers/feedback_mapper.dart';
import 'package:school_mobile/features/feedback/data/repositories/feedback_repository_impl.dart';
import 'package:school_mobile/features/feedback/domain/entities/parent_feedback.dart';
import 'package:school_mobile/features/feedback/domain/usecases/feedback_usecases.dart';

class _MockApiClient extends Mock implements ApiClient {}

void main() {
  group('FeedbackMapper', () {
    test('map đủ trường, xử lý studentId populate và category hợp lệ', () {
      final item = FeedbackMapper.fromJson({
        '_id': 'fb-1',
        'studentId': {'_id': 'stu-1', 'fullName': 'Bé A'},
        'studentName': 'Bé A',
        'category': 'service',
        'subject': 'Đề xuất thực đơn',
        'message': 'Mong trường bổ sung thêm sữa hạt buổi xế.',
        'status': 'responded',
        'response': 'Nhà trường đã ghi nhận đề xuất.',
        'responderName': 'Cô Hiệu Trưởng',
        'respondedAt': '2026-11-30T05:00:00.000Z',
        'createdAt': '2026-11-30T04:00:00.000Z',
      });

      expect(item.id, 'fb-1');
      expect(item.studentId, 'stu-1');
      expect(item.studentName, 'Bé A');
      expect(item.category, FeedbackCategory.service);
      expect(item.status, 'responded');
      expect(item.hasResponse, isTrue);
      expect(item.responderName, 'Cô Hiệu Trưởng');
      expect(item.respondedAt, isNotNull);
      expect(item.createdAt, isNotNull);
    });

    test('trường null / category lạ quy về giá trị mặc định an toàn', () {
      final item = FeedbackMapper.fromJson({
        '_id': 'fb-2',
        'studentId': null,
        'category': 'unknown_future_category',
        'subject': null,
        'message': null,
        'status': null,
        'response': null,
      });

      expect(item.id, 'fb-2');
      expect(item.studentId, isNull);
      expect(item.category, FeedbackCategory.general);
      expect(item.status, 'pending');
      expect(item.hasResponse, isFalse);
    });

    test('toJson đóng gói đúng payload gửi lên server', () {
      const draft = FeedbackDraft(
        studentId: 'stu-1',
        category: FeedbackCategory.health,
        subject: 'Lưu ý dị ứng',
        message: 'Bé dị ứng hải sản, mong nhà trường lưu ý.',
      );

      expect(FeedbackMapper.toJson(draft), {
        'studentId': 'stu-1',
        'category': 'health',
        'subject': 'Lưu ý dị ứng',
        'message': 'Bé dị ứng hải sản, mong nhà trường lưu ý.',
      });
    });
  });

  group('FeedbackRepositoryImpl & UseCases', () {
    late _MockApiClient client;
    late FeedbackRepositoryImpl repository;

    setUp(() {
      client = _MockApiClient();
      repository = FeedbackRepositoryImpl(client);
    });

    test('getFeedback gọi đúng endpoint, query và trả danh sách', () async {
      final cancellation = Cancellation();
      when(() => client.get(ApiEndpoints.parentFeedback, query: {'studentId': 'stu-1'}, cancellation: cancellation))
          .thenAnswer(
            (_) async => {
              'success': true,
              'data': [
                {
                  '_id': 'fb-1',
                  'studentId': 'stu-1',
                  'category': 'general',
                  'subject': 'Tiêu đề',
                  'message': 'Nội dung góp ý đủ dài hợp lệ.',
                  'status': 'pending',
                },
              ],
            },
          );

      final result = await GetFeedback(repository)(studentId: 'stu-1', cancellation: cancellation);
      expect(result.isSuccess, isTrue);
      expect(result.valueOrNull, hasLength(1));
      expect(result.valueOrNull!.first.id, 'fb-1');
    });

    test('getFeedback chuyển AppException thành Result.failure', () async {
      when(
        () => client.get(
          ApiEndpoints.parentFeedback,
          query: {'studentId': 'stu-1'},
          cancellation: any(named: 'cancellation'),
        ),
      ).thenThrow(const AppException(NetworkFailure()));

      final result = await repository.getFeedback(studentId: 'stu-1');
      expect(result.failureOrNull, const NetworkFailure());
    });

    test('submitFeedback trả thành công và SubmitFeedback tự trim chuỗi', () async {
      when(
        () => client.post(
          ApiEndpoints.parentFeedback,
          body: {
            'studentId': 'stu-1',
            'category': 'tuition',
            'subject': 'Hỏi học phí',
            'message': 'Xin nhà trường giải thích khoản tiền ăn.',
          },
        ),
      ).thenAnswer(
        (_) async => {
          'success': true,
          'data': {
            '_id': 'fb-new',
            'studentId': 'stu-1',
            'category': 'tuition',
            'subject': 'Hỏi học phí',
            'message': 'Xin nhà trường giải thích khoản tiền ăn.',
            'status': 'pending',
          },
        },
      );

      final result = await SubmitFeedback(repository)(
        const FeedbackDraft(
          studentId: 'stu-1',
          category: FeedbackCategory.tuition,
          subject: '  Hỏi học phí  ',
          message: '  Xin nhà trường giải thích khoản tiền ăn.  ',
        ),
      );
      expect(result.isSuccess, isTrue);
      expect(result.valueOrNull!.id, 'fb-new');
    });

    test('SubmitFeedback chặn dữ liệu không hợp lệ trước khi gọi mạng', () async {
      final result = await SubmitFeedback(repository)(
        const FeedbackDraft(studentId: 'stu-1', category: FeedbackCategory.general, subject: 'ab', message: 'ngắn'),
      );
      expect(result.failureOrNull, isA<ValidationFailure>());
      verifyNever(() => client.post(any(), body: any(named: 'body')));
    });

    test('submitFeedback báo lỗi khi server trả AppException', () async {
      when(() => client.post(ApiEndpoints.parentFeedback, body: any(named: 'body')))
          .thenThrow(const AppException(ForbiddenFailure(message: 'Không có quyền')));

      final result = await repository.submitFeedback(
        const FeedbackDraft(
          studentId: 'stu-1',
          category: FeedbackCategory.general,
          subject: 'Góp ý hợp lệ',
          message: 'Nội dung góp ý hợp lệ dài hơn 10 ký tự.',
        ),
      );
      expect(result.failureOrNull, const ForbiddenFailure(message: 'Không có quyền'));
    });
  });
}
