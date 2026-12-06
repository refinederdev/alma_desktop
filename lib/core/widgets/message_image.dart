import 'dart:typed_data';

import 'package:alma_desktop/core/services/message_media_service.dart';
import 'package:alma_desktop/features/global/presentation/controllers/global_controller.dart';
import 'package:flutter/material.dart';

class MessageImage extends StatefulWidget {
  const MessageImage({
    super.key,
    required this.url,
    required this.fit,
    required this.errorBuilder,
    this.width,
    this.height,
  });

  final String url;
  final BoxFit fit;
  final double? width;
  final double? height;
  final ImageErrorWidgetBuilder errorBuilder;

  @override
  State<MessageImage> createState() => _MessageImageState();
}

class _MessageImageState extends State<MessageImage> {
  Future<Uint8List>? _bytes;
  String? _requestUrl;
  String? _requestToken;

  @override
  Widget build(BuildContext context) {
    final uri = MessageMediaService.resolve(widget.url);
    final token = GlobalController.to.token;
    if (!MessageMediaService.isPrivateAttachment(uri) &&
        MessageMediaService.headers(uri, token).isEmpty) {
      return Image.network(
        uri.toString(),
        width: widget.width,
        height: widget.height,
        fit: widget.fit,
        errorBuilder: widget.errorBuilder,
      );
    }

    if (_requestUrl != widget.url || token != _requestToken) {
      _requestUrl = widget.url;
      _requestToken = token;
      _bytes = MessageMediaService.bytes(uri, token);
    }
    return FutureBuilder<Uint8List>(
      key: ObjectKey(_bytes),
      future: _bytes,
      builder: (context, snapshot) {
        if (snapshot.hasError) {
          return widget.errorBuilder(
            context,
            snapshot.error!,
            snapshot.stackTrace,
          );
        }
        if (!snapshot.hasData) {
          return SizedBox(width: widget.width, height: widget.height);
        }
        return Image.memory(
          snapshot.requireData,
          width: widget.width,
          height: widget.height,
          fit: widget.fit,
          errorBuilder: widget.errorBuilder,
        );
      },
    );
  }
}
