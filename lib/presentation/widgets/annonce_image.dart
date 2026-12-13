import 'dart:io';
import 'dart:typed_data';

import 'package:flutter/foundation.dart' show kIsWeb;
import 'package:flutter/material.dart';

import '../../core/utils/image_utils.dart';

/// Affiche l'image d'une annonce, quelle que soit la forme de imageUrl :
/// - lien web (https://...)
/// - image encodée dans Firestore (data:image/...;base64,...)
/// - ancien chemin de fichier local (mobile uniquement)
/// - vide ou illisible : un pictogramme à la place.
class AnnonceImage extends StatefulWidget {
  final String imageUrl;
  final BoxFit fit;
  final double? width;
  final double? height;

  const AnnonceImage({
    super.key,
    required this.imageUrl,
    this.fit = BoxFit.cover,
    this.width = double.infinity,
    this.height,
  });

  @override
  State<AnnonceImage> createState() => _AnnonceImageState();
}

class _AnnonceImageState extends State<AnnonceImage> {
  static const Color terracotta = Color(0xFF824C35);
  static const Color beige = Color(0xFFF5EBDD);

  // Décodé une seule fois (et pas à chaque reconstruction de l'écran).
  Uint8List? _octets;

  @override
  void initState() {
    super.initState();
    _octets = ImageUtils.decoder(widget.imageUrl);
  }

  @override
  void didUpdateWidget(covariant AnnonceImage ancien) {
    super.didUpdateWidget(ancien);
    if (ancien.imageUrl != widget.imageUrl) {
      _octets = ImageUtils.decoder(widget.imageUrl);
    }
  }

  Widget _pictogramme({bool erreur = false}) {
    return Container(
      width: widget.width,
      height: widget.height,
      color: beige,
      child: Center(
        child: Icon(
          erreur ? Icons.broken_image_outlined : Icons.image_outlined,
          size: 45,
          color: terracotta,
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final url = widget.imageUrl.trim();

    if (url.isEmpty) return _pictogramme();

    Widget erreur(BuildContext context, Object error, StackTrace? trace) =>
        _pictogramme(erreur: true);

    final octets = _octets;
    if (octets != null) {
      return Image.memory(
        octets,
        width: widget.width,
        height: widget.height,
        fit: widget.fit,
        gaplessPlayback: true,
        errorBuilder: erreur,
      );
    }

    if (url.startsWith('http')) {
      return Image.network(
        url,
        width: widget.width,
        height: widget.height,
        fit: widget.fit,
        errorBuilder: erreur,
      );
    }

    // Ancien format : chemin de fichier local, impossible sur le web.
    if (!kIsWeb && !ImageUtils.estDataUri(url)) {
      return Image.file(
        File(url),
        width: widget.width,
        height: widget.height,
        fit: widget.fit,
        errorBuilder: erreur,
      );
    }

    return _pictogramme(erreur: true);
  }
}