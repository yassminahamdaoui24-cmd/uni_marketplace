/// Outils pour les numéros de téléphone marocains.
/// Format stocké dans Firestore : local, 10 chiffres (ex. 0775750635).
class TelephoneUtils {
  static final RegExp _formatValide = RegExp(r'^(0|\+212|00212)[5-7]\d{8}$');

  /// Retire les espaces, points et tirets (ex. "07 75-75.06.35").
  static String nettoyer(String numero) =>
      numero.replaceAll(RegExp(r'[\s.\-]'), '');

  /// Vrai si le numéro est un numéro marocain valide
  /// (0X, +212X ou 00212X suivi de 8 chiffres, X entre 5 et 7).
  static bool estValide(String numero) =>
      _formatValide.hasMatch(nettoyer(numero));

  /// Format international sans "+", attendu par WhatsApp (ex. 212775750635).
  /// Retourne null si le numéro est invalide.
  static String? versInternational(String numero) {
    final propre = nettoyer(numero);
    if (!_formatValide.hasMatch(propre)) return null;
    if (propre.startsWith('+212')) return propre.substring(1);
    if (propre.startsWith('00212')) return propre.substring(2);
    return '212${propre.substring(1)}';
  }
}