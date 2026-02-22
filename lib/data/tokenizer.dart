class Tokenizer {
  static final Set<String> _stopwords = {
    "the", "a", "an", "and", "or", "to", "of", "in", "on", "for", "with", "is",
    "are", "was", "were", "be", "as", "by", "it", "this", "that", "from", "at",
    // Arabic Stopwords
    "من", "في", "على", "إلى", "عن", "مع", "هذا", "هذه", "التي", "الذي", "أن",
    "إن", "هل", "أو", "ثم", "قد", "لقد", "كان", "كانت", "كل", "ما", "لم", "لن",
    "هو", "هي", "إذ", "إذا", "بين", "نحن", "أنتم", "هم",
  };

  List<String> tokenize(String text) {
    if (text.isEmpty) return [];

    final normalized = _normalizeArabic(text.toLowerCase());

    return normalized
        .split(RegExp(r"[^a-z0-9\u0600-\u06FF']+"))
        .map((token) => token.trim())
        .where((token) => token.isNotEmpty)
        .where((token) => !_stopwords.contains(token))
        .toList();
  }

  String _normalizeArabic(String text) {
    // Remove Tashkeel (diacritics)
    final tashkeel = RegExp(r"[\u064B-\u0652]");
    var result = text.replaceAll(tashkeel, "");

    // Normalize Alef
    result = result.replaceAll(RegExp(r"[إأآ]"), "ا");
    // Normalize Yeh
    result = result.replaceAll(RegExp(r"ى"), "ي");
    // Normalize Teh Marbuta
    result = result.replaceAll(RegExp(r"ة"), "ه");

    return result;
  }
}
