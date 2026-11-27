// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for English (`en`).
class AppLocalizationsEn extends AppLocalizations {
  AppLocalizationsEn([String locale = 'en']) : super(locale);

  @override
  String get appName => 'Cartwise';

  @override
  String get welcomeTitle => 'Your shopping list, sorted.';

  @override
  String get welcomeBody =>
      'Type anything. Cartwise finds the aisle, the photo, the price and what matters most.';

  @override
  String get welcomeBullet1 => 'Aisles and prices filled in for you';

  @override
  String get welcomeBullet2 => 'Works in the store without signal';

  @override
  String get welcomeBullet3 => 'Your family sees the same list, live';

  @override
  String get createAccount => 'Create account';

  @override
  String get signIn => 'Sign in';

  @override
  String get signOut => 'Sign out';

  @override
  String get email => 'Email';

  @override
  String get password => 'Password';

  @override
  String get displayName => 'Your name';

  @override
  String get forgotPassword => 'Forgot password?';

  @override
  String get noAccount => 'New to Cartwise?';

  @override
  String get haveAccount => 'Already have an account?';

  @override
  String get resetPassword => 'Reset password';

  @override
  String get sendResetLink => 'Send reset link';

  @override
  String get addAnything => 'Add anything…';

  @override
  String get runningLow => 'Running low?';

  @override
  String get estimatedTotal => 'Estimated total';

  @override
  String itemsUnpriced(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count items unpriced',
      one: '1 item unpriced',
      zero: 'No items unpriced',
    );
    return '$_temp0';
  }

  @override
  String get imShopping => 'I\'m shopping';

  @override
  String get byAisle => 'By aisle';

  @override
  String get byPriority => 'By priority';

  @override
  String get aToZ => 'A–Z';

  @override
  String get all => 'All';

  @override
  String get mustBuy => 'Must-buy';

  @override
  String get mine => 'Mine';

  @override
  String get missing => 'Missing';

  @override
  String get sorting => 'Sorting…';

  @override
  String get alreadyOnList => 'Already on your list — merge?';

  @override
  String get merge => 'Merge';

  @override
  String get undo => 'Undo';

  @override
  String get delete => 'Delete';

  @override
  String get itemName => 'Name';

  @override
  String get quantity => 'Quantity';

  @override
  String get note => 'Note';

  @override
  String get aisle => 'Aisle';

  @override
  String get importance => 'Importance';

  @override
  String get nice => 'Nice';

  @override
  String get should => 'Should';

  @override
  String get must => 'Must';

  @override
  String get price => 'Price';

  @override
  String get yourPrice => 'Your price';

  @override
  String get estimate => 'estimate';

  @override
  String get yourReceipts => 'your receipts';

  @override
  String get you => 'You';

  @override
  String get ai => 'AI';

  @override
  String get notAvailable => 'Not available';

  @override
  String get findSubstitute => 'Find a substitute';

  @override
  String get history => 'History';

  @override
  String boughtTimes(int count) {
    return 'Bought $count×';
  }

  @override
  String tryAlternative(String name) {
    return 'Try $name — usually cheaper';
  }

  @override
  String get addDetails => 'Add details';

  @override
  String get retryAi => 'Retry AI';

  @override
  String get startShopping => 'Start shopping';

  @override
  String get store => 'Store';

  @override
  String get budgetOptional => 'Budget (optional)';

  @override
  String get start => 'Start';

  @override
  String get inCart => 'In cart';

  @override
  String get left => 'Left';

  @override
  String get finish => 'Finish';

  @override
  String get fit => 'Fit';

  @override
  String get notFound => 'Not found';

  @override
  String get missingTray => 'Missing tray';

  @override
  String get substitutes => 'Substitutes';

  @override
  String whileYoureHere(String name) {
    return 'While you\'re here: $name?';
  }

  @override
  String get illTakeThis => 'I\'ll take this';

  @override
  String claimedBy(String name) {
    return '$name is on this';
  }

  @override
  String get tripSummary => 'Trip summary';

  @override
  String get bought => 'Bought';

  @override
  String get estimated => 'Estimated';

  @override
  String get actual => 'Actual';

  @override
  String get carryMissing => 'Carry missing items to the list';

  @override
  String get done => 'Done';

  @override
  String get meals => 'Meals';

  @override
  String get whatAreYouCooking => 'What are you cooking?';

  @override
  String get planMeal => 'Plan meal';

  @override
  String addItems(int count) {
    return 'Add $count items';
  }

  @override
  String get alreadyOnYourList => 'Already on your list';

  @override
  String get insights => 'Insights';

  @override
  String get spendThisMonth => 'Spend this month';

  @override
  String get estimateAccuracy => 'Estimate accuracy';

  @override
  String offBy(String pct) {
    return 'estimates were $pct% off on average';
  }

  @override
  String get topItems => 'Top items';

  @override
  String get aiUsage => 'AI usage this month';

  @override
  String get house => 'House';

  @override
  String get settings => 'Settings';

  @override
  String get members => 'Members';

  @override
  String get invite => 'Invite';

  @override
  String get inviteCode => 'Invite code';

  @override
  String get shareInvite => 'Share invite';

  @override
  String get regenerate => 'Generate a new code';

  @override
  String get leaveHouse => 'Leave house';

  @override
  String get remove => 'Remove';

  @override
  String get transfer => 'Transfer ownership';

  @override
  String get stores => 'Stores';

  @override
  String get lists => 'Lists';

  @override
  String get diet => 'Dietary rules';

  @override
  String get household => 'Household';

  @override
  String get adults => 'Adults';

  @override
  String get children => 'Children';

  @override
  String get babies => 'Babies';

  @override
  String get pets => 'Pets';

  @override
  String get tripBudget => 'Default trip budget';

  @override
  String get aiSettings => 'AI settings';

  @override
  String get aiKey => 'OpenRouter key';

  @override
  String get aiKeySet => 'Key is set';

  @override
  String get aiKeyMissing => 'No AI key yet';

  @override
  String get verify => 'Verify';

  @override
  String get replace => 'Replace';

  @override
  String get removeKey => 'Remove key';

  @override
  String get monthlyBudget => 'Monthly budget';

  @override
  String get photos => 'Item photos';

  @override
  String get prices => 'Price estimates';

  @override
  String get altHints => 'Better-value hints';

  @override
  String get autocomplete => 'AI autocomplete';

  @override
  String get spendByFeature => 'Spend by feature';

  @override
  String get profile => 'Profile';

  @override
  String get appearance => 'Appearance';

  @override
  String get theme => 'Theme';

  @override
  String get system => 'System';

  @override
  String get light => 'Light';

  @override
  String get dark => 'Dark';

  @override
  String get openKeyboard => 'Open keyboard on launch';

  @override
  String get haptics => 'Haptics';

  @override
  String get sessions => 'Signed-in devices';

  @override
  String get changePassword => 'Change password';

  @override
  String get exportData => 'Export my data';

  @override
  String get deleteAccount => 'Delete account';

  @override
  String get privacy => 'Privacy';

  @override
  String get cancel => 'Cancel';

  @override
  String get save => 'Save';

  @override
  String get close => 'Close';

  @override
  String get ok => 'OK';

  @override
  String get error => 'Something went wrong';

  @override
  String get offlineSyncing => 'Syncing when online';

  @override
  String get noKeyOwner => 'Add an AI key to sort items automatically';

  @override
  String get noKeyMember => 'Ask the owner to add an AI key';

  @override
  String get fix => 'Fix';

  @override
  String get budgetWarning => '80% of the AI budget used';

  @override
  String get aiPaused => 'AI is paused until the budget resets';

  @override
  String shoppingNow(String name) {
    return '$name is shopping now';
  }

  @override
  String get createHouse => 'Create a house';

  @override
  String get joinHouse => 'Join with a code';

  @override
  String get houseName => 'House name';

  @override
  String get country => 'Country';

  @override
  String get city => 'City';

  @override
  String get language => 'Language';

  @override
  String get continueLabel => 'Continue';

  @override
  String get skipForNow => 'Skip for now';

  @override
  String get aiSetupTitle => 'Let AI do the sorting';

  @override
  String get aiSetupBody =>
      'Cartwise uses AI through OpenRouter. Create a key at openrouter.ai/keys, add a few dollars of credit, and paste it here. Members of your house can\'t see it.';

  @override
  String get pasteKey => 'Paste your OpenRouter key';

  @override
  String get disclosure =>
      'Item names are sent to OpenRouter and the model providers it routes to.';

  @override
  String joinPreview(String name, int count) {
    return 'Join $name, $count members?';
  }

  @override
  String get join => 'Join';

  @override
  String get invalidCode => 'That code is not valid';

  @override
  String get welcomeExamples => 'Try milk, 2 dozen eggs, diapers size 3';

  @override
  String get search => 'Search';

  @override
  String get add => 'Add';

  @override
  String get notFoundItem => 'Not found';

  @override
  String get keepShopping => 'Keep shopping';

  @override
  String get finishTrip => 'Finish trip';

  @override
  String get estimatedShort => 'est.';

  @override
  String get overBudget => 'Over budget';

  @override
  String get budgetLine => 'Budget line';

  @override
  String get fitToBudget => 'Fit to budget';

  @override
  String deferItems(int count, String amount) {
    return 'Defer $count items (≈ $amount)';
  }

  @override
  String get apply => 'Apply';

  @override
  String get unpriced => 'unpriced';

  @override
  String get per => 'per';

  @override
  String get illustrative => 'illustrative';

  @override
  String get noMembers => 'Just you so far';

  @override
  String get owner => 'Owner';

  @override
  String get member => 'Member';

  @override
  String get joinTitle => 'Join a house';

  @override
  String get enterCode => 'Enter the 8-character code';

  @override
  String get codeHint => 'ABCD-EFGH';

  @override
  String get loading => 'Loading…';

  @override
  String get retry => 'Retry';

  @override
  String get failed => 'Failed';

  @override
  String get pending => 'Pending';

  @override
  String get voice => 'Voice';

  @override
  String get listName => 'List name';

  @override
  String get newList => 'New list';

  @override
  String get renameList => 'Rename list';

  @override
  String get storeName => 'Store name';

  @override
  String get newStore => 'New store';

  @override
  String get reorderSections => 'Reorder sections';

  @override
  String get thisMonth => 'This month';

  @override
  String get noInsightsYet => 'Finish a trip to see insights.';

  @override
  String get selectStore => 'Select store';

  @override
  String get shelfPrice => 'Shelf price';

  @override
  String get pricePaid => 'Price paid';

  @override
  String get savePrice => 'Save price';

  @override
  String estToActual(String est, String actual) {
    return 'est. $est → $actual';
  }

  @override
  String get navList => 'List';

  @override
  String get navShop => 'Shop';

  @override
  String get clear => 'Clear';

  @override
  String get claimLive => 'Other shoppers see this claim live.';

  @override
  String get nobodyClaimed => 'Nobody has claimed this section';

  @override
  String get unclaimedOpen => 'Unclaimed sections stay open to everyone.';

  @override
  String get releaseSection => 'Release section';

  @override
  String get noStore => 'No store';

  @override
  String get cancelTrip => 'Cancel trip';

  @override
  String get cancelTripQuestion => 'Cancel this trip?';

  @override
  String get cancelTripBody => 'Checked and missing items go back to the list.';

  @override
  String get mayConflictDiet => 'May conflict with your diet rules';

  @override
  String get createListFirst => 'Create a list first.';

  @override
  String addedCountTo(int count, String list) {
    return 'Added $count to $list';
  }

  @override
  String get servingsLabel => 'Servings';

  @override
  String get moreServings => 'More servings';

  @override
  String get fewerServings => 'Fewer servings';

  @override
  String get emailLabel => 'Email';

  @override
  String get atLeast10Chars => 'At least 10 characters';

  @override
  String get focusAddField => 'Focus the add field when the app opens';

  @override
  String get hapticsDesc => 'Small vibrations when checking items';

  @override
  String get thisDevice => 'This device';

  @override
  String get signOutQuestion => 'Sign out of Cartwise on this device?';

  @override
  String get currencyLabel => 'Currency';

  @override
  String exportAs(String format) {
    return 'Export as $format';
  }

  @override
  String deleteHouseQuestion(String name) {
    return 'Delete $name?';
  }

  @override
  String get rejoinLater => 'You can rejoin later with a new invite code.';

  @override
  String get aiStatusUnavailable => 'AI status unavailable';

  @override
  String get creditRemaining => 'Credit remaining';

  @override
  String get illustrativePictures => 'Illustrative pictures for new items';

  @override
  String get estimatedPrices => 'Estimated shelf prices and list totals';

  @override
  String get cheaperAlternative =>
      'Suggest a usually cheaper comparable product';

  @override
  String get countrySuggestions => 'Country-aware suggestions while typing';

  @override
  String get noAiSpend => 'No AI spending this month yet.';

  @override
  String get generateInviteCode => 'Generate invite code';

  @override
  String get copyCode => 'Copy code';

  @override
  String get youLabel => 'You';

  @override
  String get more => 'More';

  @override
  String get youOnSection => 'You\'re on this section';

  @override
  String get auto => 'Auto';

  @override
  String get scaledByAi => '(scaled by the AI)';

  @override
  String get aiNotAvailable => 'AI is not available';

  @override
  String get aiPausedBudget =>
      'AI is paused because this month\'s budget is used up.';

  @override
  String get aiKeyRejectedOwner =>
      'The AI key was rejected. Replace it in AI settings.';

  @override
  String get aiKeyRejectedMember => 'Ask the owner to fix the AI key.';

  @override
  String get aiKeyMissingMealOwner =>
      'Add an OpenRouter key to plan meals with AI.';

  @override
  String get aiKeyMissingMember => 'Ask the owner to add an AI key.';

  @override
  String get mealPlanningOffline => 'Meal planning needs a connection';

  @override
  String get offlineAddStillWorks =>
      'You can still add items to your list offline.';

  @override
  String get dailyLimitReached => 'Daily limit reached';

  @override
  String get dailyLimitBody =>
      'Try again tomorrow, or add the ingredients by hand.';

  @override
  String get device => 'Device';

  @override
  String lastUsedOn(String date) {
    return 'Last used $date';
  }

  @override
  String get signedIn => 'Signed in';

  @override
  String get verified => 'verified';

  @override
  String get notVerified => 'not verified';

  @override
  String get emailVerifyNote =>
      'You can use every feature without verifying your email. Verification is only needed for password reset.';

  @override
  String get syncNow => 'Sync now';

  @override
  String get changeLocation => 'Change location';

  @override
  String get aiRulesNote =>
      'AI uses these rules for suggestions, prices and substitutes. They never block an item.';

  @override
  String get noDefaultBudget => 'No default budget';

  @override
  String get tripBudgetHint =>
      'Used when starting a shopping trip. You can still change it each trip.';

  @override
  String get tripBudgetRemoved => 'Default trip budget removed.';

  @override
  String get tripBudgetSaved => 'Default trip budget saved.';

  @override
  String get noListsYet => 'No lists yet. Create one to start adding items.';

  @override
  String get noStoresYet => 'No stores yet. Add the shop you usually visit.';

  @override
  String get exportCard => 'Export';

  @override
  String get exportJsonDesc =>
      'Profile, house, lists, items, trips, history and AI totals';

  @override
  String get exportCsvDesc =>
      'Spreadsheet-friendly tables of items and purchases';

  @override
  String get dangerZone => 'Danger zone';

  @override
  String get deleteHouse => 'Delete house';

  @override
  String get deleteHouseDesc =>
      'Removes the house, its lists, items, history and photos for every member.';

  @override
  String get transferFirst => 'Transfer ownership before leaving the house.';

  @override
  String get deleteHouseBody =>
      'This permanently deletes the house, its lists, items, trips and photos for every member. This cannot be undone.';

  @override
  String typeNameToConfirm(String name) {
    return 'Type $name to confirm';
  }

  @override
  String get houseUnavailable =>
      'House details are not available on this device yet.';

  @override
  String get countryLabel => 'Country';

  @override
  String get cityLabel => 'City';

  @override
  String get citySearchOffline => 'City search needs a connection.';

  @override
  String get refresh => 'Refresh';

  @override
  String get aiDisclosure =>
      'Item names, the house country and city, and diet or household chips are sent to OpenRouter and the model providers it routes to. Key material is encrypted at rest and is never shown again.';

  @override
  String get aiManagedByOwner => 'AI is managed by the owner';

  @override
  String get aiOwnerOnlyBody =>
      'Only the house owner can add or replace the AI key, change the budget or switch AI features. You can use every AI feature; it runs on the owner’s key.';

  @override
  String get aiStatusUnavailableShort => 'AI status is unavailable right now.';

  @override
  String get aiKeyProblem => 'AI key problem';

  @override
  String get aiKeyProblemBody =>
      'OpenRouter rejected the house key. Replace or re-verify it, or AI pauses for everyone.';

  @override
  String get aiBudgetPausedBody =>
      'Items still add instantly with the on-device catalog. Raise the budget or wait for next month.';

  @override
  String get aiNoKeyBody =>
      'Paste an OpenRouter key below. Until then, Cartwise works as a plain shopping list.';

  @override
  String get aiNearlyUsed => 'AI budget nearly used';

  @override
  String get aiNearlyUsedBody =>
      'Photos, better-value hints and AI autocomplete are paused. Item sorting and prices continue.';

  @override
  String get aiLimitsBody =>
      'AI still works. At 90 % photos, hints and autocomplete pause; at 100 % all paid AI pauses.';

  @override
  String get aiIsOn => 'AI is on';

  @override
  String get aiIsOnBody =>
      'Items are sorted, priced and photographed automatically within the monthly budget.';

  @override
  String get offlineKeyRefresh =>
      'You are offline. Key status and spend refresh when you reconnect.';

  @override
  String get notReportedByOpenRouter => 'Not reported by OpenRouter';

  @override
  String keyLow(String credit) {
    return 'Key credit is low ($credit). Add credit on OpenRouter to keep AI working.';
  }

  @override
  String get pasteReplacementKey => 'Paste the replacement key';

  @override
  String get keyStoredNote =>
      'Cartwise stores the key encrypted and never returns it in any response or log.';

  @override
  String get openRouterHelp =>
      'Create a key at openrouter.ai/keys and add credit there. Management and provisioning keys are rejected.';

  @override
  String get pauseAtCap =>
      'When the cap is reached, all paid AI pauses until next month.';

  @override
  String get featuresOffNote =>
      'Turning off a feature stops its spend immediately. Budget limits still apply.';

  @override
  String get feature => 'Feature';

  @override
  String get calls => 'Calls';

  @override
  String get cost => 'Cost';

  @override
  String get ownerLeaveNote =>
      'You are the owner. Make another member the owner from their menu before leaving the house.';

  @override
  String get inviteCodeBody =>
      'Create a code, then share it with the people in your household. Codes expire after 7 days and work up to 10 times.';

  @override
  String expiresOn(String date) {
    return 'Expires $date';
  }

  @override
  String get codeAnyone => 'Anyone with this code can join the house.';

  @override
  String get pharmacistNote =>
      'Ask a pharmacist or check the package — we do not suggest different formula or medicine.';

  @override
  String get less => 'Less';

  @override
  String get dietHalal => 'Halal';

  @override
  String get dietKosher => 'Kosher';

  @override
  String get dietVegetarian => 'Vegetarian';

  @override
  String get dietVegan => 'Vegan';

  @override
  String get dietGlutenFree => 'Gluten free';

  @override
  String get dietLactoseFree => 'Lactose free';

  @override
  String get dietNutFree => 'Nut free';

  @override
  String get nothingMissing => 'Nothing missing — every item was found.';

  @override
  String get restoreToList => 'Restore to list';

  @override
  String get enterValidAmount => 'Enter a valid amount';

  @override
  String get everythingFitsBudget => 'Everything already fits the budget.';

  @override
  String get nothingToDefer => 'There is nothing left to defer.';

  @override
  String get deferredNextTrip =>
      'Deferred items stay on your list for the next trip.';

  @override
  String get essentialsOverBudget => 'Even your essentials are ≈ ';

  @override
  String get perSection => 'Per section';

  @override
  String get substitutesOffline =>
      'Substitutes need a connection. Try again when you are online.';

  @override
  String get noSubstitutes => 'No substitutes suggested for this item.';

  @override
  String get noItemsLeft => 'No items left to shop';

  @override
  String get missingTrayHint =>
      'Anything you could not find is in the Missing tray.';

  @override
  String get sectionDone => 'Everything in this section is done.';

  @override
  String get noListsTitle => 'Your house has no lists yet';

  @override
  String get createListBeforeTrip =>
      'Create a list first, then come back to start a shopping trip.';

  @override
  String essentialsOverBudgetAmount(String amount) {
    return 'Even your essentials are ≈ $amount over the budget.';
  }

  @override
  String startItemsSummary(int count, String total) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count items',
      one: '1 item',
    );
    return '$_temp0 · $total estimated';
  }

  @override
  String get continueWithGoogle => 'Continue with Google';

  @override
  String get googleOnlyNote =>
      'Use your Google account to sign in or create your Cartwise account.';

  @override
  String get waitingForGoogle => 'Waiting for Google sign-in…';

  @override
  String get googleWindowHint =>
      'Complete sign-in in the browser window. This screen updates automatically.';

  @override
  String get googleSignInFailed =>
      'Google sign-in could not be completed. Try again.';

  @override
  String get googleSignInTimeout => 'Google sign-in timed out. Try again.';

  @override
  String get googleNotConfigured =>
      'Google sign-in is not configured on this deployment yet.';

  @override
  String get googlePrivacyNote =>
      'Cartwise receives your Google name and email address. No password is created or stored.';

  @override
  String get googleAccount => 'Google account';

  @override
  String get googleAccountNote =>
      'Sign-in and account recovery are managed by Google. Cartwise never stores a password.';

  @override
  String get scanReceipt => 'Scan receipt';

  @override
  String get scanReceiptBody =>
      'Photograph a paper receipt. Cartwise reads the products and prices, updates your price history, and shows any changes.';

  @override
  String get fromCamera => 'Camera';

  @override
  String get fromGallery => 'Photo library';

  @override
  String get receiptScanned => 'Receipt scanned';

  @override
  String get receiptTotal => 'Receipt total';

  @override
  String get priceChanges => 'Price changes';

  @override
  String get noPriceChanges => 'No significant price changes found.';

  @override
  String get receiptNoItems => 'No product lines found on that receipt.';

  @override
  String get storeDetected => 'Store';

  @override
  String get cookFromFridge => 'Cook from my fridge';

  @override
  String get fridgeBody =>
      'Take up to three photos of your fridge or pantry. AI will suggest meals you can make now, ranked by time and difficulty.';

  @override
  String timeMinutes(Object count) {
    return '$count min';
  }

  @override
  String get difficulty => 'Difficulty';

  @override
  String get easy => 'Easy';

  @override
  String get medium => 'Medium';

  @override
  String get hard => 'Hard';

  @override
  String get ingredientsYouHave => 'You have';

  @override
  String get ingredientsMissing => 'Missing';

  @override
  String get addMissingToList => 'Add missing items';

  @override
  String get selectPhotos => 'Select photos';
}
