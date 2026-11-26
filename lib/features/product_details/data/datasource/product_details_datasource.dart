import 'package:the_one_test/core/constant/end_points.dart';
import 'package:the_one_test/core/datasource/generic_data_source.dart';
import 'package:the_one_test/core/http/either.dart';
import 'package:the_one_test/core/http/failure.dart';
import 'package:the_one_test/core/local/user_session_datasource.dart';
import 'package:the_one_test/features/auth/data/models/user_model.dart';
import 'package:the_one_test/features/product_details/data/models/product_reviews_model.dart';

abstract interface class ProductDetailsDatasource {
  Future<Either<Failure, ProductReviewsModel>> getReviews(int productId);

  /// The product's video URL, or an empty string when it has none.
  Future<Either<Failure, String>> getVideoUrl(int productId);

  Future<Either<Failure, Null>> addReview({
    required int productId,
    required int rating,
    required String comment,
  });

  /// Whether a signed-in customer exists to attach a review to.
  bool get canReview;
}

class ProductDetailsDatasourceImpl implements ProductDetailsDatasource {
  ProductDetailsDatasourceImpl(this._genericDataSource, this._userSession);

  final GenericDataSource _genericDataSource;
  final UserSessionCache _userSession;

  int get _customerId => _userSession.getUser()?.customerId ?? 0;

  @override
  bool get canReview => _customerId != 0;

  @override
  Future<Either<Failure, ProductReviewsModel>> getReviews(int productId) =>
      _genericDataSource.fetchResult<ProductReviewsModel>(
        endpoint: EndPoints.getProductEvaluationByID,
        queryParameters: {'ProductId': productId},
        fromJson: ProductReviewsModel.fromJson,
      );

  @override
  Future<Either<Failure, String>> getVideoUrl(int productId) async {
    // ItemModel (lib/core) doesn't keep `ProductVideo`, so read it straight
    // from the product's own record.
    final result = await _genericDataSource.fetchData<String>(
      endpoint: EndPoints.productDetails,
      queryParameters: {
        'ProductId': productId,
        ...UserModel.identityParams(_userSession.getUser()),
      },
      fromJson: (json) => '${json['ProductVideo'] ?? ''}'.trim(),
    );
    return result.fold((failure) => Left(failure), (videos) {
      final url = videos.isEmpty ? '' : videos.first;
      return Right(url.isEmpty ? '' : _absolute(url));
    });
  }

  @override
  Future<Either<Failure, Null>> addReview({
    required int productId,
    required int rating,
    required String comment,
  }) => _genericDataSource.postData<Null>(
    endpoint: EndPoints.addEvaluation,
    // Documented on the API help page as query parameters, no body.
    queryParameters: {
      'ProductID': productId,
      'CustomerID': _customerId,
      'Evaluation': rating,
      if (comment.trim().isNotEmpty) 'Comment': comment.trim(),
    },
    encrypt: false,
  );

  /// Videos uploaded to the server come back as paths relative to the API
  /// site root (like product photos under `ItemsPhoto/`).
  String _absolute(String url) {
    if (url.startsWith('http')) return url;
    final root = EndPoints.baseUrl.replaceFirst(RegExp(r'api/?$'), '');
    return root +
        url.replaceFirst(RegExp(r'^[~/\\]+'), '').replaceAll('\\', '/');
  }
}
