import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:project/app.dart';
import 'package:project/data/catalog_repository.dart';
import 'package:project/widgets/shared_widgets.dart';
import 'package:project/models/catalog_models.dart';

CatalogData fixture() {
  Product make(String id, String brand, String category, String name) =>
      Product.fromJson({
        'id': id,
        'manufacturer': brand,
        'category': category,
        'name': name,
        'release_date': '2026-03-01',
        'validation': {'app_import_eligible': true},
        'variants': [
          {
            'id': '${id}_v01',
            'options': {'storage_gb': 256, 'color': '블랙'},
            'offers': [
              {
                'price_krw': 1000,
                'price_type': 'launch_msrp',
                'observed_on': '2026-11-30'
              },
            ],
          },
          {
            'id': '${id}_v02',
            'options': {'storage_gb': 512, 'color': '화이트'},
            'offers': [
              {
                'price_krw': 2000,
                'price_type': 'launch_msrp',
                'observed_on': '2026-11-30'
              },
            ],
          }
        ],
      });
  return CatalogData(products: [
    make('galaxy26', 'samsung', 'smartphone', 'Galaxy S26'),
    make('galaxy26u', 'samsung', 'smartphone', 'Galaxy S26 Ultra'),
    make('iphone', 'apple', 'smartphone', 'iPhone 17'),
    make('galaxytab', 'samsung', 'tablet', 'Galaxy Tab'),
  ], sources: [], candidates: []);
}

CatalogData researchFixture() {
  final base = fixture();
  return CatalogData(
      products: base.products,
      sources: base.sources,
      candidates: [
        ResearchCandidate.fromJson({
          'manufacturer': 'samsung',
          'category': 'smartphone',
          'name': 'Galaxy S26',
          'existing_full_record_id': 'galaxy26',
        }),
        ResearchCandidate.fromJson({
          'manufacturer': 'samsung',
          'category': 'smartphone',
          'name': 'Galaxy S26 Ultra',
          'existing_full_record_id': 'galaxy26u',
        }),
        ResearchCandidate.fromJson({
          'manufacturer': 'samsung',
          'category': 'smartphone',
          'name': 'Galaxy A37 5G',
          'korea_launch_status': '추가 검증 필요',
          'specifications_key': {'display_size_inch': 6.7},
        }),
        ResearchCandidate.fromJson({
          'manufacturer': 'apple',
          'category': 'smartphone',
          'name': 'iPhone 17',
          'existing_full_record_id': 'iphone',
        }),
        ResearchCandidate.fromJson({
          'manufacturer': 'samsung',
          'category': 'tablet',
          'name': 'Galaxy Tab',
          'existing_full_record_id': 'galaxytab',
        }),
      ]);
}

Future<void> openSamsungPhones(WidgetTester tester, {CatalogData? data}) async {
  await tester.pumpWidget(DeviceCompareApp(initialData: data ?? fixture()));
  await tester.pumpAndSettle();
  await tester.tap(find.text('삼성전자').first);
  await tester.pumpAndSettle();
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  late CatalogData actual;
  setUpAll(() async {
    actual = await const CatalogRepository().load();
  });

  final search = find.byKey(const Key('product-search'));
  final cards = find.byType(ProductCard);
  String countText(WidgetTester tester) =>
      tester.widget<Text>(find.textContaining('검색 결과 ').first).data!;

  testWidgets('13주차 사례 1: 제품명과 제조사 및 종류가 일치한다', (tester) async {
    await openSamsungPhones(tester, data: actual);
    await tester.enterText(search, 'Galaxy S26 Ultra');
    await tester.pumpAndSettle();
    expect(countText(tester), '검색 결과 1개');
    final product = tester.widget<ProductCard>(cards).product;
    expect([product.name, product.manufacturer, product.category],
        ['Galaxy S26 Ultra', 'samsung', 'smartphone']);
    expect(find.descendant(of: cards, matching: find.text(product.name)),
        findsOneWidget);
    debugPrint(
        '관찰: ${product.name} / ${product.manufacturer} / ${product.category} / ${countText(tester)}');
  });

  testWidgets('13주차 사례 2: 빈 결과를 안내하고 전체 목록을 복구한다', (tester) async {
    await openSamsungPhones(tester, data: actual);
    final initial = countText(tester);
    final firstId = tester.widget<ProductCard>(cards.first).product.id;
    await tester.enterText(search, 'ZZZ999');
    await tester.pumpAndSettle();
    expect(cards, findsNothing);
    expect(countText(tester), '검색 결과 0개');
    expect(find.text('검색 결과가 없습니다.'), findsOneWidget);
    await tester.tap(find.byKey(const Key('search-clear')));
    await tester.pumpAndSettle();
    expect(countText(tester), initial);
    expect(tester.widget<ProductCard>(cards.first).product.id, firstId);
    debugPrint('관찰: $initial → 카드 0개 및 빈 상태 안내 → ${countText(tester)}');
  });

  testWidgets('13주차 전환: 종류 및 제조사 변경 시 검색 상태가 초기화된다', (tester) async {
    await openSamsungPhones(tester, data: actual);
    await tester.enterText(search, 'ZZZ999');
    await tester.tap(find.byIcon(Icons.tablet_mac_rounded).first);
    await tester.pumpAndSettle();
    expect(tester.widget<TextField>(search).controller!.text, isEmpty);
    expect(tester.widget<ProductCard>(cards.first).product.category, 'tablet');
    await tester.enterText(search, 'Galaxy Tab');
    await tester.tap(find.byIcon(Icons.arrow_back_ios_new_rounded).first);
    await tester.pumpAndSettle();
    await tester.tap(find.text('Apple').first);
    await tester.pumpAndSettle();
    expect(tester.widget<TextField>(search).controller!.text, isEmpty);
    final product = tester.widget<ProductCard>(cards.first).product;
    expect([product.manufacturer, product.category], ['apple', 'smartphone']);
  });

  testWidgets('제품 사진: 목록 첫 장과 상세의 세 장을 확인한다', (tester) async {
    await openSamsungPhones(tester, data: actual);
    await tester.enterText(search, 'Galaxy S25 Ultra');
    await tester.pumpAndSettle();
    final product = tester.widget<ProductCard>(cards).product;
    final photos = product.photos;
    expect(photos, hasLength(3));
    Finder photo(String path) => find.image(AssetImage(path));
    expect(photo(photos.first.asset), findsOneWidget);
    await tester.tap(cards);
    await tester.pumpAndSettle();
    final gallery = find.byType(PageView);
    for (var index = 0; index < photos.length; index++) {
      expect(photo(photos[index].asset).hitTestable(), findsOneWidget);
      if (index + 1 < photos.length) {
        await tester.fling(gallery, const Offset(-450, 0), 1000);
        await tester.pumpAndSettle();
      }
    }
  });

  testWidgets('통합 목록에 상세 2종과 조사 후보 1종이 중복 없이 보인다', (tester) async {
    await openSamsungPhones(tester, data: researchFixture());
    expect(find.text('검색 결과 3개'), findsOneWidget);
    expect(find.text('Galaxy A37 5G'), findsOneWidget);
    await tester.enterText(find.byKey(const Key('product-search')), 'A37');
    await tester.pumpAndSettle();
    expect(find.text('Galaxy A37 5G'), findsOneWidget);
    expect(find.text('Galaxy S26'), findsNothing);
    await tester.tap(find.text('Galaxy A37 5G'));
    await tester.pumpAndSettle();
    expect(find.text('핵심 사양'), findsOneWidget);
  });

  testWidgets('마이페이지 찜 목록에서 같은 종류 두 기기를 비교한다', (tester) async {
    await openSamsungPhones(tester);
    for (final name in ['Galaxy S26 Ultra', 'Galaxy S26']) {
      await tester.tap(find.text(name).first);
      await tester.pumpAndSettle();
      final save = find.byKey(const Key('favorite-toggle'));
      await tester.ensureVisible(save);
      await tester.tap(save);
      await tester.pumpAndSettle();
      await tester.pageBack();
      await tester.pumpAndSettle();
    }
    await tester.tap(find.byKey(const Key('open-my-page')));
    await tester.pumpAndSettle();
    await tester.tap(find.text('찜 목록').first);
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const Key('select-compare-devices')));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Galaxy S26 Ultra').first);
    await tester.pumpAndSettle();
    await tester.tap(find.text('Galaxy S26').first);
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const Key('compare-finish')));
    await tester.pumpAndSettle();
    expect(find.text('기기 비교'), findsOneWidget);
    expect(find.text('2개 제품 비교'), findsOneWidget);
  });

  testWidgets('출시순과 가격순 선택값을 변경할 수 있다', (tester) async {
    await openSamsungPhones(tester);
    await tester.tap(find.byKey(const Key('product-sort')));
    await tester.pumpAndSettle();
    await tester.tap(find.text('가격순').last);
    await tester.pumpAndSettle();
    expect(find.text('가격순'), findsOneWidget);
  });

  testWidgets('제품 상세의 옵션은 실제 두 구성 사이에서만 변경된다', (tester) async {
    await openSamsungPhones(tester);
    await tester.tap(find.text('Galaxy S26 Ultra'));
    await tester.pumpAndSettle();
    expect(find.text('256GB'), findsWidgets);
    expect(find.text('512GB'), findsWidgets);
    final chip = find.widgetWithText(ChoiceChip, '512GB');
    await tester.dragUntilVisible(
        chip.hitTestable(), find.byType(ListView).last, const Offset(0, -160));
    await tester.tap(chip.hitTestable());
    await tester.pumpAndSettle();
    expect(find.byKey(const Key('detail-price')), findsOneWidget);
    expect(find.text('2,000원'), findsOneWidget);
  });
}
