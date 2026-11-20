import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../common/models/paginated.dart';
import '../../core/network/api_client.dart';
import '../../core/providers.dart';

/// Sovg'a katalogi (`/wallet/prizes`) — coin evaziga olinadigan sovg'alar.
class Prize {
  const Prize({
    required this.id,
    required this.title,
    required this.description,
    required this.coinPrice,
    required this.stock,
    required this.images,
    required this.isActive,
  });

  final int id;
  final String title;
  final String description;
  final int coinPrice;
  final int stock;
  final List<String> images;
  final bool isActive;

  bool get inStock => stock > 0;

  factory Prize.fromJson(Map<String, dynamic> j) => Prize(
    id: asInt(j['id']) ?? 0,
    title: asString(j['title']),
    description: asString(j['description']),
    coinPrice: asInt(j['coinPrice']) ?? 0,
    stock: asInt(j['stock']) ?? 0,
    images: (j['images'] as List? ?? const [])
        .map((e) => asString(e))
        .where((e) => e.isNotEmpty)
        .toList(),
    isActive: j['isActive'] == true,
  );
}

/// Sovg'a buyurtmasi (`/wallet/prizes/orders/...`).
class PrizeOrder {
  const PrizeOrder({
    required this.id,
    required this.prizeId,
    required this.coinPaid,
    required this.status,
    this.userNote,
    this.adminNote,
    this.reviewComment,
    this.prize,
  });

  final int id;
  final int prizeId;
  final int coinPaid;
  final String status; // PENDING | COMPLETED | CANCELLED
  final String? userNote;
  final String? adminNote;
  final String? reviewComment;
  final Prize? prize;

  bool get isReviewed => reviewComment != null && reviewComment!.isNotEmpty;

  factory PrizeOrder.fromJson(Map<String, dynamic> j) => PrizeOrder(
    id: asInt(j['id']) ?? 0,
    prizeId: asInt(j['prizeId']) ?? 0,
    coinPaid: asInt(j['coinPaid']) ?? 0,
    status: asString(j['status'], 'PENDING'),
    userNote: j['userNote'] as String?,
    adminNote: j['adminNote'] as String?,
    reviewComment: j['reviewComment'] as String?,
    prize: j['prize'] is Map
        ? Prize.fromJson(Map<String, dynamic>.from(j['prize'] as Map))
        : null,
  );
}

class PrizeRepository {
  PrizeRepository(this._api);
  final ApiClient _api;

  Future<Paginated<Prize>> catalog({
    int page = 1,
    int limit = 20,
    String? search,
    int? minCoin,
    int? maxCoin,
    bool? inStockOnly,
  }) async {
    final res = await _api.get(
      '/wallet/prizes',
      query: {
        'page': page,
        'limit': limit,
        if (search != null && search.trim().isNotEmpty) 'search': search.trim(),
        'minCoin': ?minCoin,
        'maxCoin': ?maxCoin,
        'inStockOnly': ?inStockOnly,
      },
    );
    return Paginated.parse(res, Prize.fromJson);
  }

  Future<Prize> byId(int id) async {
    final res = await _api.get('/wallet/prizes/$id');
    return Prize.fromJson(unwrap(res));
  }

  /// Sovg'ani coin evaziga olish. Natija — yaratilgan buyurtma.
  Future<PrizeOrder> redeem(int prizeId, {String? userNote}) async {
    final res = await _api.post(
      '/wallet/prizes/$prizeId/redeem',
      body: {
        if (userNote != null && userNote.trim().isNotEmpty)
          'userNote': userNote.trim(),
      },
    );
    return PrizeOrder.fromJson(unwrap(res));
  }

  Future<Paginated<PrizeOrder>> myOrders({
    int page = 1,
    int limit = 20,
    String? status,
  }) async {
    final res = await _api.get(
      '/wallet/prizes/orders/my',
      query: {
        'page': page,
        'limit': limit,
        'status': ?status,
      },
    );
    return Paginated.parse(res, PrizeOrder.fromJson);
  }

  Future<PrizeOrder> orderById(int id) async {
    final res = await _api.get('/wallet/prizes/orders/$id');
    return PrizeOrder.fromJson(unwrap(res));
  }

  /// Topshirilgan sovg'a bo'yicha fikr qoldirish.
  Future<PrizeOrder> review(int orderId, String comment) async {
    final res = await _api.post(
      '/wallet/prizes/orders/$orderId/review',
      body: {'comment': comment.trim()},
    );
    return PrizeOrder.fromJson(unwrap(res));
  }
}

final prizeRepositoryProvider = Provider<PrizeRepository>(
  (ref) => PrizeRepository(ref.watch(apiClientProvider)),
);
