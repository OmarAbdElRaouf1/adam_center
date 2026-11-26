import 'package:the_one_test/core/helper/helper.dart';
import 'package:the_one_test/features/product_details/data/datasource/product_details_datasource.dart';

/// The product's video URL (`data`), empty when the product has none.
class ProductVideoCubit extends Cubit<BaseState<String>> {
  ProductVideoCubit(this._datasource, this.productId)
    : super(const BaseState());

  final ProductDetailsDatasource _datasource;
  final int productId;

  Future<void> load() async {
    emit(state.copyWith(status: Status.loading));
    final result = await _datasource.getVideoUrl(productId);
    if (isClosed) return;
    result.fold(
      (failure) => emit(state.copyWith(status: Status.failure)),
      (url) => emit(state.copyWith(status: Status.success, data: url)),
    );
  }
}
