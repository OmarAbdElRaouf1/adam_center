part of 'product_bloc.dart';

class ProductEvent extends Equatable {
  const ProductEvent();

  @override
  List<Object> get props => [];
}

class GetProductsByCategoryEvent extends ProductEvent {
  const GetProductsByCategoryEvent(this.categoryId);

  final int categoryId;

  @override
  List<Object> get props => [categoryId];
}

class GetNewProductsEvent extends ProductEvent {
  const GetNewProductsEvent();
}

class GetBestSellersEvent extends ProductEvent {
  const GetBestSellersEvent();
}

class GetBiggestDiscountProductsEvent extends ProductEvent {
  const GetBiggestDiscountProductsEvent();
}

/// A shuffled mix of new, best-selling and discounted products, shown on
/// the search page before anything is typed and under an empty cart or
/// favorites list.
class GetSuggestedProductsEvent extends ProductEvent {
  const GetSuggestedProductsEvent();
}

/// Products like the one being viewed: its category's products first, then
/// a shuffled mix of the home lists so the section is never empty (some
/// products carry a category id the category endpoint returns nothing for).
class GetSimilarProductsEvent extends ProductEvent {
  const GetSimilarProductsEvent({
    required this.excludeProductId,
    this.categoryId,
  });

  final int excludeProductId;
  final int? categoryId;

  @override
  List<Object> get props => [excludeProductId, categoryId ?? 0];
}

class GetSearchResultsEvent extends ProductEvent {
  const GetSearchResultsEvent(this.searchKey, {this.categoryIds = const []});

  final String searchKey;
  // Any already-loaded parent categories whose title matched the search
  // key too — their products get merged in alongside the direct
  // product-name search, so searching a category name (e.g. "مشروبات")
  // surfaces its products even though SearchProducts only matches product
  // names server-side.
  final List<int> categoryIds;

  @override
  List<Object> get props => [searchKey, categoryIds];
}
