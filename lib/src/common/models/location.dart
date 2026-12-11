import '../../core/utils/formatters.dart';
import 'paginated.dart';

class AppLocation {
  factory AppLocation.fromJson(Map<String, dynamic> j) => AppLocation(
    id: asInt(j['id']) ?? 0,
    name: cleanServerText(asString(j['name'])),
    type: j['type']?.toString(),
    parentId: asInt(j['parentId']),
  );
  const AppLocation({
    required this.id,
    required this.name,
    this.type,
    this.parentId,
  });

  final int id;
  final String name;
  final String? type;
  final int? parentId;

  @override
  bool operator ==(Object other) => other is AppLocation && other.id == id;

  @override
  int get hashCode => id.hashCode;
}
