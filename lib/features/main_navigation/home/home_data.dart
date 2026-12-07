import '../../../core/localization/locale_keys.dart';

enum HomeCategory { all, phones, wallets, keys }

enum HomeView { list, map }

class HomeReport {
  const HomeReport({
    required this.titleKey,
    required this.placeKey,
    required this.timeKey,
    required this.initials,
    required this.category,
    required this.isFound,
  });

  final String titleKey;
  final String placeKey;
  final String timeKey;
  final String initials;
  final HomeCategory category;
  final bool isFound;
}

const homeReports = [
  HomeReport(
    titleKey: LocaleKeys.homeWalletTitle,
    placeKey: LocaleKeys.homeWalletPlace,
    timeKey: LocaleKeys.homeWalletTime,
    initials: 'WL',
    category: HomeCategory.wallets,
    isFound: false,
  ),
  HomeReport(
    titleKey: LocaleKeys.homeKeysTitle,
    placeKey: LocaleKeys.homeKeysPlace,
    timeKey: LocaleKeys.homeKeysTime,
    initials: 'KY',
    category: HomeCategory.keys,
    isFound: true,
  ),
  HomeReport(
    titleKey: LocaleKeys.homePhoneTitle,
    placeKey: LocaleKeys.homePhonePlace,
    timeKey: LocaleKeys.homePhoneTime,
    initials: 'PH',
    category: HomeCategory.phones,
    isFound: false,
  ),
];
