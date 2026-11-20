import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/cupertino.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/providers.dart';

/// Faqat token bilan ochiladigan rasm (masalan `GET /chats/{id}/files/{f}`)
/// — so'rovga `Authorization: Bearer ...` qo'shib yuklaydi.
class ProtectedNetworkImage extends ConsumerStatefulWidget {
  const ProtectedNetworkImage({
    super.key,
    required this.url,
    this.width,
    this.height,
    this.fit = BoxFit.cover,
  });
  final String url;
  final double? width;
  final double? height;
  final BoxFit fit;

  @override
  ConsumerState<ProtectedNetworkImage> createState() =>
      _ProtectedNetworkImageState();
}

class _ProtectedNetworkImageState extends ConsumerState<ProtectedNetworkImage> {
  String? _token;
  bool _ready = false;

  @override
  void initState() {
    super.initState();
    ref.read(tokenStorageProvider).readAccess().then((t) {
      if (mounted) {
        setState(() {
          _token = t;
          _ready = true;
        });
      }
    });
  }

  Widget _placeholder() => SizedBox(
    width: widget.width,
    height: widget.height ?? 160,
    child: const Center(child: CupertinoActivityIndicator()),
  );

  @override
  Widget build(BuildContext context) {
    if (!_ready) return _placeholder();
    return CachedNetworkImage(
      imageUrl: widget.url,
      httpHeaders: {if (_token != null) 'Authorization': 'Bearer $_token'},
      width: widget.width,
      height: widget.height,
      fit: widget.fit,
      placeholder: (_, _) => _placeholder(),
      errorWidget: (_, _, _) => const Padding(
        padding: EdgeInsets.all(12),
        child: Icon(CupertinoIcons.photo),
      ),
    );
  }
}
