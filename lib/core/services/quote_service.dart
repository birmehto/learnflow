import '../../../core/constants/quotes.dart';
import '../../../core/util/app_logger.dart';

class QuoteService {
  /// Get a motivational quote, with fallback if no plan quote is available
  static Map<String, String> getQuote({
    String? planQuoteText,
    String? planQuoteAuthor,
    bool useFallback = false,
  }) {
    try {
      if (useFallback || planQuoteText == null || planQuoteText.isEmpty) {
        final fallbackQuote = AppQuotes.getRandomQuote();
        AppLogger.info('Using fallback quote: ${fallbackQuote['author']}');
        return fallbackQuote;
      }

      // Use quote from learning plan
      AppLogger.info('Using plan quote: $planQuoteAuthor');
      return {
        'text': planQuoteText,
        'author': planQuoteAuthor ?? 'Unknown',
      };
    } catch (e) {
      AppLogger.error('Error getting quote: $e');
      // Always return a fallback quote in case of error
      return AppQuotes.getRandomQuote();
    }
  }

  /// Check if a plan quote is valid and available
  static bool hasValidQuote(String? quoteText) {
    return quoteText != null && quoteText.isNotEmpty;
  }
}
