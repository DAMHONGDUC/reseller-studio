import 'dart:async';

import 'package:reseller_studio/features/app_config/domain/entities/app_config.dart';
import 'package:reseller_studio/features/app_config/domain/repositories/app_config_repository.dart';
import 'package:reseller_studio/features/carriers/domain/entities/carrier.dart';
import 'package:reseller_studio/features/carriers/domain/repositories/carrier_repository.dart';
import 'package:reseller_studio/features/expenses/domain/entities/expense.dart';
import 'package:reseller_studio/features/expenses/domain/repositories/expense_repository.dart';
import 'package:reseller_studio/features/inventory/domain/entities/item.dart';
import 'package:reseller_studio/features/inventory/domain/entities/item_category.dart';
import 'package:reseller_studio/features/inventory/domain/entities/storage_location.dart';
import 'package:reseller_studio/features/inventory/domain/enums/item_status.dart';
import 'package:reseller_studio/features/inventory/domain/repositories/catalog_repository.dart';
import 'package:reseller_studio/features/inventory/domain/repositories/item_repository.dart';
import 'package:reseller_studio/features/listings/domain/entities/listing.dart';
import 'package:reseller_studio/features/listings/domain/entities/listing_price_change.dart';
import 'package:reseller_studio/features/listings/domain/repositories/listing_repository.dart';
import 'package:reseller_studio/features/marketplaces/domain/entities/marketplace.dart';
import 'package:reseller_studio/features/marketplaces/domain/repositories/marketplace_repository.dart';
import 'package:reseller_studio/features/offers/domain/entities/offer.dart';
import 'package:reseller_studio/features/offers/domain/repositories/offer_repository.dart';
import 'package:reseller_studio/features/orders/domain/entities/order.dart';
import 'package:reseller_studio/features/orders/domain/entities/supplier_order.dart';
import 'package:reseller_studio/features/orders/domain/repositories/order_repository.dart';
import 'package:reseller_studio/features/pricing/domain/entities/pricing_rule.dart';
import 'package:reseller_studio/features/pricing/domain/repositories/pricing_rule_repository.dart';
import 'package:reseller_studio/features/sourcing/domain/entities/purchase.dart';
import 'package:reseller_studio/features/sourcing/domain/entities/source.dart';
import 'package:reseller_studio/features/sourcing/domain/entities/supplier_product.dart';
import 'package:reseller_studio/features/sourcing/domain/repositories/sourcing_repository.dart';
import 'package:reseller_studio/features/subscription/domain/entities/plan_intro_offer.dart';
import 'package:reseller_studio/features/subscription/domain/entities/plan_offering.dart';
import 'package:reseller_studio/features/subscription/domain/entities/subscription_status.dart';
import 'package:reseller_studio/features/subscription/domain/enums/seller_plan.dart';
import 'package:reseller_studio/features/subscription/domain/repositories/subscription_repository.dart';
import 'package:reseller_studio/features/workspace/domain/entities/user_profile.dart';
import 'package:reseller_studio/features/workspace/domain/entities/workspace.dart';
import 'package:reseller_studio/features/workspace/domain/repositories/workspace_purge_repository.dart';
import 'package:reseller_studio/features/workspace/domain/repositories/workspace_repository.dart';

import 'mock_dataset.dart';

/// The mutable world behind every in-memory repository.
///
/// One store, six repositories over it — rather than one class implementing
/// all six interfaces, which Dart cannot express: `ItemRepository.save(Item)`
/// and `OrderRepository.save(Order)` merge into a single member with
/// irreconcilable signatures.
///
/// **Nothing is persisted.** A restart re-seeds from [MockDataset.seed], and
/// that is deliberate: a mock that survived restarts would accumulate edits
/// and stop being the known-good dataset the screens are checked against.
class MockStore {
  MockStore(this.dataset)
    : items = List<Item>.of(dataset.items),
      orders = List<Order>.of(dataset.orders),
      listings = List<Listing>.of(dataset.listings),
      sources = List<Source>.of(dataset.sources),
      purchases = List<Purchase>.of(dataset.purchases),
      expenses = List<Expense>.of(dataset.expenses),
      categories = List<ItemCategory>.of(dataset.categories),
      locations = List<StorageLocation>.of(dataset.locations),
      offers = List<Offer>.of(dataset.offers),
      marketplaces = List<Marketplace>.of(dataset.marketplaces),
      carriers = List<Carrier>.of(dataset.carriers),
      workspace = dataset.workspace;

  /// Seeded from the current clock, so the demo data is always recent.
  factory MockStore.seeded({DateTime? now}) =>
      MockStore(MockDataset.seed(now: now ?? DateTime.now()));

  final MockDataset dataset;

  final List<Item> items;
  final List<Order> orders;
  final List<Listing> listings;
  final List<Source> sources;
  final List<Purchase> purchases;
  final List<Expense> expenses;
  final List<ItemCategory> categories;
  final List<StorageLocation> locations;
  final List<Offer> offers;
  final List<Marketplace> marketplaces;
  final List<Carrier> carriers;
  final List<PricingRule> pricingRules = <PricingRule>[];
  final List<ListingPriceChange> listingPriceChanges = <ListingPriceChange>[];
  final List<SupplierProduct> supplierProducts = <SupplierProduct>[];
  final List<SupplierOrder> supplierOrders = <SupplierOrder>[];

  /// The demo business itself, mutable because Settings can now change it.
  ///
  /// Copied off the dataset rather than read through it: the dataset is the
  /// known-good seed every test asserts against, and an edit that reached back
  /// into it would change what the next screen was checked against.
  Workspace workspace;

  /// The demo business starts on the free tier, so the limits and the paywall
  /// are what a developer sees first. `InMemorySubscriptionRepository` moves
  /// it; nothing else does.
  SellerPlan plan = SellerPlan.free;

  // Broadcast because several screens watch the same collection at once —
  // Home counts orders while the Orders tab lists them. A single-subscription
  // stream throws on the second listener.
  final StreamController<void> _changes = StreamController<void>.broadcast();

  /// Emit the current value immediately, then again on every change.
  ///
  /// The immediate emission is what makes a screen render on its first frame
  /// instead of sitting on a spinner until something happens to change —
  /// Firestore's snapshot listeners behave the same way, so screens written
  /// against this behave identically against the real backend.
  Stream<T> watch<T>(T Function() read) async* {
    yield read();

    yield* _changes.stream.map((void _) => read());
  }

  void notifyChanged() {
    if (!_changes.isClosed) _changes.add(null);
  }

  void dispose() {
    unawaited(_changes.close());
  }

  /// Empty every record list, then publish. Returns how many rows went.
  ///
  /// **The workspace, its members and its plan stay**, so the demo is the same
  /// business with nothing in it — which is the state this exists to show. The
  /// dataset is untouched too: it is the known-good seed, and a restart puts
  /// the rows back.
  ///
  /// [keepDefaults] leaves the marketplaces and carriers a workspace is
  /// created with, which is what the seeder's own sweep does — see
  /// `WorkspacePurgeRepository.deleteRecordsExceptDefaults`.
  int clearRecords({bool keepDefaults = false}) {
    final List<List<Object>> lists = <List<Object>>[
      items,
      orders,
      listings,
      sources,
      purchases,
      expenses,
      categories,
      locations,
      offers,
      pricingRules,
      listingPriceChanges,
      supplierProducts,
      supplierOrders,
      if (!keepDefaults) ...<List<Object>>[marketplaces, carriers],
    ];

    int cleared = 0;

    for (final List<Object> list in lists) {
      cleared += list.length;
      list.clear();
    }

    notifyChanged();

    return cleared;
  }

  /// Insert or replace by id, then publish.
  void upsert<T>(List<T> list, T value, bool Function(T) matches) {
    final int index = list.indexWhere(matches);

    if (index == -1) {
      list.add(value);
    } else {
      list[index] = value;
    }

    notifyChanged();
  }
}

class InMemoryItemRepository implements ItemRepository {
  const InMemoryItemRepository(this._store);

  final MockStore _store;

  List<Item> get _live {
    final List<Item> live =
        _store.items.where((Item item) => !item.isDeleted).toList()
          ..sort((Item a, Item b) => b.createdAt.compareTo(a.createdAt));

    return live;
  }

  @override
  Stream<List<Item>> watchItems() => _store.watch(() => _live);

  @override
  Stream<Item?> watchItem(String id) => _store.watch(
    () => _store.items.where((Item i) => i.id == id).firstOrNull,
  );

  @override
  Future<Item?> findById(String id) async =>
      _store.items.where((Item item) => item.id == id).firstOrNull;

  @override
  Stream<List<Item>> watchItemsForPurchase(String purchaseId) => _store.watch(
    () => _live.where((Item item) => item.purchaseId == purchaseId).toList(),
  );

  @override
  Future<void> save(Item item) async => _store.upsert(
    _store.items,
    // Firestore stamps this server-side; mock mode has no server, so the
    // repository does it — otherwise "last updated" would be blank in the
    // only mode the app can be developed against.
    _stamped(item),
    (Item other) => other.id == item.id,
  );

  /// [item] with the moment it was written on it.
  static Item _stamped(Item item) => item.copyWith(updatedAt: DateTime.now());

  @override
  Future<void> saveAll(List<Item> items) async {
    for (final Item row in items) {
      final Item item = _stamped(row);
      final int index = _store.items.indexWhere((Item o) => o.id == item.id);

      if (index == -1) {
        _store.items.add(item);
      } else {
        _store.items[index] = item;
      }
    }

    // One notification for the whole batch, not one per row — hard rule 16's
    // bulk path must not make forty screens rebuild forty times.
    _store.notifyChanged();
  }

  @override
  Future<void> delete(String id) async {
    final int index = _store.items.indexWhere((Item item) => item.id == id);

    if (index == -1) return;

    // Soft delete (hard rule 15): the row stays joinable by the orders and
    // purchases that reference it.
    _store.items[index] = _store.items[index].copyWith(
      deletedAt: DateTime.now(),
    );
    _store.notifyChanged();
  }
}

class InMemoryOrderRepository implements OrderRepository {
  const InMemoryOrderRepository(this._store);

  final MockStore _store;

  @override
  Stream<List<Order>> watchOrders() => _store.watch(() {
    final List<Order> sorted = List<Order>.of(_store.orders)
      ..sort((Order a, Order b) => b.orderedAt.compareTo(a.orderedAt));

    return sorted;
  });

  @override
  Stream<Order?> watchOrder(String id) => _store.watch(
    () => _store.orders.where((Order order) => order.id == id).firstOrNull,
  );

  @override
  Future<Order?> findById(String id) async =>
      _store.orders.where((Order order) => order.id == id).firstOrNull;

  @override
  Future<void> save(Order order) async => _store.upsert(
    _store.orders,
    order,
    (Order other) => other.id == order.id,
  );

  @override
  Future<void> recordSale(Order order, List<Item> items) async {
    final Map<String, int> found = <String, int>{};

    // Every item is checked before any is written: a bundle whose third item
    // has already sold must leave the first two alone.
    for (final Item item in items) {
      final int index = _store.items.indexWhere(
        (Item current) => current.id == item.id,
      );

      if (index == -1 ||
          _store.items[index].quantity <= 0 ||
          _store.items[index].status == ItemStatus.sold ||
          _store.items[index].status == ItemStatus.archived) {
        throw StateError('Item ${item.id} is no longer sellable');
      }

      found[item.id] = index;
    }

    for (final MapEntry<String, int> entry in found.entries) {
      final Item current = _store.items[entry.value];
      final int left = current.quantity - 1;

      if (current.isDropship) continue;

      _store.items[entry.value] = current.copyWith(
        quantity: left,
        status: left == 0 ? ItemStatus.sold : ItemStatus.inStock,
        soldAt: left == 0 ? order.orderedAt : null,
      );
    }

    _store.upsert(_store.orders, order, (Order other) => other.id == order.id);
  }

  @override
  Future<void> closeReturn(Order order, {required bool restock}) async {
    if (restock) {
      for (final OrderLine line in order.lines) {
        final int index = _store.items.indexWhere(
          (Item item) => item.id == line.itemId,
        );
        if (index == -1) continue;

        final Item item = _store.items[index];
        _store.items[index] = item.copyWith(
          quantity: item.quantity + line.quantity,
          status: ItemStatus.inStock,
          clearSoldAt: true,
        );
      }
    }

    _store.upsert(_store.orders, order, (Order other) => other.id == order.id);
  }
}

class InMemoryMarketplaceRepository implements MarketplaceRepository {
  const InMemoryMarketplaceRepository(this._store);

  final MockStore _store;

  // Oldest first, the way the real query reads them back: the seeded five
  // must come out in the order the business was given them here too.
  @override
  Stream<List<Marketplace>> watchMarketplaces() => _store.watch(
    () => List<Marketplace>.of(_store.marketplaces)
      ..sort(
        (Marketplace a, Marketplace b) => a.createdAt.compareTo(b.createdAt),
      ),
  );

  @override
  Future<void> save(Marketplace marketplace) async => _store.upsert(
    _store.marketplaces,
    marketplace,
    (Marketplace other) => other.id == marketplace.id,
  );

  @override
  Future<void> saveAll(List<Marketplace> marketplaces) async {
    for (final Marketplace marketplace in marketplaces) {
      _store.upsert(
        _store.marketplaces,
        marketplace,
        (Marketplace other) => other.id == marketplace.id,
      );
    }
  }

  @override
  Future<void> delete(String marketplaceId) async {
    final int index = _store.marketplaces.indexWhere(
      (Marketplace other) => other.id == marketplaceId,
    );

    if (index == -1) return;

    // Soft, like the real one (hard rule 15).
    _store.marketplaces[index] = _store.marketplaces[index].copyWith(
      deletedAt: DateTime.now(),
    );
    _store.notifyChanged();
  }
}

class InMemoryCarrierRepository implements CarrierRepository {
  const InMemoryCarrierRepository(this._store);

  final MockStore _store;

  @override
  Stream<List<Carrier>> watchCarriers() =>
      _store.watch(() => List<Carrier>.of(_store.carriers));

  @override
  Future<void> save(Carrier carrier) async => _store.upsert(
    _store.carriers,
    carrier,
    (Carrier other) => other.id == carrier.id,
  );

  @override
  Future<void> saveAll(List<Carrier> carriers) async {
    for (final Carrier carrier in carriers) {
      _store.upsert(
        _store.carriers,
        carrier,
        (Carrier other) => other.id == carrier.id,
      );
    }
  }

  @override
  Future<void> delete(String carrierId) async {
    final int index = _store.carriers.indexWhere(
      (Carrier carrier) => carrier.id == carrierId,
    );
    if (index == -1) return;

    _store.carriers[index] = _store.carriers[index].copyWith(
      deletedAt: DateTime.now(),
    );
    _store.notifyChanged();
  }
}

class InMemoryListingRepository implements ListingRepository {
  const InMemoryListingRepository(this._store);

  final MockStore _store;

  // Newest first, the way the real query reads them back.
  @override
  Stream<List<Listing>> watchListings() => _store.watch(
    () =>
        List<Listing>.of(_store.listings)
          ..sort((Listing a, Listing b) => b.createdAt.compareTo(a.createdAt)),
  );

  @override
  Stream<List<Listing>> watchListingsForItem(String itemId) => _store.watch(
    () => _store.listings.where((Listing l) => l.itemId == itemId).toList(),
  );

  @override
  Future<void> save(Listing listing) async => _store.upsert(
    _store.listings,
    listing,
    (Listing other) => other.id == listing.id,
  );

  @override
  Future<void> saveAll(
    List<Listing> listings, {
    List<ListingPriceChange> priceChanges = const <ListingPriceChange>[],
  }) async {
    _store.listingPriceChanges.addAll(priceChanges);
    for (final Listing listing in listings) {
      final int index = _store.listings.indexWhere(
        (Listing other) => other.id == listing.id,
      );

      if (index == -1) {
        _store.listings.add(listing);
      } else {
        _store.listings[index] = listing;
      }
    }

    _store.notifyChanged();
  }

  @override
  Stream<List<ListingPriceChange>> watchPriceChangesForItem(String itemId) =>
      _store.watch(
        () =>
            _store.listingPriceChanges
                .where((ListingPriceChange change) => change.itemId == itemId)
                .toList()
              ..sort(
                (ListingPriceChange a, ListingPriceChange b) =>
                    b.changedAt.compareTo(a.changedAt),
              ),
      );
}

class InMemoryPricingRuleRepository implements PricingRuleRepository {
  const InMemoryPricingRuleRepository(this._store);

  final MockStore _store;

  @override
  Stream<List<PricingRule>> watchRules() =>
      _store.watch(() => List<PricingRule>.of(_store.pricingRules));

  @override
  Future<void> save(PricingRule rule) async => _store.upsert(
    _store.pricingRules,
    rule,
    (PricingRule other) => other.id == rule.id,
  );

  @override
  Future<void> delete(String ruleId) async {
    final int index = _store.pricingRules.indexWhere(
      (PricingRule rule) => rule.id == ruleId,
    );
    if (index == -1) return;

    _store.pricingRules[index] = _store.pricingRules[index].copyWith(
      deletedAt: DateTime.now(),
    );
    _store.notifyChanged();
  }
}

class InMemorySupplierProductRepository implements SupplierProductRepository {
  const InMemorySupplierProductRepository(this._store);

  final MockStore _store;

  @override
  Stream<List<SupplierProduct>> watchProducts() =>
      _store.watch(() => List<SupplierProduct>.of(_store.supplierProducts));

  @override
  Future<void> save(SupplierProduct product) async => _store.upsert(
    _store.supplierProducts,
    product,
    (SupplierProduct other) => other.id == product.id,
  );

  @override
  Future<void> saveAll(List<SupplierProduct> products) async {
    for (final SupplierProduct product in products) {
      await save(product);
    }
  }

  @override
  Future<void> delete(String productId) async {
    final int index = _store.supplierProducts.indexWhere(
      (SupplierProduct product) => product.id == productId,
    );
    if (index == -1) return;

    _store.supplierProducts[index] = _store.supplierProducts[index].copyWith(
      deletedAt: DateTime.now(),
    );
    _store.notifyChanged();
  }
}

class InMemorySupplierOrderRepository implements SupplierOrderRepository {
  const InMemorySupplierOrderRepository(this._store);

  final MockStore _store;

  @override
  Stream<List<SupplierOrder>> watchSupplierOrders() =>
      _store.watch(() => List<SupplierOrder>.of(_store.supplierOrders));

  @override
  Future<void> save(SupplierOrder supplierOrder, {Order? order}) async {
    if (order != null) {
      final int index = _store.orders.indexWhere(
        (Order other) => other.id == order.id,
      );
      if (index != -1) _store.orders[index] = order;
    }
    _store.upsert(
      _store.supplierOrders,
      supplierOrder,
      (SupplierOrder other) => other.id == supplierOrder.id,
    );
  }
}

class InMemorySourceRepository implements SourceRepository {
  const InMemorySourceRepository(this._store);

  final MockStore _store;

  @override
  Stream<List<Source>> watchSources() => _store.watch(
    () => _store.sources.where((Source source) => !source.isDeleted).toList(),
  );

  @override
  Future<Source?> findById(String id) async =>
      _store.sources.where((Source source) => source.id == id).firstOrNull;

  @override
  Future<void> save(Source source) async => _store.upsert(
    _store.sources,
    source,
    (Source other) => other.id == source.id,
  );

  @override
  Future<void> delete(String id) async {
    _store.sources.removeWhere((Source source) => source.id == id);
    _store.notifyChanged();
  }
}

class InMemoryPurchaseRepository implements PurchaseRepository {
  const InMemoryPurchaseRepository(this._store);

  final MockStore _store;

  @override
  Stream<List<Purchase>> watchPurchases() => _store.watch(() {
    final List<Purchase> live =
        _store.purchases
            .where((Purchase purchase) => !purchase.isDeleted)
            .toList()
          ..sort(
            (Purchase a, Purchase b) =>
                b.purchaseDate.compareTo(a.purchaseDate),
          );

    return live;
  });

  @override
  Stream<List<Purchase>> watchPurchasesForSource(String sourceId) =>
      _store.watch(
        () => _store.purchases
            .where((Purchase p) => p.sourceId == sourceId && !p.isDeleted)
            .toList(),
      );

  @override
  Future<Purchase?> findById(String id) async =>
      _store.purchases.where((Purchase p) => p.id == id).firstOrNull;

  @override
  Future<void> save(Purchase purchase) async => _store.upsert(
    _store.purchases,
    purchase,
    (Purchase other) => other.id == purchase.id,
  );

  @override
  Future<void> delete(String id) async {
    _store.purchases.removeWhere((Purchase purchase) => purchase.id == id);
    _store.notifyChanged();
  }
}

class InMemoryOfferRepository implements OfferRepository {
  const InMemoryOfferRepository(this._store);

  final MockStore _store;

  @override
  Stream<List<Offer>> watchOffers() => _store.watch(() {
    final List<Offer> sorted = List<Offer>.of(_store.offers)
      ..sort((Offer a, Offer b) => b.createdAt.compareTo(a.createdAt));

    return sorted;
  });

  @override
  Future<void> save(Offer offer) async => _store.upsert(
    _store.offers,
    offer,
    (Offer other) => other.id == offer.id,
  );
}

class InMemoryCategoryRepository implements CategoryRepository {
  const InMemoryCategoryRepository(this._store);

  final MockStore _store;

  @override
  Stream<List<ItemCategory>> watchCategories() => _store.watch(() {
    final List<ItemCategory> live =
        _store.categories
            .where((ItemCategory category) => !category.isDeleted)
            .toList()
          ..sort((ItemCategory a, ItemCategory b) => a.name.compareTo(b.name));

    return live;
  });

  @override
  Future<void> save(ItemCategory category) => Future<void>.sync(
    () => _store.upsert(
      _store.categories,
      category,
      (ItemCategory other) => other.id == category.id,
    ),
  );

  @override
  Future<void> delete(String id) async {
    final int index = _store.categories.indexWhere(
      (ItemCategory category) => category.id == id,
    );

    if (index == -1) return;

    _store.categories[index] = _store.categories[index].copyWith(
      deletedAt: DateTime.now(),
    );
    _store.notifyChanged();
  }
}

class InMemoryLocationRepository implements LocationRepository {
  const InMemoryLocationRepository(this._store);

  final MockStore _store;

  @override
  Stream<List<StorageLocation>> watchLocations() => _store.watch(
    () => _store.locations
        .where((StorageLocation location) => !location.isDeleted)
        .toList(),
  );

  @override
  Future<void> save(StorageLocation location) => Future<void>.sync(
    () => _store.upsert(
      _store.locations,
      location,
      (StorageLocation other) => other.id == location.id,
    ),
  );

  @override
  Future<void> delete(String id) async {
    final int index = _store.locations.indexWhere(
      (StorageLocation location) => location.id == id,
    );

    if (index == -1) return;

    _store.locations[index] = _store.locations[index].copyWith(
      deletedAt: DateTime.now(),
    );
    _store.notifyChanged();
  }
}

class InMemoryExpenseRepository implements ExpenseRepository {
  const InMemoryExpenseRepository(this._store);

  final MockStore _store;

  @override
  Stream<List<Expense>> watchExpenses() => _store.watch(() {
    final List<Expense> live =
        _store.expenses.where((Expense expense) => !expense.isDeleted).toList()
          ..sort((Expense a, Expense b) => b.date.compareTo(a.date));

    return live;
  });

  @override
  Stream<List<Expense>> watchExpensesForOrder(String orderId) => _store.watch(
    () => _store.expenses.where((Expense e) => e.orderId == orderId).toList(),
  );

  @override
  Future<void> save(Expense expense) async => _store.upsert(
    _store.expenses,
    expense,
    (Expense other) => other.id == expense.id,
  );

  @override
  Future<void> delete(String id) async {
    _store.expenses.removeWhere((Expense expense) => expense.id == id);
    _store.notifyChanged();
  }
}

/// A billing backend with no store behind it.
///
/// **Purchases succeed here, and that is the point.** Every other in-memory
/// repository exists so a screen can be looked at before Firebase; this one
/// exists so the *paywall and the limits* can be walked end to end before
/// RevenueCat — hit the free item cap, upgrade, watch the cap lift. A mock
/// that refused to buy would leave the whole gating path unexercised until
/// the day the store is live.
///
/// Nothing is persisted, so a restart puts the demo business back on Free.
class InMemorySubscriptionRepository implements SubscriptionRepository {
  const InMemorySubscriptionRepository(this._store);

  /// What the fake store sells. Prices are formatted strings for the same
  /// reason the real ones are — see `PlanOffering`.
  static const List<PlanOffering> catalogue = <PlanOffering>[
    PlanOffering(
      productId: 'mock_premium_monthly',
      plan: SellerPlan.premium,
      period: BillingPeriod.monthly,
      formattedPrice: r'$9.99',
    ),
    PlanOffering(
      productId: 'mock_premium_yearly',
      plan: SellerPlan.premium,
      period: BillingPeriod.yearly,
      formattedPrice: r'$89.99',
      // Yearly alone, the way the store is configured, so the trial copy is
      // walkable before RevenueCat.
      introOffer: PlanIntroOffer(
        unit: IntroPeriodUnit.week,
        unitCount: MockPlanConstant.mockTrialWeeks,
        formattedPrice: r'$0.00',
        isFree: true,
      ),
    ),
  ];

  final MockStore _store;

  @override
  Stream<SubscriptionStatus> watchStatus() => _store.watch(_read);

  @override
  Future<List<PlanOffering>> offerings() async => catalogue;

  @override
  Future<SubscriptionStatus> purchase(PlanOffering offering) async {
    _store.plan = offering.plan;
    _store.notifyChanged();

    return _read();
  }

  /// Nothing to restore from — the fake store has no history, and returning
  /// the current plan is the honest answer rather than a reset to Free.
  @override
  Future<SubscriptionStatus> restore() async => _read();

  /// The demo has no account to identify (`mock_data/CLAUDE.md`) and no
  /// backend for the webhook to write to, so both are inert.
  @override
  Future<void> identify(String uid) async {}

  @override
  Future<void> forget() async {}

  SubscriptionStatus _read() => _store.plan.isPaid
      ? SubscriptionStatus(
          plan: _store.plan,
          source: SubscriptionSource.appStore,
          renewsAt: DateTime.now().add(MockPlanConstant.mockRenewal),
          willRenew: true,
        )
      : SubscriptionStatus.free;
}

/// The one number the fake subscription needs.
final class MockPlanConstant {
  /// How long the fake trial runs, so the paywall's trial copy has something
  /// to render in mock mode.
  static const int mockTrialWeeks = 1;

  /// How far out a mock purchase renews. A month, so the Subscription screen
  /// has a plausible date to render rather than an empty row.
  static const Duration mockRenewal = Duration(days: 30);
}

/// The demo business, editable the way the real one is.
///
/// **The account half is deliberately inert.** Mock mode has no account by
/// construction (`lib/features/mock_data/CLAUDE.md`), so a profile, a second
/// workspace and a "reopen this one next time" pointer have nothing to mean.
/// They are no-ops rather than throws: a demo that crashed on sign-in
/// bookkeeping would be a worse backend than none.
class InMemoryWorkspaceRepository implements WorkspaceRepository {
  const InMemoryWorkspaceRepository(this._store);

  final MockStore _store;

  @override
  Stream<Workspace?> watchWorkspace(String workspaceId) =>
      _store.watch(() => _store.workspace);

  @override
  Stream<List<Member>> watchMembers(String workspaceId) =>
      _store.watch(() => _store.dataset.members);

  @override
  Future<void> updateWorkspace(Workspace workspace) async {
    _store.workspace = workspace;
    _store.notifyChanged();
  }

  @override
  Stream<UserProfile?> watchProfile(String uid) =>
      Stream<UserProfile?>.value(null);

  @override
  Future<void> ensureProfile({
    required String uid,
    String? displayName,
    String? email,
    String? photoUrl,
  }) async {}

  /// Returns the demo business rather than making a second one: the mock
  /// world holds exactly one, and handing back a new id would point every
  /// repository at a workspace with nothing in it.
  @override
  Future<String> createWorkspace({
    required String name,
    required String country,
    required String currency,
    required String ownerId,
    String? ownerName,
    String? ownerEmail,
    String? businessType,
    required List<Marketplace> marketplaces,
    required List<ItemCategory> categories,
    required List<Carrier> carriers,
  }) async => _store.workspace.id;

  /// **Does nothing, and the demo never offers it.** The mock world holds one
  /// business and no account, so there is no owner to authorise the delete and
  /// nothing to fall back to afterwards — Settings draws the control only for
  /// a real owner, which mock mode has no way to be.
  @override
  Future<void> deleteWorkspace(String workspaceId) async {}

  @override
  Future<void> setLastWorkspace({
    required String uid,
    required String workspaceId,
  }) async {}
}

/// Emptying the demo business, in memory.
///
/// **It really does empty it**, unlike [InMemoryWorkspaceRepository]'s no-op
/// delete: there is nothing to authorise and nothing to fall back to, so the
/// screens can be looked at with no rows in them and the seed card fills them
/// again. A restart does too — nothing here is persisted.
class InMemoryWorkspacePurgeRepository implements WorkspacePurgeRepository {
  const InMemoryWorkspacePurgeRepository(this._store);

  final MockStore _store;

  @override
  Future<int> deleteAllRecords() async => _store.clearRecords();

  @override
  Future<int> deleteRecordsExceptDefaults() async =>
      _store.clearRecords(keepDefaults: true);
}

/// App config with nothing behind it.
///
/// **It emits the fallback, so mock mode runs with monetisation ON.** A
/// developer wants the gates in the way by default — a mock build that
/// silently unlocked everything is one where a paywall bug is invisible until
/// release. Flipping the switch is done on the real document.
class InMemoryAppConfigRepository implements AppConfigRepository {
  const InMemoryAppConfigRepository();

  @override
  Stream<AppConfig> watch() => Stream<AppConfig>.value(AppConfig.fallback);
}
