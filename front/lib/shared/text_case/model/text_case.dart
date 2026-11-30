/// Changes of letter case that several parts of the app share.
abstract final class LangwijTextCase {
  /// The text with its first letter a capital; the rest stays as it is.
  static String capitalizeFirstLetter(String text) {
    if (text.isEmpty) return text;
    return text[0].toUpperCase() + text.substring(1);
  }
}
