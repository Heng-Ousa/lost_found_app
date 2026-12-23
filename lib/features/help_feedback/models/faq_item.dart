import 'package:get/get.dart';
import 'package:l_f_app/core/localization/locale_keys.dart';

class FaqItem {
  final String questionKey;
  final String answerKey;

  const FaqItem({required this.questionKey, required this.answerKey});

  String get question => questionKey.tr;
  String get answer => answerKey.tr;
}

/// Static help content shown in the Help & Feedback screen.
/// Text lives in the translation files (English and Khmer).
const faqItems = <FaqItem>[
  FaqItem(
    questionKey: LocaleKeys.faqProofQuestion,
    answerKey: LocaleKeys.faqProofAnswer,
  ),
  FaqItem(
    questionKey: LocaleKeys.faqMeetQuestion,
    answerKey: LocaleKeys.faqMeetAnswer,
  ),
  FaqItem(
    questionKey: LocaleKeys.faqRewardQuestion,
    answerKey: LocaleKeys.faqRewardAnswer,
  ),
  FaqItem(
    questionKey: LocaleKeys.faqCloseQuestion,
    answerKey: LocaleKeys.faqCloseAnswer,
  ),
];
