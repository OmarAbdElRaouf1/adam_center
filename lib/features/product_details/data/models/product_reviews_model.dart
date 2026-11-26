import 'package:equatable/equatable.dart';

/// Response of `Product/GetProductEvaluationByID`: how many customers gave
/// each star (`Evaluation1`..`Evaluation5`) plus their written comments.
class ProductReviewsModel extends Equatable {
  const ProductReviewsModel({
    this.starCounts = const [0, 0, 0, 0, 0],
    this.comments = const [],
  });

  /// `starCounts[0]` is the number of 1-star ratings, `[4]` of 5-star.
  final List<int> starCounts;
  final List<ProductCommentModel> comments;

  factory ProductReviewsModel.fromJson(Map<String, dynamic> json) {
    final rawComments = json['Comments'];
    return ProductReviewsModel(
      starCounts: [
        for (var star = 1; star <= 5; star++) _toInt(json['Evaluation$star']),
      ],
      comments: rawComments is List
          ? rawComments
                .map(ProductCommentModel.fromAny)
                .where((comment) => comment.hasContent)
                .toList()
          : const [],
    );
  }

  int get total => starCounts.fold(0, (sum, count) => sum + count);

  double get average {
    if (total == 0) return 0;
    var weighted = 0;
    for (var i = 0; i < 5; i++) {
      weighted += (i + 1) * starCounts[i];
    }
    return weighted / total;
  }

  bool get isEmpty => total == 0 && comments.isEmpty;

  @override
  List<Object?> get props => [starCounts, comments];
}

/// One customer's review. The backend doesn't document the comment shape,
/// so every known spelling is tried and a bare string is accepted too.
class ProductCommentModel extends Equatable {
  const ProductCommentModel({
    this.name = '',
    this.comment = '',
    this.rating = 0,
    this.date = '',
  });

  final String name;
  final String comment;
  final int rating;
  final String date;

  bool get hasContent => comment.trim().isNotEmpty || rating > 0;

  factory ProductCommentModel.fromAny(dynamic raw) {
    if (raw is! Map) return ProductCommentModel(comment: '${raw ?? ''}');
    String pick(List<String> keys) {
      for (final key in keys) {
        final value = raw[key];
        if (value != null && '$value'.trim().isNotEmpty) return '$value'.trim();
      }
      return '';
    }

    return ProductCommentModel(
      name: pick(['CustomerName', 'CustomerArName', 'ArabicName', 'Name']),
      comment: pick(['Comment', 'Comments', 'CustomerComment', 'Text']),
      rating: _toInt(raw['Evaluation'] ?? raw['Rate'] ?? raw['Rating']),
      date: pick(['EvaluationDate', 'Date', 'RegisterationDate', 'CreatedAt']),
    );
  }

  @override
  List<Object?> get props => [name, comment, rating, date];
}

int _toInt(dynamic value) =>
    value is num ? value.toInt() : int.tryParse('${value ?? ''}') ?? 0;
