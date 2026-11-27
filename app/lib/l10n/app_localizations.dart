import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:intl/intl.dart' as intl;

import 'app_localizations_ar.dart';
import 'app_localizations_en.dart';

// ignore_for_file: type=lint

/// Callers can lookup localized strings with an instance of AppLocalizations
/// returned by `AppLocalizations.of(context)`.
///
/// Applications need to include `AppLocalizations.delegate()` in their app's
/// `localizationDelegates` list, and the locales they support in the app's
/// `supportedLocales` list. For example:
///
/// ```dart
/// import 'l10n/app_localizations.dart';
///
/// return MaterialApp(
///   localizationsDelegates: AppLocalizations.localizationsDelegates,
///   supportedLocales: AppLocalizations.supportedLocales,
///   home: MyApplicationHome(),
/// );
/// ```
///
/// ## Update pubspec.yaml
///
/// Please make sure to update your pubspec.yaml to include the following
/// packages:
///
/// ```yaml
/// dependencies:
///   # Internationalization support.
///   flutter_localizations:
///     sdk: flutter
///   intl: any # Use the pinned version from flutter_localizations
///
///   # Rest of dependencies
/// ```
///
/// ## iOS Applications
///
/// iOS applications define key application metadata, including supported
/// locales, in an Info.plist file that is built into the application bundle.
/// To configure the locales supported by your app, you’ll need to edit this
/// file.
///
/// First, open your project’s ios/Runner.xcworkspace Xcode workspace file.
/// Then, in the Project Navigator, open the Info.plist file under the Runner
/// project’s Runner folder.
///
/// Next, select the Information Property List item, select Add Item from the
/// Editor menu, then select Localizations from the pop-up menu.
///
/// Select and expand the newly-created Localizations item then, for each
/// locale your application supports, add a new item and select the locale
/// you wish to add from the pop-up menu in the Value field. This list should
/// be consistent with the languages listed in the AppLocalizations.supportedLocales
/// property.
abstract class AppLocalizations {
  AppLocalizations(String locale)
    : localeName = intl.Intl.canonicalizedLocale(locale.toString());

  final String localeName;

  static AppLocalizations of(BuildContext context) {
    return Localizations.of<AppLocalizations>(context, AppLocalizations)!;
  }

  static const LocalizationsDelegate<AppLocalizations> delegate =
      _AppLocalizationsDelegate();

  /// A list of this localizations delegate along with the default localizations
  /// delegates.
  ///
  /// Returns a list of localizations delegates containing this delegate along with
  /// GlobalMaterialLocalizations.delegate, GlobalCupertinoLocalizations.delegate,
  /// and GlobalWidgetsLocalizations.delegate.
  ///
  /// Additional delegates can be added by appending to this list in
  /// MaterialApp. This list does not have to be used at all if a custom list
  /// of delegates is preferred or required.
  static const List<LocalizationsDelegate<dynamic>> localizationsDelegates =
      <LocalizationsDelegate<dynamic>>[
        delegate,
        GlobalMaterialLocalizations.delegate,
        GlobalCupertinoLocalizations.delegate,
        GlobalWidgetsLocalizations.delegate,
      ];

  /// A list of this localizations delegate's supported locales.
  static const List<Locale> supportedLocales = <Locale>[
    Locale('ar'),
    Locale('en'),
  ];

  /// No description provided for @appName.
  ///
  /// In en, this message translates to:
  /// **'Cartwise'**
  String get appName;

  /// No description provided for @welcomeTitle.
  ///
  /// In en, this message translates to:
  /// **'Your shopping list, sorted.'**
  String get welcomeTitle;

  /// No description provided for @welcomeBody.
  ///
  /// In en, this message translates to:
  /// **'Type anything. Cartwise finds the aisle, the photo, the price and what matters most.'**
  String get welcomeBody;

  /// No description provided for @welcomeBullet1.
  ///
  /// In en, this message translates to:
  /// **'Aisles and prices filled in for you'**
  String get welcomeBullet1;

  /// No description provided for @welcomeBullet2.
  ///
  /// In en, this message translates to:
  /// **'Works in the store without signal'**
  String get welcomeBullet2;

  /// No description provided for @welcomeBullet3.
  ///
  /// In en, this message translates to:
  /// **'Your family sees the same list, live'**
  String get welcomeBullet3;

  /// No description provided for @createAccount.
  ///
  /// In en, this message translates to:
  /// **'Create account'**
  String get createAccount;

  /// No description provided for @signIn.
  ///
  /// In en, this message translates to:
  /// **'Sign in'**
  String get signIn;

  /// No description provided for @signOut.
  ///
  /// In en, this message translates to:
  /// **'Sign out'**
  String get signOut;

  /// No description provided for @email.
  ///
  /// In en, this message translates to:
  /// **'Email'**
  String get email;

  /// No description provided for @password.
  ///
  /// In en, this message translates to:
  /// **'Password'**
  String get password;

  /// No description provided for @displayName.
  ///
  /// In en, this message translates to:
  /// **'Your name'**
  String get displayName;

  /// No description provided for @forgotPassword.
  ///
  /// In en, this message translates to:
  /// **'Forgot password?'**
  String get forgotPassword;

  /// No description provided for @noAccount.
  ///
  /// In en, this message translates to:
  /// **'New to Cartwise?'**
  String get noAccount;

  /// No description provided for @haveAccount.
  ///
  /// In en, this message translates to:
  /// **'Already have an account?'**
  String get haveAccount;

  /// No description provided for @resetPassword.
  ///
  /// In en, this message translates to:
  /// **'Reset password'**
  String get resetPassword;

  /// No description provided for @sendResetLink.
  ///
  /// In en, this message translates to:
  /// **'Send reset link'**
  String get sendResetLink;

  /// No description provided for @addAnything.
  ///
  /// In en, this message translates to:
  /// **'Add anything…'**
  String get addAnything;

  /// No description provided for @runningLow.
  ///
  /// In en, this message translates to:
  /// **'Running low?'**
  String get runningLow;

  /// No description provided for @estimatedTotal.
  ///
  /// In en, this message translates to:
  /// **'Estimated total'**
  String get estimatedTotal;

  /// No description provided for @itemsUnpriced.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =0{No items unpriced} =1{1 item unpriced} other{{count} items unpriced}}'**
  String itemsUnpriced(int count);

  /// No description provided for @imShopping.
  ///
  /// In en, this message translates to:
  /// **'I\'m shopping'**
  String get imShopping;

  /// No description provided for @byAisle.
  ///
  /// In en, this message translates to:
  /// **'By aisle'**
  String get byAisle;

  /// No description provided for @byPriority.
  ///
  /// In en, this message translates to:
  /// **'By priority'**
  String get byPriority;

  /// No description provided for @aToZ.
  ///
  /// In en, this message translates to:
  /// **'A–Z'**
  String get aToZ;

  /// No description provided for @all.
  ///
  /// In en, this message translates to:
  /// **'All'**
  String get all;

  /// No description provided for @mustBuy.
  ///
  /// In en, this message translates to:
  /// **'Must-buy'**
  String get mustBuy;

  /// No description provided for @mine.
  ///
  /// In en, this message translates to:
  /// **'Mine'**
  String get mine;

  /// No description provided for @missing.
  ///
  /// In en, this message translates to:
  /// **'Missing'**
  String get missing;

  /// No description provided for @sorting.
  ///
  /// In en, this message translates to:
  /// **'Sorting…'**
  String get sorting;

  /// No description provided for @alreadyOnList.
  ///
  /// In en, this message translates to:
  /// **'Already on your list — merge?'**
  String get alreadyOnList;

  /// No description provided for @merge.
  ///
  /// In en, this message translates to:
  /// **'Merge'**
  String get merge;

  /// No description provided for @undo.
  ///
  /// In en, this message translates to:
  /// **'Undo'**
  String get undo;

  /// No description provided for @delete.
  ///
  /// In en, this message translates to:
  /// **'Delete'**
  String get delete;

  /// No description provided for @itemName.
  ///
  /// In en, this message translates to:
  /// **'Name'**
  String get itemName;

  /// No description provided for @quantity.
  ///
  /// In en, this message translates to:
  /// **'Quantity'**
  String get quantity;

  /// No description provided for @note.
  ///
  /// In en, this message translates to:
  /// **'Note'**
  String get note;

  /// No description provided for @aisle.
  ///
  /// In en, this message translates to:
  /// **'Aisle'**
  String get aisle;

  /// No description provided for @importance.
  ///
  /// In en, this message translates to:
  /// **'Importance'**
  String get importance;

  /// No description provided for @nice.
  ///
  /// In en, this message translates to:
  /// **'Nice'**
  String get nice;

  /// No description provided for @should.
  ///
  /// In en, this message translates to:
  /// **'Should'**
  String get should;

  /// No description provided for @must.
  ///
  /// In en, this message translates to:
  /// **'Must'**
  String get must;

  /// No description provided for @price.
  ///
  /// In en, this message translates to:
  /// **'Price'**
  String get price;

  /// No description provided for @yourPrice.
  ///
  /// In en, this message translates to:
  /// **'Your price'**
  String get yourPrice;

  /// No description provided for @estimate.
  ///
  /// In en, this message translates to:
  /// **'estimate'**
  String get estimate;

  /// No description provided for @yourReceipts.
  ///
  /// In en, this message translates to:
  /// **'your receipts'**
  String get yourReceipts;

  /// No description provided for @you.
  ///
  /// In en, this message translates to:
  /// **'You'**
  String get you;

  /// No description provided for @ai.
  ///
  /// In en, this message translates to:
  /// **'AI'**
  String get ai;

  /// No description provided for @notAvailable.
  ///
  /// In en, this message translates to:
  /// **'Not available'**
  String get notAvailable;

  /// No description provided for @findSubstitute.
  ///
  /// In en, this message translates to:
  /// **'Find a substitute'**
  String get findSubstitute;

  /// No description provided for @history.
  ///
  /// In en, this message translates to:
  /// **'History'**
  String get history;

  /// No description provided for @boughtTimes.
  ///
  /// In en, this message translates to:
  /// **'Bought {count}×'**
  String boughtTimes(int count);

  /// No description provided for @tryAlternative.
  ///
  /// In en, this message translates to:
  /// **'Try {name} — usually cheaper'**
  String tryAlternative(String name);

  /// No description provided for @addDetails.
  ///
  /// In en, this message translates to:
  /// **'Add details'**
  String get addDetails;

  /// No description provided for @retryAi.
  ///
  /// In en, this message translates to:
  /// **'Retry AI'**
  String get retryAi;

  /// No description provided for @startShopping.
  ///
  /// In en, this message translates to:
  /// **'Start shopping'**
  String get startShopping;

  /// No description provided for @store.
  ///
  /// In en, this message translates to:
  /// **'Store'**
  String get store;

  /// No description provided for @budgetOptional.
  ///
  /// In en, this message translates to:
  /// **'Budget (optional)'**
  String get budgetOptional;

  /// No description provided for @start.
  ///
  /// In en, this message translates to:
  /// **'Start'**
  String get start;

  /// No description provided for @inCart.
  ///
  /// In en, this message translates to:
  /// **'In cart'**
  String get inCart;

  /// No description provided for @left.
  ///
  /// In en, this message translates to:
  /// **'Left'**
  String get left;

  /// No description provided for @finish.
  ///
  /// In en, this message translates to:
  /// **'Finish'**
  String get finish;

  /// No description provided for @fit.
  ///
  /// In en, this message translates to:
  /// **'Fit'**
  String get fit;

  /// No description provided for @notFound.
  ///
  /// In en, this message translates to:
  /// **'Not found'**
  String get notFound;

  /// No description provided for @missingTray.
  ///
  /// In en, this message translates to:
  /// **'Missing tray'**
  String get missingTray;

  /// No description provided for @substitutes.
  ///
  /// In en, this message translates to:
  /// **'Substitutes'**
  String get substitutes;

  /// No description provided for @whileYoureHere.
  ///
  /// In en, this message translates to:
  /// **'While you\'re here: {name}?'**
  String whileYoureHere(String name);

  /// No description provided for @illTakeThis.
  ///
  /// In en, this message translates to:
  /// **'I\'ll take this'**
  String get illTakeThis;

  /// No description provided for @claimedBy.
  ///
  /// In en, this message translates to:
  /// **'{name} is on this'**
  String claimedBy(String name);

  /// No description provided for @tripSummary.
  ///
  /// In en, this message translates to:
  /// **'Trip summary'**
  String get tripSummary;

  /// No description provided for @bought.
  ///
  /// In en, this message translates to:
  /// **'Bought'**
  String get bought;

  /// No description provided for @estimated.
  ///
  /// In en, this message translates to:
  /// **'Estimated'**
  String get estimated;

  /// No description provided for @actual.
  ///
  /// In en, this message translates to:
  /// **'Actual'**
  String get actual;

  /// No description provided for @carryMissing.
  ///
  /// In en, this message translates to:
  /// **'Carry missing items to the list'**
  String get carryMissing;

  /// No description provided for @done.
  ///
  /// In en, this message translates to:
  /// **'Done'**
  String get done;

  /// No description provided for @meals.
  ///
  /// In en, this message translates to:
  /// **'Meals'**
  String get meals;

  /// No description provided for @whatAreYouCooking.
  ///
  /// In en, this message translates to:
  /// **'What are you cooking?'**
  String get whatAreYouCooking;

  /// No description provided for @planMeal.
  ///
  /// In en, this message translates to:
  /// **'Plan meal'**
  String get planMeal;

  /// No description provided for @addItems.
  ///
  /// In en, this message translates to:
  /// **'Add {count} items'**
  String addItems(int count);

  /// No description provided for @alreadyOnYourList.
  ///
  /// In en, this message translates to:
  /// **'Already on your list'**
  String get alreadyOnYourList;

  /// No description provided for @insights.
  ///
  /// In en, this message translates to:
  /// **'Insights'**
  String get insights;

  /// No description provided for @spendThisMonth.
  ///
  /// In en, this message translates to:
  /// **'Spend this month'**
  String get spendThisMonth;

  /// No description provided for @estimateAccuracy.
  ///
  /// In en, this message translates to:
  /// **'Estimate accuracy'**
  String get estimateAccuracy;

  /// No description provided for @offBy.
  ///
  /// In en, this message translates to:
  /// **'estimates were {pct}% off on average'**
  String offBy(String pct);

  /// No description provided for @topItems.
  ///
  /// In en, this message translates to:
  /// **'Top items'**
  String get topItems;

  /// No description provided for @aiUsage.
  ///
  /// In en, this message translates to:
  /// **'AI usage this month'**
  String get aiUsage;

  /// No description provided for @house.
  ///
  /// In en, this message translates to:
  /// **'House'**
  String get house;

  /// No description provided for @settings.
  ///
  /// In en, this message translates to:
  /// **'Settings'**
  String get settings;

  /// No description provided for @members.
  ///
  /// In en, this message translates to:
  /// **'Members'**
  String get members;

  /// No description provided for @invite.
  ///
  /// In en, this message translates to:
  /// **'Invite'**
  String get invite;

  /// No description provided for @inviteCode.
  ///
  /// In en, this message translates to:
  /// **'Invite code'**
  String get inviteCode;

  /// No description provided for @shareInvite.
  ///
  /// In en, this message translates to:
  /// **'Share invite'**
  String get shareInvite;

  /// No description provided for @regenerate.
  ///
  /// In en, this message translates to:
  /// **'Generate a new code'**
  String get regenerate;

  /// No description provided for @leaveHouse.
  ///
  /// In en, this message translates to:
  /// **'Leave house'**
  String get leaveHouse;

  /// No description provided for @remove.
  ///
  /// In en, this message translates to:
  /// **'Remove'**
  String get remove;

  /// No description provided for @transfer.
  ///
  /// In en, this message translates to:
  /// **'Transfer ownership'**
  String get transfer;

  /// No description provided for @stores.
  ///
  /// In en, this message translates to:
  /// **'Stores'**
  String get stores;

  /// No description provided for @lists.
  ///
  /// In en, this message translates to:
  /// **'Lists'**
  String get lists;

  /// No description provided for @diet.
  ///
  /// In en, this message translates to:
  /// **'Dietary rules'**
  String get diet;

  /// No description provided for @household.
  ///
  /// In en, this message translates to:
  /// **'Household'**
  String get household;

  /// No description provided for @adults.
  ///
  /// In en, this message translates to:
  /// **'Adults'**
  String get adults;

  /// No description provided for @children.
  ///
  /// In en, this message translates to:
  /// **'Children'**
  String get children;

  /// No description provided for @babies.
  ///
  /// In en, this message translates to:
  /// **'Babies'**
  String get babies;

  /// No description provided for @pets.
  ///
  /// In en, this message translates to:
  /// **'Pets'**
  String get pets;

  /// No description provided for @tripBudget.
  ///
  /// In en, this message translates to:
  /// **'Default trip budget'**
  String get tripBudget;

  /// No description provided for @aiSettings.
  ///
  /// In en, this message translates to:
  /// **'AI settings'**
  String get aiSettings;

  /// No description provided for @aiKey.
  ///
  /// In en, this message translates to:
  /// **'OpenRouter key'**
  String get aiKey;

  /// No description provided for @aiKeySet.
  ///
  /// In en, this message translates to:
  /// **'Key is set'**
  String get aiKeySet;

  /// No description provided for @aiKeyMissing.
  ///
  /// In en, this message translates to:
  /// **'No AI key yet'**
  String get aiKeyMissing;

  /// No description provided for @verify.
  ///
  /// In en, this message translates to:
  /// **'Verify'**
  String get verify;

  /// No description provided for @replace.
  ///
  /// In en, this message translates to:
  /// **'Replace'**
  String get replace;

  /// No description provided for @removeKey.
  ///
  /// In en, this message translates to:
  /// **'Remove key'**
  String get removeKey;

  /// No description provided for @monthlyBudget.
  ///
  /// In en, this message translates to:
  /// **'Monthly budget'**
  String get monthlyBudget;

  /// No description provided for @photos.
  ///
  /// In en, this message translates to:
  /// **'Item photos'**
  String get photos;

  /// No description provided for @prices.
  ///
  /// In en, this message translates to:
  /// **'Price estimates'**
  String get prices;

  /// No description provided for @altHints.
  ///
  /// In en, this message translates to:
  /// **'Better-value hints'**
  String get altHints;

  /// No description provided for @autocomplete.
  ///
  /// In en, this message translates to:
  /// **'AI autocomplete'**
  String get autocomplete;

  /// No description provided for @spendByFeature.
  ///
  /// In en, this message translates to:
  /// **'Spend by feature'**
  String get spendByFeature;

  /// No description provided for @profile.
  ///
  /// In en, this message translates to:
  /// **'Profile'**
  String get profile;

  /// No description provided for @appearance.
  ///
  /// In en, this message translates to:
  /// **'Appearance'**
  String get appearance;

  /// No description provided for @theme.
  ///
  /// In en, this message translates to:
  /// **'Theme'**
  String get theme;

  /// No description provided for @system.
  ///
  /// In en, this message translates to:
  /// **'System'**
  String get system;

  /// No description provided for @light.
  ///
  /// In en, this message translates to:
  /// **'Light'**
  String get light;

  /// No description provided for @dark.
  ///
  /// In en, this message translates to:
  /// **'Dark'**
  String get dark;

  /// No description provided for @openKeyboard.
  ///
  /// In en, this message translates to:
  /// **'Open keyboard on launch'**
  String get openKeyboard;

  /// No description provided for @haptics.
  ///
  /// In en, this message translates to:
  /// **'Haptics'**
  String get haptics;

  /// No description provided for @sessions.
  ///
  /// In en, this message translates to:
  /// **'Signed-in devices'**
  String get sessions;

  /// No description provided for @changePassword.
  ///
  /// In en, this message translates to:
  /// **'Change password'**
  String get changePassword;

  /// No description provided for @exportData.
  ///
  /// In en, this message translates to:
  /// **'Export my data'**
  String get exportData;

  /// No description provided for @deleteAccount.
  ///
  /// In en, this message translates to:
  /// **'Delete account'**
  String get deleteAccount;

  /// No description provided for @privacy.
  ///
  /// In en, this message translates to:
  /// **'Privacy'**
  String get privacy;

  /// No description provided for @cancel.
  ///
  /// In en, this message translates to:
  /// **'Cancel'**
  String get cancel;

  /// No description provided for @save.
  ///
  /// In en, this message translates to:
  /// **'Save'**
  String get save;

  /// No description provided for @close.
  ///
  /// In en, this message translates to:
  /// **'Close'**
  String get close;

  /// No description provided for @ok.
  ///
  /// In en, this message translates to:
  /// **'OK'**
  String get ok;

  /// No description provided for @error.
  ///
  /// In en, this message translates to:
  /// **'Something went wrong'**
  String get error;

  /// No description provided for @offlineSyncing.
  ///
  /// In en, this message translates to:
  /// **'Syncing when online'**
  String get offlineSyncing;

  /// No description provided for @noKeyOwner.
  ///
  /// In en, this message translates to:
  /// **'Add an AI key to sort items automatically'**
  String get noKeyOwner;

  /// No description provided for @noKeyMember.
  ///
  /// In en, this message translates to:
  /// **'Ask the owner to add an AI key'**
  String get noKeyMember;

  /// No description provided for @fix.
  ///
  /// In en, this message translates to:
  /// **'Fix'**
  String get fix;

  /// No description provided for @budgetWarning.
  ///
  /// In en, this message translates to:
  /// **'80% of the AI budget used'**
  String get budgetWarning;

  /// No description provided for @aiPaused.
  ///
  /// In en, this message translates to:
  /// **'AI is paused until the budget resets'**
  String get aiPaused;

  /// No description provided for @shoppingNow.
  ///
  /// In en, this message translates to:
  /// **'{name} is shopping now'**
  String shoppingNow(String name);

  /// No description provided for @createHouse.
  ///
  /// In en, this message translates to:
  /// **'Create a house'**
  String get createHouse;

  /// No description provided for @joinHouse.
  ///
  /// In en, this message translates to:
  /// **'Join with a code'**
  String get joinHouse;

  /// No description provided for @houseName.
  ///
  /// In en, this message translates to:
  /// **'House name'**
  String get houseName;

  /// No description provided for @country.
  ///
  /// In en, this message translates to:
  /// **'Country'**
  String get country;

  /// No description provided for @city.
  ///
  /// In en, this message translates to:
  /// **'City'**
  String get city;

  /// No description provided for @language.
  ///
  /// In en, this message translates to:
  /// **'Language'**
  String get language;

  /// No description provided for @continueLabel.
  ///
  /// In en, this message translates to:
  /// **'Continue'**
  String get continueLabel;

  /// No description provided for @skipForNow.
  ///
  /// In en, this message translates to:
  /// **'Skip for now'**
  String get skipForNow;

  /// No description provided for @aiSetupTitle.
  ///
  /// In en, this message translates to:
  /// **'Let AI do the sorting'**
  String get aiSetupTitle;

  /// No description provided for @aiSetupBody.
  ///
  /// In en, this message translates to:
  /// **'Cartwise uses AI through OpenRouter. Create a key at openrouter.ai/keys, add a few dollars of credit, and paste it here. Members of your house can\'t see it.'**
  String get aiSetupBody;

  /// No description provided for @pasteKey.
  ///
  /// In en, this message translates to:
  /// **'Paste your OpenRouter key'**
  String get pasteKey;

  /// No description provided for @disclosure.
  ///
  /// In en, this message translates to:
  /// **'Item names are sent to OpenRouter and the model providers it routes to.'**
  String get disclosure;

  /// No description provided for @joinPreview.
  ///
  /// In en, this message translates to:
  /// **'Join {name}, {count} members?'**
  String joinPreview(String name, int count);

  /// No description provided for @join.
  ///
  /// In en, this message translates to:
  /// **'Join'**
  String get join;

  /// No description provided for @invalidCode.
  ///
  /// In en, this message translates to:
  /// **'That code is not valid'**
  String get invalidCode;

  /// No description provided for @welcomeExamples.
  ///
  /// In en, this message translates to:
  /// **'Try milk, 2 dozen eggs, diapers size 3'**
  String get welcomeExamples;

  /// No description provided for @search.
  ///
  /// In en, this message translates to:
  /// **'Search'**
  String get search;

  /// No description provided for @add.
  ///
  /// In en, this message translates to:
  /// **'Add'**
  String get add;

  /// No description provided for @notFoundItem.
  ///
  /// In en, this message translates to:
  /// **'Not found'**
  String get notFoundItem;

  /// No description provided for @keepShopping.
  ///
  /// In en, this message translates to:
  /// **'Keep shopping'**
  String get keepShopping;

  /// No description provided for @finishTrip.
  ///
  /// In en, this message translates to:
  /// **'Finish trip'**
  String get finishTrip;

  /// No description provided for @estimatedShort.
  ///
  /// In en, this message translates to:
  /// **'est.'**
  String get estimatedShort;

  /// No description provided for @overBudget.
  ///
  /// In en, this message translates to:
  /// **'Over budget'**
  String get overBudget;

  /// No description provided for @budgetLine.
  ///
  /// In en, this message translates to:
  /// **'Budget line'**
  String get budgetLine;

  /// No description provided for @fitToBudget.
  ///
  /// In en, this message translates to:
  /// **'Fit to budget'**
  String get fitToBudget;

  /// No description provided for @deferItems.
  ///
  /// In en, this message translates to:
  /// **'Defer {count} items (≈ {amount})'**
  String deferItems(int count, String amount);

  /// No description provided for @apply.
  ///
  /// In en, this message translates to:
  /// **'Apply'**
  String get apply;

  /// No description provided for @unpriced.
  ///
  /// In en, this message translates to:
  /// **'unpriced'**
  String get unpriced;

  /// No description provided for @per.
  ///
  /// In en, this message translates to:
  /// **'per'**
  String get per;

  /// No description provided for @illustrative.
  ///
  /// In en, this message translates to:
  /// **'illustrative'**
  String get illustrative;

  /// No description provided for @noMembers.
  ///
  /// In en, this message translates to:
  /// **'Just you so far'**
  String get noMembers;

  /// No description provided for @owner.
  ///
  /// In en, this message translates to:
  /// **'Owner'**
  String get owner;

  /// No description provided for @member.
  ///
  /// In en, this message translates to:
  /// **'Member'**
  String get member;

  /// No description provided for @joinTitle.
  ///
  /// In en, this message translates to:
  /// **'Join a house'**
  String get joinTitle;

  /// No description provided for @enterCode.
  ///
  /// In en, this message translates to:
  /// **'Enter the 8-character code'**
  String get enterCode;

  /// No description provided for @codeHint.
  ///
  /// In en, this message translates to:
  /// **'ABCD-EFGH'**
  String get codeHint;

  /// No description provided for @loading.
  ///
  /// In en, this message translates to:
  /// **'Loading…'**
  String get loading;

  /// No description provided for @retry.
  ///
  /// In en, this message translates to:
  /// **'Retry'**
  String get retry;

  /// No description provided for @failed.
  ///
  /// In en, this message translates to:
  /// **'Failed'**
  String get failed;

  /// No description provided for @pending.
  ///
  /// In en, this message translates to:
  /// **'Pending'**
  String get pending;

  /// No description provided for @voice.
  ///
  /// In en, this message translates to:
  /// **'Voice'**
  String get voice;

  /// No description provided for @listName.
  ///
  /// In en, this message translates to:
  /// **'List name'**
  String get listName;

  /// No description provided for @newList.
  ///
  /// In en, this message translates to:
  /// **'New list'**
  String get newList;

  /// No description provided for @renameList.
  ///
  /// In en, this message translates to:
  /// **'Rename list'**
  String get renameList;

  /// No description provided for @storeName.
  ///
  /// In en, this message translates to:
  /// **'Store name'**
  String get storeName;

  /// No description provided for @newStore.
  ///
  /// In en, this message translates to:
  /// **'New store'**
  String get newStore;

  /// No description provided for @reorderSections.
  ///
  /// In en, this message translates to:
  /// **'Reorder sections'**
  String get reorderSections;

  /// No description provided for @thisMonth.
  ///
  /// In en, this message translates to:
  /// **'This month'**
  String get thisMonth;

  /// No description provided for @noInsightsYet.
  ///
  /// In en, this message translates to:
  /// **'Finish a trip to see insights.'**
  String get noInsightsYet;

  /// No description provided for @selectStore.
  ///
  /// In en, this message translates to:
  /// **'Select store'**
  String get selectStore;

  /// No description provided for @shelfPrice.
  ///
  /// In en, this message translates to:
  /// **'Shelf price'**
  String get shelfPrice;

  /// No description provided for @pricePaid.
  ///
  /// In en, this message translates to:
  /// **'Price paid'**
  String get pricePaid;

  /// No description provided for @savePrice.
  ///
  /// In en, this message translates to:
  /// **'Save price'**
  String get savePrice;

  /// No description provided for @estToActual.
  ///
  /// In en, this message translates to:
  /// **'est. {est} → {actual}'**
  String estToActual(String est, String actual);

  /// No description provided for @navList.
  ///
  /// In en, this message translates to:
  /// **'List'**
  String get navList;

  /// No description provided for @navShop.
  ///
  /// In en, this message translates to:
  /// **'Shop'**
  String get navShop;

  /// No description provided for @clear.
  ///
  /// In en, this message translates to:
  /// **'Clear'**
  String get clear;

  /// No description provided for @claimLive.
  ///
  /// In en, this message translates to:
  /// **'Other shoppers see this claim live.'**
  String get claimLive;

  /// No description provided for @nobodyClaimed.
  ///
  /// In en, this message translates to:
  /// **'Nobody has claimed this section'**
  String get nobodyClaimed;

  /// No description provided for @unclaimedOpen.
  ///
  /// In en, this message translates to:
  /// **'Unclaimed sections stay open to everyone.'**
  String get unclaimedOpen;

  /// No description provided for @releaseSection.
  ///
  /// In en, this message translates to:
  /// **'Release section'**
  String get releaseSection;

  /// No description provided for @noStore.
  ///
  /// In en, this message translates to:
  /// **'No store'**
  String get noStore;

  /// No description provided for @cancelTrip.
  ///
  /// In en, this message translates to:
  /// **'Cancel trip'**
  String get cancelTrip;

  /// No description provided for @cancelTripQuestion.
  ///
  /// In en, this message translates to:
  /// **'Cancel this trip?'**
  String get cancelTripQuestion;

  /// No description provided for @cancelTripBody.
  ///
  /// In en, this message translates to:
  /// **'Checked and missing items go back to the list.'**
  String get cancelTripBody;

  /// No description provided for @mayConflictDiet.
  ///
  /// In en, this message translates to:
  /// **'May conflict with your diet rules'**
  String get mayConflictDiet;

  /// No description provided for @createListFirst.
  ///
  /// In en, this message translates to:
  /// **'Create a list first.'**
  String get createListFirst;

  /// No description provided for @addedCountTo.
  ///
  /// In en, this message translates to:
  /// **'Added {count} to {list}'**
  String addedCountTo(int count, String list);

  /// No description provided for @servingsLabel.
  ///
  /// In en, this message translates to:
  /// **'Servings'**
  String get servingsLabel;

  /// No description provided for @moreServings.
  ///
  /// In en, this message translates to:
  /// **'More servings'**
  String get moreServings;

  /// No description provided for @fewerServings.
  ///
  /// In en, this message translates to:
  /// **'Fewer servings'**
  String get fewerServings;

  /// No description provided for @emailLabel.
  ///
  /// In en, this message translates to:
  /// **'Email'**
  String get emailLabel;

  /// No description provided for @atLeast10Chars.
  ///
  /// In en, this message translates to:
  /// **'At least 10 characters'**
  String get atLeast10Chars;

  /// No description provided for @focusAddField.
  ///
  /// In en, this message translates to:
  /// **'Focus the add field when the app opens'**
  String get focusAddField;

  /// No description provided for @hapticsDesc.
  ///
  /// In en, this message translates to:
  /// **'Small vibrations when checking items'**
  String get hapticsDesc;

  /// No description provided for @thisDevice.
  ///
  /// In en, this message translates to:
  /// **'This device'**
  String get thisDevice;

  /// No description provided for @signOutQuestion.
  ///
  /// In en, this message translates to:
  /// **'Sign out of Cartwise on this device?'**
  String get signOutQuestion;

  /// No description provided for @currencyLabel.
  ///
  /// In en, this message translates to:
  /// **'Currency'**
  String get currencyLabel;

  /// No description provided for @exportAs.
  ///
  /// In en, this message translates to:
  /// **'Export as {format}'**
  String exportAs(String format);

  /// No description provided for @deleteHouseQuestion.
  ///
  /// In en, this message translates to:
  /// **'Delete {name}?'**
  String deleteHouseQuestion(String name);

  /// No description provided for @rejoinLater.
  ///
  /// In en, this message translates to:
  /// **'You can rejoin later with a new invite code.'**
  String get rejoinLater;

  /// No description provided for @aiStatusUnavailable.
  ///
  /// In en, this message translates to:
  /// **'AI status unavailable'**
  String get aiStatusUnavailable;

  /// No description provided for @creditRemaining.
  ///
  /// In en, this message translates to:
  /// **'Credit remaining'**
  String get creditRemaining;

  /// No description provided for @illustrativePictures.
  ///
  /// In en, this message translates to:
  /// **'Illustrative pictures for new items'**
  String get illustrativePictures;

  /// No description provided for @estimatedPrices.
  ///
  /// In en, this message translates to:
  /// **'Estimated shelf prices and list totals'**
  String get estimatedPrices;

  /// No description provided for @cheaperAlternative.
  ///
  /// In en, this message translates to:
  /// **'Suggest a usually cheaper comparable product'**
  String get cheaperAlternative;

  /// No description provided for @countrySuggestions.
  ///
  /// In en, this message translates to:
  /// **'Country-aware suggestions while typing'**
  String get countrySuggestions;

  /// No description provided for @noAiSpend.
  ///
  /// In en, this message translates to:
  /// **'No AI spending this month yet.'**
  String get noAiSpend;

  /// No description provided for @generateInviteCode.
  ///
  /// In en, this message translates to:
  /// **'Generate invite code'**
  String get generateInviteCode;

  /// No description provided for @copyCode.
  ///
  /// In en, this message translates to:
  /// **'Copy code'**
  String get copyCode;

  /// No description provided for @youLabel.
  ///
  /// In en, this message translates to:
  /// **'You'**
  String get youLabel;

  /// No description provided for @more.
  ///
  /// In en, this message translates to:
  /// **'More'**
  String get more;

  /// No description provided for @youOnSection.
  ///
  /// In en, this message translates to:
  /// **'You\'re on this section'**
  String get youOnSection;

  /// No description provided for @auto.
  ///
  /// In en, this message translates to:
  /// **'Auto'**
  String get auto;

  /// No description provided for @scaledByAi.
  ///
  /// In en, this message translates to:
  /// **'(scaled by the AI)'**
  String get scaledByAi;

  /// No description provided for @aiNotAvailable.
  ///
  /// In en, this message translates to:
  /// **'AI is not available'**
  String get aiNotAvailable;

  /// No description provided for @aiPausedBudget.
  ///
  /// In en, this message translates to:
  /// **'AI is paused because this month\'s budget is used up.'**
  String get aiPausedBudget;

  /// No description provided for @aiKeyRejectedOwner.
  ///
  /// In en, this message translates to:
  /// **'The AI key was rejected. Replace it in AI settings.'**
  String get aiKeyRejectedOwner;

  /// No description provided for @aiKeyRejectedMember.
  ///
  /// In en, this message translates to:
  /// **'Ask the owner to fix the AI key.'**
  String get aiKeyRejectedMember;

  /// No description provided for @aiKeyMissingMealOwner.
  ///
  /// In en, this message translates to:
  /// **'Add an OpenRouter key to plan meals with AI.'**
  String get aiKeyMissingMealOwner;

  /// No description provided for @aiKeyMissingMember.
  ///
  /// In en, this message translates to:
  /// **'Ask the owner to add an AI key.'**
  String get aiKeyMissingMember;

  /// No description provided for @mealPlanningOffline.
  ///
  /// In en, this message translates to:
  /// **'Meal planning needs a connection'**
  String get mealPlanningOffline;

  /// No description provided for @offlineAddStillWorks.
  ///
  /// In en, this message translates to:
  /// **'You can still add items to your list offline.'**
  String get offlineAddStillWorks;

  /// No description provided for @dailyLimitReached.
  ///
  /// In en, this message translates to:
  /// **'Daily limit reached'**
  String get dailyLimitReached;

  /// No description provided for @dailyLimitBody.
  ///
  /// In en, this message translates to:
  /// **'Try again tomorrow, or add the ingredients by hand.'**
  String get dailyLimitBody;

  /// No description provided for @device.
  ///
  /// In en, this message translates to:
  /// **'Device'**
  String get device;

  /// No description provided for @lastUsedOn.
  ///
  /// In en, this message translates to:
  /// **'Last used {date}'**
  String lastUsedOn(String date);

  /// No description provided for @signedIn.
  ///
  /// In en, this message translates to:
  /// **'Signed in'**
  String get signedIn;

  /// No description provided for @verified.
  ///
  /// In en, this message translates to:
  /// **'verified'**
  String get verified;

  /// No description provided for @notVerified.
  ///
  /// In en, this message translates to:
  /// **'not verified'**
  String get notVerified;

  /// No description provided for @emailVerifyNote.
  ///
  /// In en, this message translates to:
  /// **'You can use every feature without verifying your email. Verification is only needed for password reset.'**
  String get emailVerifyNote;

  /// No description provided for @syncNow.
  ///
  /// In en, this message translates to:
  /// **'Sync now'**
  String get syncNow;

  /// No description provided for @changeLocation.
  ///
  /// In en, this message translates to:
  /// **'Change location'**
  String get changeLocation;

  /// No description provided for @aiRulesNote.
  ///
  /// In en, this message translates to:
  /// **'AI uses these rules for suggestions, prices and substitutes. They never block an item.'**
  String get aiRulesNote;

  /// No description provided for @noDefaultBudget.
  ///
  /// In en, this message translates to:
  /// **'No default budget'**
  String get noDefaultBudget;

  /// No description provided for @tripBudgetHint.
  ///
  /// In en, this message translates to:
  /// **'Used when starting a shopping trip. You can still change it each trip.'**
  String get tripBudgetHint;

  /// No description provided for @tripBudgetRemoved.
  ///
  /// In en, this message translates to:
  /// **'Default trip budget removed.'**
  String get tripBudgetRemoved;

  /// No description provided for @tripBudgetSaved.
  ///
  /// In en, this message translates to:
  /// **'Default trip budget saved.'**
  String get tripBudgetSaved;

  /// No description provided for @noListsYet.
  ///
  /// In en, this message translates to:
  /// **'No lists yet. Create one to start adding items.'**
  String get noListsYet;

  /// No description provided for @noStoresYet.
  ///
  /// In en, this message translates to:
  /// **'No stores yet. Add the shop you usually visit.'**
  String get noStoresYet;

  /// No description provided for @exportCard.
  ///
  /// In en, this message translates to:
  /// **'Export'**
  String get exportCard;

  /// No description provided for @exportJsonDesc.
  ///
  /// In en, this message translates to:
  /// **'Profile, house, lists, items, trips, history and AI totals'**
  String get exportJsonDesc;

  /// No description provided for @exportCsvDesc.
  ///
  /// In en, this message translates to:
  /// **'Spreadsheet-friendly tables of items and purchases'**
  String get exportCsvDesc;

  /// No description provided for @dangerZone.
  ///
  /// In en, this message translates to:
  /// **'Danger zone'**
  String get dangerZone;

  /// No description provided for @deleteHouse.
  ///
  /// In en, this message translates to:
  /// **'Delete house'**
  String get deleteHouse;

  /// No description provided for @deleteHouseDesc.
  ///
  /// In en, this message translates to:
  /// **'Removes the house, its lists, items, history and photos for every member.'**
  String get deleteHouseDesc;

  /// No description provided for @transferFirst.
  ///
  /// In en, this message translates to:
  /// **'Transfer ownership before leaving the house.'**
  String get transferFirst;

  /// No description provided for @deleteHouseBody.
  ///
  /// In en, this message translates to:
  /// **'This permanently deletes the house, its lists, items, trips and photos for every member. This cannot be undone.'**
  String get deleteHouseBody;

  /// No description provided for @typeNameToConfirm.
  ///
  /// In en, this message translates to:
  /// **'Type {name} to confirm'**
  String typeNameToConfirm(String name);

  /// No description provided for @houseUnavailable.
  ///
  /// In en, this message translates to:
  /// **'House details are not available on this device yet.'**
  String get houseUnavailable;

  /// No description provided for @countryLabel.
  ///
  /// In en, this message translates to:
  /// **'Country'**
  String get countryLabel;

  /// No description provided for @cityLabel.
  ///
  /// In en, this message translates to:
  /// **'City'**
  String get cityLabel;

  /// No description provided for @citySearchOffline.
  ///
  /// In en, this message translates to:
  /// **'City search needs a connection.'**
  String get citySearchOffline;

  /// No description provided for @refresh.
  ///
  /// In en, this message translates to:
  /// **'Refresh'**
  String get refresh;

  /// No description provided for @aiDisclosure.
  ///
  /// In en, this message translates to:
  /// **'Item names, the house country and city, and diet or household chips are sent to OpenRouter and the model providers it routes to. Key material is encrypted at rest and is never shown again.'**
  String get aiDisclosure;

  /// No description provided for @aiManagedByOwner.
  ///
  /// In en, this message translates to:
  /// **'AI is managed by the owner'**
  String get aiManagedByOwner;

  /// No description provided for @aiOwnerOnlyBody.
  ///
  /// In en, this message translates to:
  /// **'Only the house owner can add or replace the AI key, change the budget or switch AI features. You can use every AI feature; it runs on the owner’s key.'**
  String get aiOwnerOnlyBody;

  /// No description provided for @aiStatusUnavailableShort.
  ///
  /// In en, this message translates to:
  /// **'AI status is unavailable right now.'**
  String get aiStatusUnavailableShort;

  /// No description provided for @aiKeyProblem.
  ///
  /// In en, this message translates to:
  /// **'AI key problem'**
  String get aiKeyProblem;

  /// No description provided for @aiKeyProblemBody.
  ///
  /// In en, this message translates to:
  /// **'OpenRouter rejected the house key. Replace or re-verify it, or AI pauses for everyone.'**
  String get aiKeyProblemBody;

  /// No description provided for @aiBudgetPausedBody.
  ///
  /// In en, this message translates to:
  /// **'Items still add instantly with the on-device catalog. Raise the budget or wait for next month.'**
  String get aiBudgetPausedBody;

  /// No description provided for @aiNoKeyBody.
  ///
  /// In en, this message translates to:
  /// **'Paste an OpenRouter key below. Until then, Cartwise works as a plain shopping list.'**
  String get aiNoKeyBody;

  /// No description provided for @aiNearlyUsed.
  ///
  /// In en, this message translates to:
  /// **'AI budget nearly used'**
  String get aiNearlyUsed;

  /// No description provided for @aiNearlyUsedBody.
  ///
  /// In en, this message translates to:
  /// **'Photos, better-value hints and AI autocomplete are paused. Item sorting and prices continue.'**
  String get aiNearlyUsedBody;

  /// No description provided for @aiLimitsBody.
  ///
  /// In en, this message translates to:
  /// **'AI still works. At 90 % photos, hints and autocomplete pause; at 100 % all paid AI pauses.'**
  String get aiLimitsBody;

  /// No description provided for @aiIsOn.
  ///
  /// In en, this message translates to:
  /// **'AI is on'**
  String get aiIsOn;

  /// No description provided for @aiIsOnBody.
  ///
  /// In en, this message translates to:
  /// **'Items are sorted, priced and photographed automatically within the monthly budget.'**
  String get aiIsOnBody;

  /// No description provided for @offlineKeyRefresh.
  ///
  /// In en, this message translates to:
  /// **'You are offline. Key status and spend refresh when you reconnect.'**
  String get offlineKeyRefresh;

  /// No description provided for @notReportedByOpenRouter.
  ///
  /// In en, this message translates to:
  /// **'Not reported by OpenRouter'**
  String get notReportedByOpenRouter;

  /// No description provided for @keyLow.
  ///
  /// In en, this message translates to:
  /// **'Key credit is low ({credit}). Add credit on OpenRouter to keep AI working.'**
  String keyLow(String credit);

  /// No description provided for @pasteReplacementKey.
  ///
  /// In en, this message translates to:
  /// **'Paste the replacement key'**
  String get pasteReplacementKey;

  /// No description provided for @keyStoredNote.
  ///
  /// In en, this message translates to:
  /// **'Cartwise stores the key encrypted and never returns it in any response or log.'**
  String get keyStoredNote;

  /// No description provided for @openRouterHelp.
  ///
  /// In en, this message translates to:
  /// **'Create a key at openrouter.ai/keys and add credit there. Management and provisioning keys are rejected.'**
  String get openRouterHelp;

  /// No description provided for @pauseAtCap.
  ///
  /// In en, this message translates to:
  /// **'When the cap is reached, all paid AI pauses until next month.'**
  String get pauseAtCap;

  /// No description provided for @featuresOffNote.
  ///
  /// In en, this message translates to:
  /// **'Turning off a feature stops its spend immediately. Budget limits still apply.'**
  String get featuresOffNote;

  /// No description provided for @feature.
  ///
  /// In en, this message translates to:
  /// **'Feature'**
  String get feature;

  /// No description provided for @calls.
  ///
  /// In en, this message translates to:
  /// **'Calls'**
  String get calls;

  /// No description provided for @cost.
  ///
  /// In en, this message translates to:
  /// **'Cost'**
  String get cost;

  /// No description provided for @ownerLeaveNote.
  ///
  /// In en, this message translates to:
  /// **'You are the owner. Make another member the owner from their menu before leaving the house.'**
  String get ownerLeaveNote;

  /// No description provided for @inviteCodeBody.
  ///
  /// In en, this message translates to:
  /// **'Create a code, then share it with the people in your household. Codes expire after 7 days and work up to 10 times.'**
  String get inviteCodeBody;

  /// No description provided for @expiresOn.
  ///
  /// In en, this message translates to:
  /// **'Expires {date}'**
  String expiresOn(String date);

  /// No description provided for @codeAnyone.
  ///
  /// In en, this message translates to:
  /// **'Anyone with this code can join the house.'**
  String get codeAnyone;

  /// No description provided for @pharmacistNote.
  ///
  /// In en, this message translates to:
  /// **'Ask a pharmacist or check the package — we do not suggest different formula or medicine.'**
  String get pharmacistNote;

  /// No description provided for @less.
  ///
  /// In en, this message translates to:
  /// **'Less'**
  String get less;

  /// No description provided for @dietHalal.
  ///
  /// In en, this message translates to:
  /// **'Halal'**
  String get dietHalal;

  /// No description provided for @dietKosher.
  ///
  /// In en, this message translates to:
  /// **'Kosher'**
  String get dietKosher;

  /// No description provided for @dietVegetarian.
  ///
  /// In en, this message translates to:
  /// **'Vegetarian'**
  String get dietVegetarian;

  /// No description provided for @dietVegan.
  ///
  /// In en, this message translates to:
  /// **'Vegan'**
  String get dietVegan;

  /// No description provided for @dietGlutenFree.
  ///
  /// In en, this message translates to:
  /// **'Gluten free'**
  String get dietGlutenFree;

  /// No description provided for @dietLactoseFree.
  ///
  /// In en, this message translates to:
  /// **'Lactose free'**
  String get dietLactoseFree;

  /// No description provided for @dietNutFree.
  ///
  /// In en, this message translates to:
  /// **'Nut free'**
  String get dietNutFree;

  /// No description provided for @nothingMissing.
  ///
  /// In en, this message translates to:
  /// **'Nothing missing — every item was found.'**
  String get nothingMissing;

  /// No description provided for @restoreToList.
  ///
  /// In en, this message translates to:
  /// **'Restore to list'**
  String get restoreToList;

  /// No description provided for @enterValidAmount.
  ///
  /// In en, this message translates to:
  /// **'Enter a valid amount'**
  String get enterValidAmount;

  /// No description provided for @everythingFitsBudget.
  ///
  /// In en, this message translates to:
  /// **'Everything already fits the budget.'**
  String get everythingFitsBudget;

  /// No description provided for @nothingToDefer.
  ///
  /// In en, this message translates to:
  /// **'There is nothing left to defer.'**
  String get nothingToDefer;

  /// No description provided for @deferredNextTrip.
  ///
  /// In en, this message translates to:
  /// **'Deferred items stay on your list for the next trip.'**
  String get deferredNextTrip;

  /// No description provided for @essentialsOverBudget.
  ///
  /// In en, this message translates to:
  /// **'Even your essentials are ≈ '**
  String get essentialsOverBudget;

  /// No description provided for @perSection.
  ///
  /// In en, this message translates to:
  /// **'Per section'**
  String get perSection;

  /// No description provided for @substitutesOffline.
  ///
  /// In en, this message translates to:
  /// **'Substitutes need a connection. Try again when you are online.'**
  String get substitutesOffline;

  /// No description provided for @noSubstitutes.
  ///
  /// In en, this message translates to:
  /// **'No substitutes suggested for this item.'**
  String get noSubstitutes;

  /// No description provided for @noItemsLeft.
  ///
  /// In en, this message translates to:
  /// **'No items left to shop'**
  String get noItemsLeft;

  /// No description provided for @missingTrayHint.
  ///
  /// In en, this message translates to:
  /// **'Anything you could not find is in the Missing tray.'**
  String get missingTrayHint;

  /// No description provided for @sectionDone.
  ///
  /// In en, this message translates to:
  /// **'Everything in this section is done.'**
  String get sectionDone;

  /// No description provided for @noListsTitle.
  ///
  /// In en, this message translates to:
  /// **'Your house has no lists yet'**
  String get noListsTitle;

  /// No description provided for @createListBeforeTrip.
  ///
  /// In en, this message translates to:
  /// **'Create a list first, then come back to start a shopping trip.'**
  String get createListBeforeTrip;

  /// No description provided for @essentialsOverBudgetAmount.
  ///
  /// In en, this message translates to:
  /// **'Even your essentials are ≈ {amount} over the budget.'**
  String essentialsOverBudgetAmount(String amount);

  /// No description provided for @startItemsSummary.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1 {1 item} other {{count} items}} · {total} estimated'**
  String startItemsSummary(int count, String total);

  /// No description provided for @continueWithGoogle.
  ///
  /// In en, this message translates to:
  /// **'Continue with Google'**
  String get continueWithGoogle;

  /// No description provided for @googleOnlyNote.
  ///
  /// In en, this message translates to:
  /// **'Use your Google account to sign in or create your Cartwise account.'**
  String get googleOnlyNote;

  /// No description provided for @waitingForGoogle.
  ///
  /// In en, this message translates to:
  /// **'Waiting for Google sign-in…'**
  String get waitingForGoogle;

  /// No description provided for @googleWindowHint.
  ///
  /// In en, this message translates to:
  /// **'Complete sign-in in the browser window. This screen updates automatically.'**
  String get googleWindowHint;

  /// No description provided for @googleSignInFailed.
  ///
  /// In en, this message translates to:
  /// **'Google sign-in could not be completed. Try again.'**
  String get googleSignInFailed;

  /// No description provided for @googleSignInTimeout.
  ///
  /// In en, this message translates to:
  /// **'Google sign-in timed out. Try again.'**
  String get googleSignInTimeout;

  /// No description provided for @googleNotConfigured.
  ///
  /// In en, this message translates to:
  /// **'Google sign-in is not configured on this deployment yet.'**
  String get googleNotConfigured;

  /// No description provided for @googlePrivacyNote.
  ///
  /// In en, this message translates to:
  /// **'Cartwise receives your Google name and email address. No password is created or stored.'**
  String get googlePrivacyNote;

  /// No description provided for @googleAccount.
  ///
  /// In en, this message translates to:
  /// **'Google account'**
  String get googleAccount;

  /// No description provided for @googleAccountNote.
  ///
  /// In en, this message translates to:
  /// **'Sign-in and account recovery are managed by Google. Cartwise never stores a password.'**
  String get googleAccountNote;

  /// No description provided for @scanReceipt.
  ///
  /// In en, this message translates to:
  /// **'Scan receipt'**
  String get scanReceipt;

  /// No description provided for @scanReceiptBody.
  ///
  /// In en, this message translates to:
  /// **'Photograph a paper receipt. Cartwise reads the products and prices, updates your price history, and shows any changes.'**
  String get scanReceiptBody;

  /// No description provided for @fromCamera.
  ///
  /// In en, this message translates to:
  /// **'Camera'**
  String get fromCamera;

  /// No description provided for @fromGallery.
  ///
  /// In en, this message translates to:
  /// **'Photo library'**
  String get fromGallery;

  /// No description provided for @receiptScanned.
  ///
  /// In en, this message translates to:
  /// **'Receipt scanned'**
  String get receiptScanned;

  /// No description provided for @receiptTotal.
  ///
  /// In en, this message translates to:
  /// **'Receipt total'**
  String get receiptTotal;

  /// No description provided for @priceChanges.
  ///
  /// In en, this message translates to:
  /// **'Price changes'**
  String get priceChanges;

  /// No description provided for @noPriceChanges.
  ///
  /// In en, this message translates to:
  /// **'No significant price changes found.'**
  String get noPriceChanges;

  /// No description provided for @receiptNoItems.
  ///
  /// In en, this message translates to:
  /// **'No product lines found on that receipt.'**
  String get receiptNoItems;

  /// No description provided for @storeDetected.
  ///
  /// In en, this message translates to:
  /// **'Store'**
  String get storeDetected;

  /// No description provided for @cookFromFridge.
  ///
  /// In en, this message translates to:
  /// **'Cook from my fridge'**
  String get cookFromFridge;

  /// No description provided for @fridgeBody.
  ///
  /// In en, this message translates to:
  /// **'Take up to three photos of your fridge or pantry. AI will suggest meals you can make now, ranked by time and difficulty.'**
  String get fridgeBody;

  /// No description provided for @timeMinutes.
  ///
  /// In en, this message translates to:
  /// **'{count} min'**
  String timeMinutes(num count);

  /// No description provided for @difficulty.
  ///
  /// In en, this message translates to:
  /// **'Difficulty'**
  String get difficulty;

  /// No description provided for @easy.
  ///
  /// In en, this message translates to:
  /// **'Easy'**
  String get easy;

  /// No description provided for @medium.
  ///
  /// In en, this message translates to:
  /// **'Medium'**
  String get medium;

  /// No description provided for @hard.
  ///
  /// In en, this message translates to:
  /// **'Hard'**
  String get hard;

  /// No description provided for @ingredientsYouHave.
  ///
  /// In en, this message translates to:
  /// **'You have'**
  String get ingredientsYouHave;

  /// No description provided for @ingredientsMissing.
  ///
  /// In en, this message translates to:
  /// **'Missing'**
  String get ingredientsMissing;

  /// No description provided for @addMissingToList.
  ///
  /// In en, this message translates to:
  /// **'Add missing items'**
  String get addMissingToList;

  /// No description provided for @selectPhotos.
  ///
  /// In en, this message translates to:
  /// **'Select photos'**
  String get selectPhotos;

  /// No description provided for @goodMorning.
  ///
  /// In en, this message translates to:
  /// **'Good morning'**
  String get goodMorning;

  /// No description provided for @goodAfternoon.
  ///
  /// In en, this message translates to:
  /// **'Good afternoon'**
  String get goodAfternoon;

  /// No description provided for @goodEvening.
  ///
  /// In en, this message translates to:
  /// **'Good evening'**
  String get goodEvening;

  /// No description provided for @aiSorted.
  ///
  /// In en, this message translates to:
  /// **'AI-sorted'**
  String get aiSorted;

  /// No description provided for @yourListIsClear.
  ///
  /// In en, this message translates to:
  /// **'Your list is clear'**
  String get yourListIsClear;

  /// No description provided for @yourListIsClearBody.
  ///
  /// In en, this message translates to:
  /// **'Add what you need and AI will find the right aisle, a local price and a photo.'**
  String get yourListIsClearBody;

  /// No description provided for @addFirstItem.
  ///
  /// In en, this message translates to:
  /// **'Add your first item'**
  String get addFirstItem;

  /// No description provided for @readyToShop.
  ///
  /// In en, this message translates to:
  /// **'Ready to shop'**
  String get readyToShop;

  /// No description provided for @quickAdd.
  ///
  /// In en, this message translates to:
  /// **'Quick add'**
  String get quickAdd;

  /// No description provided for @smartSuggestions.
  ///
  /// In en, this message translates to:
  /// **'Smart suggestions'**
  String get smartSuggestions;

  /// No description provided for @fromYourHistory.
  ///
  /// In en, this message translates to:
  /// **'From your history'**
  String get fromYourHistory;

  /// No description provided for @yourKitchenInSync.
  ///
  /// In en, this message translates to:
  /// **'Your kitchen, in sync'**
  String get yourKitchenInSync;

  /// No description provided for @itemsReady.
  ///
  /// In en, this message translates to:
  /// **'ready to shop'**
  String get itemsReady;

  /// No description provided for @yourList.
  ///
  /// In en, this message translates to:
  /// **'Your list'**
  String get yourList;

  /// No description provided for @priceHistory.
  ///
  /// In en, this message translates to:
  /// **'Price history'**
  String get priceHistory;

  /// No description provided for @priceHistoryBody.
  ///
  /// In en, this message translates to:
  /// **'Scrub through what you paid'**
  String get priceHistoryBody;

  /// No description provided for @latestPurchase.
  ///
  /// In en, this message translates to:
  /// **'Latest purchase'**
  String get latestPurchase;

  /// No description provided for @noPriceHistory.
  ///
  /// In en, this message translates to:
  /// **'Scan a receipt to start building price history.'**
  String get noPriceHistory;

  /// No description provided for @insightsEmptyBody.
  ///
  /// In en, this message translates to:
  /// **'Finish a trip or scan a receipt to see where your money goes.'**
  String get insightsEmptyBody;

  /// No description provided for @itemsCount.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =0{No items} =1{1 item} other{{count} items}}'**
  String itemsCount(num count);

  /// No description provided for @readyItems.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =0{No items ready} =1{1 item ready to shop} other{{count} items ready to shop}}'**
  String readyItems(num count);

  /// No description provided for @addItemCount.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =0{Add items} =1{Add 1 item} other{Add {count} items}}'**
  String addItemCount(num count);

  /// No description provided for @tripsTab.
  ///
  /// In en, this message translates to:
  /// **'Trips'**
  String get tripsTab;

  /// No description provided for @itemsTab.
  ///
  /// In en, this message translates to:
  /// **'Items'**
  String get itemsTab;

  /// No description provided for @couldNotRefresh.
  ///
  /// In en, this message translates to:
  /// **'Couldn\'t refresh — showing saved data.'**
  String get couldNotRefresh;

  /// No description provided for @couldNotLoadInsights.
  ///
  /// In en, this message translates to:
  /// **'Couldn\'t load insights'**
  String get couldNotLoadInsights;

  /// No description provided for @connectionRetry.
  ///
  /// In en, this message translates to:
  /// **'Check your connection and try again.'**
  String get connectionRetry;

  /// No description provided for @estimateAccuracyHint.
  ///
  /// In en, this message translates to:
  /// **'Finish a trip with shelf prices to see how close estimates were.'**
  String get estimateAccuracyHint;

  /// No description provided for @aiUsageConnection.
  ///
  /// In en, this message translates to:
  /// **'AI usage is only available with a connection.'**
  String get aiUsageConnection;

  /// No description provided for @noAiUse.
  ///
  /// In en, this message translates to:
  /// **'No AI use this month.'**
  String get noAiUse;

  /// No description provided for @finishedLabel.
  ///
  /// In en, this message translates to:
  /// **'Finished'**
  String get finishedLabel;

  /// No description provided for @estimateError.
  ///
  /// In en, this message translates to:
  /// **'Estimate error'**
  String get estimateError;

  /// No description provided for @bySection.
  ///
  /// In en, this message translates to:
  /// **'By section'**
  String get bySection;

  /// No description provided for @noTripItemDetails.
  ///
  /// In en, this message translates to:
  /// **'No saved item details for this trip.'**
  String get noTripItemDetails;

  /// No description provided for @liveLabel.
  ///
  /// In en, this message translates to:
  /// **'LIVE'**
  String get liveLabel;

  /// No description provided for @aiFeatureEnrichment.
  ///
  /// In en, this message translates to:
  /// **'Item enrichment'**
  String get aiFeatureEnrichment;

  /// No description provided for @aiFeaturePrices.
  ///
  /// In en, this message translates to:
  /// **'Price estimates'**
  String get aiFeaturePrices;

  /// No description provided for @aiFeatureDecisions.
  ///
  /// In en, this message translates to:
  /// **'Decisions'**
  String get aiFeatureDecisions;

  /// No description provided for @aiFeatureAutocomplete.
  ///
  /// In en, this message translates to:
  /// **'Autocomplete'**
  String get aiFeatureAutocomplete;

  /// No description provided for @aiFeaturePhotos.
  ///
  /// In en, this message translates to:
  /// **'Item photos'**
  String get aiFeaturePhotos;

  /// No description provided for @aiFeatureMeals.
  ///
  /// In en, this message translates to:
  /// **'Meal plans'**
  String get aiFeatureMeals;

  /// No description provided for @aiFeatureSubstitutes.
  ///
  /// In en, this message translates to:
  /// **'Substitutes'**
  String get aiFeatureSubstitutes;

  /// No description provided for @aiFeatureAssistant.
  ///
  /// In en, this message translates to:
  /// **'Assistant'**
  String get aiFeatureAssistant;

  /// No description provided for @aiFeatureReceipts.
  ///
  /// In en, this message translates to:
  /// **'Receipt scans'**
  String get aiFeatureReceipts;

  /// No description provided for @aiFeatureFridge.
  ///
  /// In en, this message translates to:
  /// **'Fridge meals'**
  String get aiFeatureFridge;

  /// No description provided for @aiFeaturePhotoAdd.
  ///
  /// In en, this message translates to:
  /// **'Photo add'**
  String get aiFeaturePhotoAdd;

  /// No description provided for @aiFeatureLivePrice.
  ///
  /// In en, this message translates to:
  /// **'Live price check'**
  String get aiFeatureLivePrice;

  /// No description provided for @aiFeatureOther.
  ///
  /// In en, this message translates to:
  /// **'Other'**
  String get aiFeatureOther;

  /// No description provided for @shoppingMissingNote.
  ///
  /// In en, this message translates to:
  /// **'Missing items are carried to your next trip unless you turn that off when finishing.'**
  String get shoppingMissingNote;

  /// No description provided for @serves.
  ///
  /// In en, this message translates to:
  /// **'Serves {count}'**
  String serves(num count);

  /// No description provided for @ingredientsCount.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 ingredient} other{{count} ingredients}}'**
  String ingredientsCount(num count);

  /// No description provided for @adding.
  ///
  /// In en, this message translates to:
  /// **'Adding…'**
  String get adding;

  /// No description provided for @createListFirstIngredients.
  ///
  /// In en, this message translates to:
  /// **'Create a list first to add ingredients.'**
  String get createListFirstIngredients;

  /// No description provided for @signedOutLabel.
  ///
  /// In en, this message translates to:
  /// **'You are signed out.'**
  String get signedOutLabel;

  /// No description provided for @profileUpdated.
  ///
  /// In en, this message translates to:
  /// **'Profile updated.'**
  String get profileUpdated;

  /// No description provided for @languageSaved.
  ///
  /// In en, this message translates to:
  /// **'Language preference saved.'**
  String get languageSaved;

  /// No description provided for @noActiveSessions.
  ///
  /// In en, this message translates to:
  /// **'No active sessions.'**
  String get noActiveSessions;

  /// No description provided for @sessionsLoadFailed.
  ///
  /// In en, this message translates to:
  /// **'Sessions could not be loaded.'**
  String get sessionsLoadFailed;

  /// No description provided for @sessionsNeedConnection.
  ///
  /// In en, this message translates to:
  /// **'Sessions need a connection to refresh.'**
  String get sessionsNeedConnection;

  /// No description provided for @deviceSignInAgain.
  ///
  /// In en, this message translates to:
  /// **'That device will need to sign in again.'**
  String get deviceSignInAgain;

  /// No description provided for @sessionSignedOut.
  ///
  /// In en, this message translates to:
  /// **'Session signed out.'**
  String get sessionSignedOut;

  /// No description provided for @exportJsonDescription.
  ///
  /// In en, this message translates to:
  /// **'Download your profile, houses, items, trips and history as JSON'**
  String get exportJsonDescription;

  /// No description provided for @shareLabel.
  ///
  /// In en, this message translates to:
  /// **'Share'**
  String get shareLabel;

  /// No description provided for @exportEmpty.
  ///
  /// In en, this message translates to:
  /// **'The export came back empty. Try again.'**
  String get exportEmpty;

  /// No description provided for @deleteAccountDescription.
  ///
  /// In en, this message translates to:
  /// **'Deletes your account and removes you from every house. Owned houses must be transferred or emptied first.'**
  String get deleteAccountDescription;

  /// No description provided for @deleteAccountOwnedHouse.
  ///
  /// In en, this message translates to:
  /// **'If you own a house with other members, transfer ownership first.'**
  String get deleteAccountOwnedHouse;

  /// No description provided for @typeDeleteToConfirm.
  ///
  /// In en, this message translates to:
  /// **'Type DELETE to confirm'**
  String get typeDeleteToConfirm;

  /// No description provided for @accountDeleted.
  ///
  /// In en, this message translates to:
  /// **'Your account has been deleted.'**
  String get accountDeleted;

  /// No description provided for @privacyLinkCopied.
  ///
  /// In en, this message translates to:
  /// **'Privacy policy link copied.'**
  String get privacyLinkCopied;

  /// No description provided for @privacyEmailSubject.
  ///
  /// In en, this message translates to:
  /// **'Cartwise privacy policy'**
  String get privacyEmailSubject;

  /// No description provided for @myCartwiseDataSubject.
  ///
  /// In en, this message translates to:
  /// **'My Cartwise data'**
  String get myCartwiseDataSubject;

  /// No description provided for @houseNameUpdated.
  ///
  /// In en, this message translates to:
  /// **'House name updated.'**
  String get houseNameUpdated;

  /// No description provided for @languageUpdated.
  ///
  /// In en, this message translates to:
  /// **'Language updated.'**
  String get languageUpdated;

  /// No description provided for @listCreated.
  ///
  /// In en, this message translates to:
  /// **'List created.'**
  String get listCreated;

  /// No description provided for @listRenamed.
  ///
  /// In en, this message translates to:
  /// **'List renamed.'**
  String get listRenamed;

  /// No description provided for @keepOneList.
  ///
  /// In en, this message translates to:
  /// **'Keep at least one list in the house.'**
  String get keepOneList;

  /// No description provided for @deleteListQuestion.
  ///
  /// In en, this message translates to:
  /// **'Delete “{name}”?'**
  String deleteListQuestion(String name);

  /// No description provided for @deleteListMessage.
  ///
  /// In en, this message translates to:
  /// **'The list and its checked items will be removed.'**
  String get deleteListMessage;

  /// No description provided for @listDeleted.
  ///
  /// In en, this message translates to:
  /// **'List deleted.'**
  String get listDeleted;

  /// No description provided for @storeAdded.
  ///
  /// In en, this message translates to:
  /// **'Store added.'**
  String get storeAdded;

  /// No description provided for @storeRenamed.
  ///
  /// In en, this message translates to:
  /// **'Store renamed.'**
  String get storeRenamed;

  /// No description provided for @deleteStoreQuestion.
  ///
  /// In en, this message translates to:
  /// **'Delete {name}?'**
  String deleteStoreQuestion(String name);

  /// No description provided for @deleteStoreMessage.
  ///
  /// In en, this message translates to:
  /// **'Items stay on your lists. Trips already recorded keep their history.'**
  String get deleteStoreMessage;

  /// No description provided for @storeDeleted.
  ///
  /// In en, this message translates to:
  /// **'Store deleted.'**
  String get storeDeleted;

  /// No description provided for @sectionOrderSaved.
  ///
  /// In en, this message translates to:
  /// **'Section order saved.'**
  String get sectionOrderSaved;

  /// No description provided for @budgetAmountLabel.
  ///
  /// In en, this message translates to:
  /// **'Amount in {currency} (leave empty for none)'**
  String budgetAmountLabel(String currency);

  /// No description provided for @newInviteCodeCreated.
  ///
  /// In en, this message translates to:
  /// **'New invite code created.'**
  String get newInviteCodeCreated;

  /// No description provided for @regenerateWarning.
  ///
  /// In en, this message translates to:
  /// **'The current code stops working immediately. Share the new one instead.'**
  String get regenerateWarning;

  /// No description provided for @removeMemberQuestion.
  ///
  /// In en, this message translates to:
  /// **'Remove {name}?'**
  String removeMemberQuestion(String name);

  /// No description provided for @removeMemberMessage.
  ///
  /// In en, this message translates to:
  /// **'They lose access to the house immediately. Their own account and data stay intact.'**
  String get removeMemberMessage;

  /// No description provided for @transferOwnerQuestion.
  ///
  /// In en, this message translates to:
  /// **'Make {name} the owner?'**
  String transferOwnerQuestion(String name);

  /// No description provided for @transferOwnerMessage.
  ///
  /// In en, this message translates to:
  /// **'You will become a regular member and lose owner-only controls. This can be reversed only by the new owner.'**
  String get transferOwnerMessage;

  /// No description provided for @leaveHouseQuestion.
  ///
  /// In en, this message translates to:
  /// **'Leave this house?'**
  String get leaveHouseQuestion;

  /// No description provided for @leaveHouseMessage.
  ///
  /// In en, this message translates to:
  /// **'Your own account stays active.'**
  String get leaveHouseMessage;

  /// No description provided for @chooseNameCountryCity.
  ///
  /// In en, this message translates to:
  /// **'Choose a name, country and city'**
  String get chooseNameCountryCity;

  /// No description provided for @raisedByUsage.
  ///
  /// In en, this message translates to:
  /// **'raised by your usage'**
  String get raisedByUsage;

  /// No description provided for @keyVerifiedSaved.
  ///
  /// In en, this message translates to:
  /// **'Key verified and saved.'**
  String get keyVerifiedSaved;

  /// No description provided for @pasteKeyFirst.
  ///
  /// In en, this message translates to:
  /// **'Paste an OpenRouter API key first.'**
  String get pasteKeyFirst;

  /// No description provided for @removeKeyQuestion.
  ///
  /// In en, this message translates to:
  /// **'Remove the OpenRouter key?'**
  String get removeKeyQuestion;

  /// No description provided for @removeKeyMessage.
  ///
  /// In en, this message translates to:
  /// **'AI screens and features stop working for everyone in the house until a new key is added.'**
  String get removeKeyMessage;

  /// No description provided for @aiKeyRemoved.
  ///
  /// In en, this message translates to:
  /// **'AI key removed.'**
  String get aiKeyRemoved;

  /// No description provided for @spendKeyNeedConnection.
  ///
  /// In en, this message translates to:
  /// **'Spend and key details need a connection.'**
  String get spendKeyNeedConnection;

  /// No description provided for @setExactAmount.
  ///
  /// In en, this message translates to:
  /// **'Set exact amount'**
  String get setExactAmount;

  /// No description provided for @signOutDeviceQuestion.
  ///
  /// In en, this message translates to:
  /// **'Sign out {device}?'**
  String signOutDeviceQuestion(String device);

  /// No description provided for @thisSession.
  ///
  /// In en, this message translates to:
  /// **'this session'**
  String get thisSession;

  /// No description provided for @signedOutOnDevice.
  ///
  /// In en, this message translates to:
  /// **'Signed out on this device.'**
  String get signedOutOnDevice;

  /// No description provided for @profileOffline.
  ///
  /// In en, this message translates to:
  /// **'Changing your profile needs a connection.'**
  String get profileOffline;

  /// No description provided for @languageOffline.
  ///
  /// In en, this message translates to:
  /// **'Changing language needs a connection.'**
  String get languageOffline;

  /// No description provided for @exportOffline.
  ///
  /// In en, this message translates to:
  /// **'Exporting your data needs a connection.'**
  String get exportOffline;

  /// No description provided for @signOutOffline.
  ///
  /// In en, this message translates to:
  /// **'Signing out a session needs a connection.'**
  String get signOutOffline;

  /// No description provided for @privacyShareText.
  ///
  /// In en, this message translates to:
  /// **'Cartwise privacy policy: {url}'**
  String privacyShareText(String url);

  /// No description provided for @maxLists.
  ///
  /// In en, this message translates to:
  /// **'A house can have at most 20 lists.'**
  String get maxLists;

  /// No description provided for @maxStores.
  ///
  /// In en, this message translates to:
  /// **'A house can have at most 10 stores.'**
  String get maxStores;

  /// No description provided for @enterValidAmountExample.
  ///
  /// In en, this message translates to:
  /// **'Enter a valid amount, for example 75.'**
  String get enterValidAmountExample;

  /// No description provided for @leaveOffline.
  ///
  /// In en, this message translates to:
  /// **'Leaving a house needs a connection.'**
  String get leaveOffline;

  /// No description provided for @keyVerifiedSavedLast4.
  ///
  /// In en, this message translates to:
  /// **'Key verified and saved (•••• {last4}).'**
  String keyVerifiedSavedLast4(String last4);

  /// No description provided for @leaveHouseBody.
  ///
  /// In en, this message translates to:
  /// **'Leave {name}? You keep your account and can rejoin with a new code.'**
  String leaveHouseBody(String name);

  /// No description provided for @inviteOffline.
  ///
  /// In en, this message translates to:
  /// **'Creating an invite needs a connection.'**
  String get inviteOffline;

  /// No description provided for @removeMemberOffline.
  ///
  /// In en, this message translates to:
  /// **'Removing a member needs a connection.'**
  String get removeMemberOffline;

  /// No description provided for @transferOffline.
  ///
  /// In en, this message translates to:
  /// **'Transferring ownership needs a connection.'**
  String get transferOffline;

  /// No description provided for @inviteCopied.
  ///
  /// In en, this message translates to:
  /// **'Invite code {code} copied.'**
  String inviteCopied(String code);

  /// No description provided for @inviteShareText.
  ///
  /// In en, this message translates to:
  /// **'Join {name} on Cartwise: {link}'**
  String inviteShareText(String name, String link);

  /// No description provided for @inviteShareSubject.
  ///
  /// In en, this message translates to:
  /// **'Join {name} on Cartwise'**
  String inviteShareSubject(String name);

  /// No description provided for @usdPerMonth.
  ///
  /// In en, this message translates to:
  /// **'USD per month (0–50)'**
  String get usdPerMonth;

  /// No description provided for @enterBudgetRange.
  ///
  /// In en, this message translates to:
  /// **'Enter a budget between 0 and 50.'**
  String get enterBudgetRange;

  /// No description provided for @monthlyBudgetSet.
  ///
  /// In en, this message translates to:
  /// **'Monthly AI budget set to {amount}.'**
  String monthlyBudgetSet(String amount);

  /// No description provided for @memberRemoved.
  ///
  /// In en, this message translates to:
  /// **'{name} removed.'**
  String memberRemoved(String name);

  /// No description provided for @memberNowOwner.
  ///
  /// In en, this message translates to:
  /// **'{name} is now the owner.'**
  String memberNowOwner(String name);

  /// No description provided for @stayOnList.
  ///
  /// In en, this message translates to:
  /// **'they stay on your list'**
  String get stayOnList;

  /// No description provided for @cheaper.
  ///
  /// In en, this message translates to:
  /// **'cheaper'**
  String get cheaper;

  /// No description provided for @pricier.
  ///
  /// In en, this message translates to:
  /// **'pricier'**
  String get pricier;

  /// No description provided for @similar.
  ///
  /// In en, this message translates to:
  /// **'similar'**
  String get similar;

  /// No description provided for @tagline.
  ///
  /// In en, this message translates to:
  /// **'shopping, sorted.'**
  String get tagline;

  /// No description provided for @mealExample1.
  ///
  /// In en, this message translates to:
  /// **'lasagna for 6'**
  String get mealExample1;

  /// No description provided for @mealExample2.
  ///
  /// In en, this message translates to:
  /// **'kid\'s birthday snacks for 15'**
  String get mealExample2;

  /// No description provided for @mealExample3.
  ///
  /// In en, this message translates to:
  /// **'chicken soup'**
  String get mealExample3;

  /// No description provided for @exampleMilk.
  ///
  /// In en, this message translates to:
  /// **'milk'**
  String get exampleMilk;

  /// No description provided for @exampleEggs.
  ///
  /// In en, this message translates to:
  /// **'2 dozen eggs'**
  String get exampleEggs;

  /// No description provided for @exampleDiapers.
  ///
  /// In en, this message translates to:
  /// **'diapers size 3'**
  String get exampleDiapers;

  /// No description provided for @notChecked.
  ///
  /// In en, this message translates to:
  /// **'not checked'**
  String get notChecked;

  /// No description provided for @checkedLabel.
  ///
  /// In en, this message translates to:
  /// **'checked'**
  String get checkedLabel;

  /// No description provided for @itemAdded.
  ///
  /// In en, this message translates to:
  /// **'{name} added'**
  String itemAdded(String name);

  /// No description provided for @itemsAdded.
  ///
  /// In en, this message translates to:
  /// **'{count} items added: {names}'**
  String itemsAdded(num count, String names);

  /// No description provided for @addedToList.
  ///
  /// In en, this message translates to:
  /// **'{name} added to the list'**
  String addedToList(String name);

  /// No description provided for @forItem.
  ///
  /// In en, this message translates to:
  /// **'for {name}'**
  String forItem(String name);

  /// No description provided for @mealHint.
  ///
  /// In en, this message translates to:
  /// **'lasagna for 6, chicken soup…'**
  String get mealHint;

  /// No description provided for @listHasOpenItems.
  ///
  /// In en, this message translates to:
  /// **'This list still has {count} open items. Move or delete them first.'**
  String listHasOpenItems(num count);

  /// No description provided for @managementKeyError.
  ///
  /// In en, this message translates to:
  /// **'That is a management or provisioning key. OpenRouter only allows a normal API key here. Create one at openrouter.ai/keys.'**
  String get managementKeyError;

  /// No description provided for @verifyKeyOffline.
  ///
  /// In en, this message translates to:
  /// **'Verifying a key needs a connection.'**
  String get verifyKeyOffline;

  /// No description provided for @aiFeatureDecisionsJev.
  ///
  /// In en, this message translates to:
  /// **'Decisions (Jev)'**
  String get aiFeatureDecisionsJev;

  /// No description provided for @spendThisMonthOf.
  ///
  /// In en, this message translates to:
  /// **'Spend this month {spend} of {budget}'**
  String spendThisMonthOf(String spend, String budget);

  /// No description provided for @budgetOffline.
  ///
  /// In en, this message translates to:
  /// **'Changing the AI budget needs a connection.'**
  String get budgetOffline;

  /// No description provided for @locationUpdated.
  ///
  /// In en, this message translates to:
  /// **'Location updated to {city}, {country}. Prices will be re-estimated.'**
  String locationUpdated(String city, String country);

  /// No description provided for @locationOffline.
  ///
  /// In en, this message translates to:
  /// **'Changing the location needs a connection.'**
  String get locationOffline;

  /// No description provided for @deleteHouseOffline.
  ///
  /// In en, this message translates to:
  /// **'Deleting a house needs a connection.'**
  String get deleteHouseOffline;

  /// No description provided for @deleteAccountOffline.
  ///
  /// In en, this message translates to:
  /// **'Deleting your account needs a connection.'**
  String get deleteAccountOffline;

  /// No description provided for @leaveHouseConfirm.
  ///
  /// In en, this message translates to:
  /// **'Leave {name}? Your account stays active and you can export your data first.'**
  String leaveHouseConfirm(String name);

  /// No description provided for @greetingWithName.
  ///
  /// In en, this message translates to:
  /// **'{greeting}, {name}'**
  String greetingWithName(String greeting, String name);

  /// No description provided for @budgetUsage.
  ///
  /// In en, this message translates to:
  /// **'{spend} of {budget} budget'**
  String budgetUsage(String spend, String budget);

  /// No description provided for @removingKeyOffline.
  ///
  /// In en, this message translates to:
  /// **'Removing the key needs a connection.'**
  String get removingKeyOffline;

  /// No description provided for @noUnit.
  ///
  /// In en, this message translates to:
  /// **'No unit'**
  String get noUnit;

  /// No description provided for @platformWeb.
  ///
  /// In en, this message translates to:
  /// **'Web'**
  String get platformWeb;
}

class _AppLocalizationsDelegate
    extends LocalizationsDelegate<AppLocalizations> {
  const _AppLocalizationsDelegate();

  @override
  Future<AppLocalizations> load(Locale locale) {
    return SynchronousFuture<AppLocalizations>(lookupAppLocalizations(locale));
  }

  @override
  bool isSupported(Locale locale) =>
      <String>['ar', 'en'].contains(locale.languageCode);

  @override
  bool shouldReload(_AppLocalizationsDelegate old) => false;
}

AppLocalizations lookupAppLocalizations(Locale locale) {
  // Lookup logic when only language code is specified.
  switch (locale.languageCode) {
    case 'ar':
      return AppLocalizationsAr();
    case 'en':
      return AppLocalizationsEn();
  }

  throw FlutterError(
    'AppLocalizations.delegate failed to load unsupported locale "$locale". This is likely '
    'an issue with the localizations generation tool. Please file an issue '
    'on GitHub with a reproducible sample app and the gen-l10n configuration '
    'that was used.',
  );
}
