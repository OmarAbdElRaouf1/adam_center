import 'package:easy_localization/easy_localization.dart';
import 'package:gap/gap.dart';
import 'package:the_one_test/core/helper/helper.dart';
import 'package:the_one_test/core/models/item_model.dart';
import 'package:the_one_test/features/auth/presentation/widgets/custom_search_field.dart';
import 'package:the_one_test/features/category_products/data/models/item_model_x.dart';
import 'package:the_one_test/features/category_products/presentation/manager/category_bloc/category_bloc.dart';
import 'package:the_one_test/features/category_products/presentation/manager/product_bloc/product_bloc.dart';
import 'package:the_one_test/features/category_products/presentation/widgets/category_product_grid_shimmer.dart';
import 'package:the_one_test/features/category_products/presentation/widgets/category_products_grid.dart';
import 'package:the_one_test/features/category_products/presentation/widgets/product_sort.dart';
import 'package:the_one_test/features/home/presentation/views/barcode_scanner_view.dart';
import 'package:the_one_test/features/home/presentation/views/root_view.dart';
import 'package:the_one_test/features/home/presentation/widgets/home_bottom_nav_bar.dart';
import 'package:the_one_test/features/home/presentation/widgets/home_section_title.dart';
import 'package:the_one_test/features/home/presentation/widgets/store_button.dart';
import 'package:the_one_test/features/home/presentation/widgets/store_motion.dart';
import 'package:the_one_test/features/home/presentation/widgets/store_header.dart';
import 'package:the_one_test/features/home/presentation/widgets/store_pull_to_refresh.dart';
import 'package:the_one_test/features/home/presentation/widgets/store_scaffold.dart';
import 'package:the_one_test/features/home/presentation/widgets/store_feedback.dart';

class SearchView extends StatelessWidget {
  const SearchView({super.key, this.initialQuery, this.embedded = false});

  /// Pre-fills the field and searches right away (e.g. a scanned barcode).
  final String? initialQuery;

  /// Built as a tab inside RootView (see StoreScaffold.embedded).
  final bool embedded;

  @override
  Widget build(BuildContext context) {
    return MultiBlocProvider(
      providers: [
        BlocProvider(create: (_) => getIt<ProductBloc>()),
        BlocProvider(
          create: (_) =>
              getIt<CategoryBloc>()..add(const GetMainCategoriesEvent()),
        ),
      ],
      child: _SearchViewBody(initialQuery: initialQuery, embedded: embedded),
    );
  }
}

class _SearchViewBody extends StatefulWidget {
  const _SearchViewBody({this.initialQuery, this.embedded = false});

  final String? initialQuery;
  final bool embedded;

  @override
  State<_SearchViewBody> createState() => _SearchViewBodyState();
}

class _SearchViewBodyState extends State<_SearchViewBody> {
  late final TextEditingController _controller = TextEditingController(
    text: widget.initialQuery,
  );
  // Kept apart from the search bloc (and alive across typing/clearing) so
  // the suggestions don't reshuffle every time the field is emptied.
  final _suggestionsBloc = getIt<ProductBloc>()
    ..add(const GetSuggestedProductsEvent());
  Timer? _debounce;
  final _focusNode = FocusNode();
  ProductSort _sort = ProductSort.newest;

  bool get _hasQuery => _controller.text.trim().isNotEmpty;

  @override
  void initState() {
    super.initState();
    if (_hasQuery) _dispatchSearch(_controller.text);
    if (widget.embedded) RootView.tab.addListener(_onTabChanged);
  }

  // As a tab: put the cursor in the field whenever the tab is opened.
  void _onTabChanged() {
    if (RootView.tab.value != HomeTab.search) return;
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) _focusNode.requestFocus();
    });
  }

  @override
  void dispose() {
    RootView.tab.removeListener(_onTabChanged);
    _debounce?.cancel();
    _focusNode.dispose();
    _controller.dispose();
    _suggestionsBloc.close();
    super.dispose();
  }

  List<int> _matchedCategoryIds(String query) {
    return context
        .read<CategoryBloc>()
        .state
        .items
        .where(
          (category) =>
              category.title.toLowerCase().contains(query.toLowerCase()),
        )
        .map((category) => category.id)
        .whereType<int>()
        .toList();
  }

  void _dispatchSearch(String query) {
    if (query.trim().isEmpty) return;
    context.read<ProductBloc>().add(
      GetSearchResultsEvent(
        query.trim(),
        categoryIds: _matchedCategoryIds(query),
      ),
    );
  }

  void _onChanged(String value) {
    _debounce?.cancel();
    setState(() {});
    if (value.trim().isEmpty) return;
    _debounce = Timer(
      const Duration(milliseconds: 200),
      () => _dispatchSearch(value),
    );
  }

  void _onClear() {
    _debounce?.cancel();
    _controller.clear();
    setState(() {});
  }

  Future<void> _onScanTap() async {
    final code = await Navigator.push<String>(
      context,
      MaterialPageRoute(builder: (_) => const BarcodeScannerView()),
    );
    if (!mounted || code == null || code.isEmpty) return;
    _debounce?.cancel();
    _controller.text = code;
    setState(() {});
    _dispatchSearch(code);
  }

  @override
  Widget build(BuildContext context) {
    return StoreScaffold(
      currentTab: HomeTab.search,
      embedded: widget.embedded,
      body: GestureDetector(
        onTap: () => FocusScope.of(context).unfocus(),
        child: Column(
          children: [
            StoreHeader(
              action: StoreHeaderFilterAction(
                onTap: () => showProductSortSheet(
                  context,
                  current: _sort,
                  onSelected: (sort) => setState(() => _sort = sort),
                ),
              ),
              bottom: CustomSearchField(
                controller: _controller,
                focusNode: _focusNode,
                autofocus: widget.initialQuery == null && !widget.embedded,
                onChanged: _onChanged,
                onClear: _onClear,
                suffix: Padding(
                  padding: EdgeInsetsDirectional.only(end: 6.w),
                  child: StoreIconButton(
                    icon: Icons.qr_code_scanner_rounded,
                    size: 38,
                    iconSize: 19,
                    color: context.palette.gold,
                    background: context.palette.goldSoft,
                    onTap: _onScanTap,
                  ),
                ),
              ),
            ),
            Expanded(
              // Builder: body context, so the bottom inset includes the nav.
              child: Builder(
                builder: (context) => _hasQuery
                    ? _buildResults(context)
                    : _SuggestedProducts(bloc: _suggestionsBloc),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildResults(BuildContext context) {
    final padding = EdgeInsets.fromLTRB(
      16.w,
      16.h,
      16.w,
      MediaQuery.paddingOf(context).bottom + 40.h,
    );

    return BlocBuilder<ProductBloc, BaseState<ItemModel>>(
      builder: (context, state) {
        if (state.isLoading || state.isInitial) {
          return CategoryProductGridShimmer(padding: padding);
        }
        if (state.isFailure) {
          return StoreFailure(
            state: state,
            errorMessage: state.errorMessage ?? '',
            onRetry: () => _dispatchSearch(_controller.text),
          );
        }
        return CategoryProductsGrid(
          padding: padding,
          products: _sort.apply(
            state.items.map((item) => item.toProductMap()).toList(),
          ),
        );
      },
    );
  }
}

/// What the page shows before anything is typed: a short hint and a
/// shuffled grid of products to browse. Pull or "Shuffle" for a new pick.
class _SuggestedProducts extends StatelessWidget {
  const _SuggestedProducts({required this.bloc});

  final ProductBloc bloc;

  void _reload() => bloc.add(const GetSuggestedProductsEvent());

  @override
  Widget build(BuildContext context) {
    final gridPadding = EdgeInsets.symmetric(horizontal: 16.w);
    const gridPhysics = NeverScrollableScrollPhysics();

    return StorePullToRefresh(
      onRefresh: () {
        _reload();
        return untilLoaded(bloc);
      },
      builder: (controller) => SingleChildScrollView(
        controller: controller,
        physics: const AlwaysScrollableScrollPhysics(),
        padding: EdgeInsets.only(
          top: 16.h,
          bottom: MediaQuery.paddingOf(context).bottom + 40.h,
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            const _SearchHint(),
            Gap(24.h),
            HomeSectionTitle(
              title: 'Suggested for you'.tr(),
              actionLabel: 'Shuffle'.tr(),
              onAction: _reload,
            ),
            Gap(16.h),
            BlocBuilder<ProductBloc, BaseState<ItemModel>>(
              bloc: bloc,
              builder: (context, state) {
                if (state.isLoading || state.isInitial) {
                  return CategoryProductGridShimmer(
                    padding: gridPadding,
                    shrinkWrap: true,
                    physics: gridPhysics,
                  );
                }
                if (state.isFailure) {
                  return StoreFailure(
                    state: state,
                    errorMessage: state.errorMessage ?? '',
                    onRetry: _reload,
                  );
                }
                return CategoryProductsGrid(
                  padding: gridPadding,
                  shrinkWrap: true,
                  physics: gridPhysics,
                  products: state.items
                      .map((item) => item.toProductMap())
                      .toList(),
                );
              },
            ),
          ],
        ),
      ),
    );
  }
}

class _SearchHint extends StatelessWidget {
  const _SearchHint();

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;
    return Reveal(
      child: Container(
        margin: EdgeInsets.symmetric(horizontal: 20.w),
        padding: EdgeInsets.all(16.w),
        decoration: BoxDecoration(
          gradient: palette.nightGradient,
          borderRadius: BorderRadius.circular(24.r),
        ),
        child: Row(
          children: [
            Container(
              width: 46.w,
              height: 46.w,
              decoration: BoxDecoration(
                gradient: palette.accentGradient,
                shape: BoxShape.circle,
              ),
              child: Icon(
                Icons.manage_search_rounded,
                color: palette.onAccent,
                size: 24.sp,
              ),
            ),
            Gap(14.w),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Looking for something?'.tr(),
                    style: TextStyle(
                      fontSize: 16.sp,
                      fontWeight: FontWeight.w800,
                      color: Colors.white,
                    ),
                  ),
                  Gap(2.h),
                  Text(
                    'Search by product name, category or barcode'.tr(),
                    style: TextStyle(
                      fontSize: 12.5.sp,
                      color: Colors.white.withValues(alpha: 0.65),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
