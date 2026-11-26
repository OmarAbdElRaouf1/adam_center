import 'package:the_one_test/core/helper/helper.dart';
import 'package:the_one_test/features/product_details/data/datasource/product_details_datasource.dart';
import 'package:the_one_test/features/product_details/data/models/product_reviews_model.dart';

/// Ratings and comments of one product. `metadata['submitting']` is true
/// while a new review is being sent.
class ProductReviewsCubit extends Cubit<BaseState<ProductReviewsModel>> {
  ProductReviewsCubit(this._datasource, this.productId)
    : super(const BaseState());

  final ProductDetailsDatasource _datasource;
  final int productId;

  bool get canReview => _datasource.canReview;

  Future<void> load() async {
    emit(state.copyWith(status: Status.loading));
    final result = await _datasource.getReviews(productId);
    if (isClosed) return;
    result.fold(
      (failure) => emit(
        state.copyWith(
          status: Status.failure,
          failure: failure,
          errorMessage: failure.message,
        ),
      ),
      (reviews) => emit(state.copyWith(status: Status.success, data: reviews)),
    );
  }

  /// Sends the review and reloads the list; returns whether it was saved.
  Future<bool> submit({required int rating, required String comment}) async {
    emit(state.copyWith(metadata: {'submitting': true}));
    final result = await _datasource.addReview(
      productId: productId,
      rating: rating,
      comment: comment,
    );
    if (isClosed) return false;
    emit(state.copyWith(metadata: {'submitting': false}));
    final saved = !result.isError;
    if (saved) await load();
    return saved;
  }
}
