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
  String timeMinutes(num count) {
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

  @override
  String get goodMorning => 'Good morning';

  @override
  String get goodAfternoon => 'Good afternoon';

  @override
  String get goodEvening => 'Good evening';

  @override
  String get aiSorted => 'AI-sorted';

  @override
  String get yourListIsClear => 'Your list is clear';

  @override
  String get yourListIsClearBody =>
      'Add what you need and AI will find the right aisle, a local price and a photo.';

  @override
  String get addFirstItem => 'Add your first item';

  @override
  String get readyToShop => 'Ready to shop';

  @override
  String get quickAdd => 'Quick add';

  @override
  String get smartSuggestions => 'Smart suggestions';

  @override
  String get fromYourHistory => 'From your history';

  @override
  String get yourKitchenInSync => 'Your kitchen, in sync';

  @override
  String get itemsReady => 'ready to shop';

  @override
  String get yourList => 'Your list';

  @override
  String get priceHistory => 'Price history';

  @override
  String get priceHistoryBody => 'Scrub through what you paid';

  @override
  String get latestPurchase => 'Latest purchase';

  @override
  String get noPriceHistory =>
      'Scan a receipt to start building price history.';

  @override
  String get insightsEmptyBody =>
      'Finish a trip or scan a receipt to see where your money goes.';

  @override
  String itemsCount(num count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count items',
      one: '1 item',
      zero: 'No items',
    );
    return '$_temp0';
  }

  @override
  String readyItems(num count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count items ready to shop',
      one: '1 item ready to shop',
      zero: 'No items ready',
    );
    return '$_temp0';
  }

  @override
  String addItemCount(num count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Add $count items',
      one: 'Add 1 item',
      zero: 'Add items',
    );
    return '$_temp0';
  }

  @override
  String get tripsTab => 'Trips';

  @override
  String get itemsTab => 'Items';

  @override
  String get couldNotRefresh => 'Couldn\'t refresh — showing saved data.';

  @override
  String get couldNotLoadInsights => 'Couldn\'t load insights';

  @override
  String get connectionRetry => 'Check your connection and try again.';

  @override
  String get estimateAccuracyHint =>
      'Finish a trip with shelf prices to see how close estimates were.';

  @override
  String get aiUsageConnection =>
      'AI usage is only available with a connection.';

  @override
  String get noAiUse => 'No AI use this month.';

  @override
  String get finishedLabel => 'Finished';

  @override
  String get estimateError => 'Estimate error';

  @override
  String get bySection => 'By section';

  @override
  String get noTripItemDetails => 'No saved item details for this trip.';

  @override
  String get liveLabel => 'LIVE';

  @override
  String get aiFeatureEnrichment => 'Item enrichment';

  @override
  String get aiFeaturePrices => 'Price estimates';

  @override
  String get aiFeatureDecisions => 'Decisions';

  @override
  String get aiFeatureAutocomplete => 'Autocomplete';

  @override
  String get aiFeaturePhotos => 'Item photos';

  @override
  String get aiFeatureMeals => 'Meal plans';

  @override
  String get aiFeatureSubstitutes => 'Substitutes';

  @override
  String get aiFeatureAssistant => 'Assistant';

  @override
  String get aiFeatureReceipts => 'Receipt scans';

  @override
  String get aiFeatureFridge => 'Fridge meals';

  @override
  String get aiFeaturePhotoAdd => 'Photo add';

  @override
  String get aiFeatureLivePrice => 'Live price check';

  @override
  String get aiFeatureOther => 'Other';

  @override
  String get shoppingMissingNote =>
      'Missing items are carried to your next trip unless you turn that off when finishing.';

  @override
  String serves(num count) {
    return 'Serves $count';
  }

  @override
  String ingredientsCount(num count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count ingredients',
      one: '1 ingredient',
    );
    return '$_temp0';
  }

  @override
  String get adding => 'Adding…';

  @override
  String get createListFirstIngredients =>
      'Create a list first to add ingredients.';

  @override
  String get signedOutLabel => 'You are signed out.';

  @override
  String get profileUpdated => 'Profile updated.';

  @override
  String get languageSaved => 'Language preference saved.';

  @override
  String get noActiveSessions => 'No active sessions.';

  @override
  String get sessionsLoadFailed => 'Sessions could not be loaded.';

  @override
  String get sessionsNeedConnection => 'Sessions need a connection to refresh.';

  @override
  String get deviceSignInAgain => 'That device will need to sign in again.';

  @override
  String get sessionSignedOut => 'Session signed out.';

  @override
  String get exportJsonDescription =>
      'Download your profile, houses, items, trips and history as JSON';

  @override
  String get shareLabel => 'Share';

  @override
  String get exportEmpty => 'The export came back empty. Try again.';

  @override
  String get deleteAccountDescription =>
      'Deletes your account and removes you from every house. Owned houses must be transferred or emptied first.';

  @override
  String get deleteAccountOwnedHouse =>
      'If you own a house with other members, transfer ownership first.';

  @override
  String get typeDeleteToConfirm => 'Type DELETE to confirm';

  @override
  String get accountDeleted => 'Your account has been deleted.';

  @override
  String get privacyLinkCopied => 'Privacy policy link copied.';

  @override
  String get privacyEmailSubject => 'Cartwise privacy policy';

  @override
  String get myCartwiseDataSubject => 'My Cartwise data';

  @override
  String get houseNameUpdated => 'House name updated.';

  @override
  String get languageUpdated => 'Language updated.';

  @override
  String get listCreated => 'List created.';

  @override
  String get listRenamed => 'List renamed.';

  @override
  String get keepOneList => 'Keep at least one list in the house.';

  @override
  String deleteListQuestion(String name) {
    return 'Delete “$name”?';
  }

  @override
  String get deleteListMessage =>
      'The list and its checked items will be removed.';

  @override
  String get listDeleted => 'List deleted.';

  @override
  String get storeAdded => 'Store added.';

  @override
  String get storeRenamed => 'Store renamed.';

  @override
  String deleteStoreQuestion(String name) {
    return 'Delete $name?';
  }

  @override
  String get deleteStoreMessage =>
      'Items stay on your lists. Trips already recorded keep their history.';

  @override
  String get storeDeleted => 'Store deleted.';

  @override
  String get sectionOrderSaved => 'Section order saved.';

  @override
  String budgetAmountLabel(String currency) {
    return 'Amount in $currency (leave empty for none)';
  }

  @override
  String get newInviteCodeCreated => 'New invite code created.';

  @override
  String get regenerateWarning =>
      'The current code stops working immediately. Share the new one instead.';

  @override
  String removeMemberQuestion(String name) {
    return 'Remove $name?';
  }

  @override
  String get removeMemberMessage =>
      'They lose access to the house immediately. Their own account and data stay intact.';

  @override
  String transferOwnerQuestion(String name) {
    return 'Make $name the owner?';
  }

  @override
  String get transferOwnerMessage =>
      'You will become a regular member and lose owner-only controls. This can be reversed only by the new owner.';

  @override
  String get leaveHouseQuestion => 'Leave this house?';

  @override
  String get leaveHouseMessage => 'Your own account stays active.';

  @override
  String get chooseNameCountryCity => 'Choose a name, country and city';

  @override
  String get raisedByUsage => 'raised by your usage';

  @override
  String get keyVerifiedSaved => 'Key verified and saved.';

  @override
  String get pasteKeyFirst => 'Paste an OpenRouter API key first.';

  @override
  String get removeKeyQuestion => 'Remove the OpenRouter key?';

  @override
  String get removeKeyMessage =>
      'AI screens and features stop working for everyone in the house until a new key is added.';

  @override
  String get aiKeyRemoved => 'AI key removed.';

  @override
  String get spendKeyNeedConnection =>
      'Spend and key details need a connection.';

  @override
  String get setExactAmount => 'Set exact amount';

  @override
  String signOutDeviceQuestion(String device) {
    return 'Sign out $device?';
  }

  @override
  String get thisSession => 'this session';

  @override
  String get signedOutOnDevice => 'Signed out on this device.';

  @override
  String get profileOffline => 'Changing your profile needs a connection.';

  @override
  String get languageOffline => 'Changing language needs a connection.';

  @override
  String get exportOffline => 'Exporting your data needs a connection.';

  @override
  String get signOutOffline => 'Signing out a session needs a connection.';

  @override
  String privacyShareText(String url) {
    return 'Cartwise privacy policy: $url';
  }

  @override
  String get maxLists => 'A house can have at most 20 lists.';

  @override
  String get maxStores => 'A house can have at most 10 stores.';

  @override
  String get enterValidAmountExample => 'Enter a valid amount, for example 75.';

  @override
  String get leaveOffline => 'Leaving a house needs a connection.';

  @override
  String keyVerifiedSavedLast4(String last4) {
    return 'Key verified and saved (•••• $last4).';
  }

  @override
  String leaveHouseBody(String name) {
    return 'Leave $name? You keep your account and can rejoin with a new code.';
  }

  @override
  String get inviteOffline => 'Creating an invite needs a connection.';

  @override
  String get removeMemberOffline => 'Removing a member needs a connection.';

  @override
  String get transferOffline => 'Transferring ownership needs a connection.';

  @override
  String inviteCopied(String code) {
    return 'Invite code $code copied.';
  }

  @override
  String inviteShareText(String name, String link) {
    return 'Join $name on Cartwise: $link';
  }

  @override
  String inviteShareSubject(String name) {
    return 'Join $name on Cartwise';
  }

  @override
  String get usdPerMonth => 'USD per month (0–50)';

  @override
  String get enterBudgetRange => 'Enter a budget between 0 and 50.';

  @override
  String monthlyBudgetSet(String amount) {
    return 'Monthly AI budget set to $amount.';
  }

  @override
  String memberRemoved(String name) {
    return '$name removed.';
  }

  @override
  String memberNowOwner(String name) {
    return '$name is now the owner.';
  }

  @override
  String get stayOnList => 'they stay on your list';

  @override
  String get cheaper => 'cheaper';

  @override
  String get pricier => 'pricier';

  @override
  String get similar => 'similar';

  @override
  String get tagline => 'shopping, sorted.';

  @override
  String get mealExample1 => 'lasagna for 6';

  @override
  String get mealExample2 => 'kid\'s birthday snacks for 15';

  @override
  String get mealExample3 => 'chicken soup';

  @override
  String get exampleMilk => 'milk';

  @override
  String get exampleEggs => '2 dozen eggs';

  @override
  String get exampleDiapers => 'diapers size 3';

  @override
  String get notChecked => 'not checked';

  @override
  String get checkedLabel => 'checked';

  @override
  String itemAdded(String name) {
    return '$name added';
  }

  @override
  String itemsAdded(num count, String names) {
    return '$count items added: $names';
  }

  @override
  String addedToList(String name) {
    return '$name added to the list';
  }

  @override
  String forItem(String name) {
    return 'for $name';
  }

  @override
  String get mealHint => 'lasagna for 6, chicken soup…';

  @override
  String listHasOpenItems(num count) {
    return 'This list still has $count open items. Move or delete them first.';
  }

  @override
  String get managementKeyError =>
      'That is a management or provisioning key. OpenRouter only allows a normal API key here. Create one at openrouter.ai/keys.';

  @override
  String get verifyKeyOffline => 'Verifying a key needs a connection.';

  @override
  String get aiFeatureDecisionsJev => 'Decisions (Jev)';

  @override
  String spendThisMonthOf(String spend, String budget) {
    return 'Spend this month $spend of $budget';
  }

  @override
  String get budgetOffline => 'Changing the AI budget needs a connection.';

  @override
  String locationUpdated(String city, String country) {
    return 'Location updated to $city, $country. Prices will be re-estimated.';
  }

  @override
  String get locationOffline => 'Changing the location needs a connection.';

  @override
  String get deleteHouseOffline => 'Deleting a house needs a connection.';

  @override
  String get deleteAccountOffline =>
      'Deleting your account needs a connection.';

  @override
  String leaveHouseConfirm(String name) {
    return 'Leave $name? Your account stays active and you can export your data first.';
  }

  @override
  String greetingWithName(String greeting, String name) {
    return '$greeting, $name';
  }

  @override
  String budgetUsage(String spend, String budget) {
    return '$spend of $budget budget';
  }

  @override
  String get removingKeyOffline => 'Removing the key needs a connection.';

  @override
  String get noUnit => 'No unit';

  @override
  String get platformWeb => 'Web';
}
