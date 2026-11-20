import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/network/api_client.dart';
import '../../core/providers.dart';

class DraftItem {
  const DraftItem({
    required this.id,
    required this.type,
    required this.data,
    this.userId,
    this.createdAt,
    this.updatedAt,
  });

  final String id;
  final String type;
  final Map<String, dynamic> data;
  final int? userId;
  final DateTime? createdAt;
  final DateTime? updatedAt;

  factory DraftItem.fromJson(Map<String, dynamic> json) {
    return DraftItem(
      id: json['id']?.toString() ?? '',
      type: json['type']?.toString() ?? 'real-estate',
      data: json['data'] is Map
          ? Map<String, dynamic>.from(json['data'] as Map)
          : const {},
      userId: json['userId'] is int
          ? json['userId'] as int
          : int.tryParse(json['userId']?.toString() ?? ''),
      createdAt: json['createdAt'] != null
          ? DateTime.tryParse(json['createdAt'].toString())
          : null,
      updatedAt: json['updatedAt'] != null
          ? DateTime.tryParse(json['updatedAt'].toString())
          : null,
    );
  }
}

class DraftsRepository {
  DraftsRepository(this._api);
  final ApiClient _api;

  Future<List<DraftItem>> list() async {
    try {
      final res = await _api.get('/drafts', auth: true);
      final raw = res is List ? res : (res is Map ? res['data'] : null);
      if (raw is List) {
        return raw
            .whereType<Map>()
            .map((e) => DraftItem.fromJson(Map<String, dynamic>.from(e)))
            .toList();
      }
      return const [];
    } catch (_) {
      return const [];
    }
  }

  Future<DraftItem?> saveDraft({
    required String type,
    required Map<String, dynamic> data,
  }) async {
    try {
      final res = await _api.post(
        '/drafts',
        auth: true,
        body: {'type': type, 'data': data},
      );
      if (res is Map) {
        return DraftItem.fromJson(Map<String, dynamic>.from(res));
      }
      return null;
    } catch (_) {
      return null;
    }
  }

  Future<bool> deleteDraft(String id) async {
    try {
      await _api.delete('/drafts/$id', auth: true);
      return true;
    } catch (_) {
      return false;
    }
  }
}

final draftsRepositoryProvider = Provider<DraftsRepository>(
  (ref) => DraftsRepository(ref.watch(apiClientProvider)),
);
