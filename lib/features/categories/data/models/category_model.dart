enum SyncStatus { synced, pendingCreate, pendingUpdate, pendingDelete }

class CategoryModel {
  final int? id;
  final String localId;
  final String name;
  final String? description;
  final double price;
  final bool isAvailable;
  final SyncStatus syncStatus;

  CategoryModel({
    this.id,
    String? localId,
    required this.name,
    this.description,
    this.price = 0,
    this.isAvailable = true,
    this.syncStatus = SyncStatus.synced,
  }) : localId = localId ?? (id?.toString() ?? DateTime.now().millisecondsSinceEpoch.toString());

  factory CategoryModel.fromJson(Map<String, dynamic> json) {
    final rawPrice = json['price'];
    final parsedPrice = rawPrice is num
        ? rawPrice.toDouble()
        : double.tryParse(rawPrice?.toString() ?? '') ?? 0.0;

    return CategoryModel(
      id: json['id'] is int ? json['id'] as int : int.tryParse('${json['id']}'),
      localId: json['local_id']?.toString() ?? json['id']?.toString(),
      name: (json['title'] ?? json['name'] ?? '').toString(),
      description: json['description']?.toString(),
      price: parsedPrice,
      isAvailable: json['is_available'] is bool ? json['is_available'] as bool : true,
      syncStatus: _parseSyncStatus(json['sync_status']),
    );
  }

  static SyncStatus _parseSyncStatus(dynamic val) {
    if (val is SyncStatus) return val;
    switch (val?.toString()) {
      case 'pendingCreate':
        return SyncStatus.pendingCreate;
      case 'pendingUpdate':
        return SyncStatus.pendingUpdate;
      case 'pendingDelete':
        return SyncStatus.pendingDelete;
      default:
        return SyncStatus.synced;
    }
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'local_id': localId,
      'title': name,
      'description': description,
      'price': price,
      'is_available': isAvailable,
      'sync_status': syncStatus.name,
    };
  }

  CategoryModel copyWith({
    int? id,
    String? localId,
    String? name,
    String? description,
    double? price,
    bool? isAvailable,
    SyncStatus? syncStatus,
  }) {
    return CategoryModel(
      id: id ?? this.id,
      localId: localId ?? this.localId,
      name: name ?? this.name,
      description: description ?? this.description,
      price: price ?? this.price,
      isAvailable: isAvailable ?? this.isAvailable,
      syncStatus: syncStatus ?? this.syncStatus,
    );
  }
}
