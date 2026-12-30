/// Supported interface languages in Savevia.
enum AppLanguage {
  english('en', 'English'),
  tamil('ta', 'தமிழ்');

  const AppLanguage(this.code, this.displayName);
  final String code;
  final String displayName;

  static AppLanguage fromCode(String code) {
    return code == 'ta' ? AppLanguage.tamil : AppLanguage.english;
  }
}

/// Complete Tamil and English localization strings across Savevia screens.
class AppStrings {
  const AppStrings(this.language);

  final AppLanguage language;
  bool get isTamil => language == AppLanguage.tamil;

  String get appName => 'Savevia';
  String get tagline =>
      isTamil ? 'அரசுத் திட்டங்கள் எளிமையாக' : 'Government Schemes Made Simple';

  // Navigation tabs
  String get navHome => isTamil ? 'முகப்பு' : 'Home';
  String get navSearch => isTamil ? 'தேடல்' : 'Search';
  String get navSaved => isTamil ? 'சேமித்தவை' : 'Saved';
  String get navChecklist => isTamil ? 'சரிபார்ப்பு' : 'Checklist';
  String get navMore => isTamil ? 'மேலும்' : 'More';

  // Onboarding
  String get skip => isTamil ? 'தவிர்' : 'Skip';
  String get next => isTamil ? 'அடுத்து' : 'Next';
  String get getStarted => isTamil ? 'தொடங்குங்கள்' : 'Get Started';
  String get chooseLanguage =>
      isTamil ? 'மொழியைத் தேர்ந்தெடுக்கவும்' : 'Choose Language';

  String get onboarding1Title => isTamil
      ? 'அரசுத் திட்டங்களை எளிதாகத் தேடுங்கள்'
      : 'Search Government Schemes Easily';
  String get onboarding1Body => isTamil
      ? 'பெயர், துறை, வகை மற்றும் முக்கியச் சொற்கள் மூலம் சரிபார்க்கப்பட்ட திட்டங்களை உடனே கண்டறியுங்கள்.'
      : 'Find verified central and state schemes instantly by name, department, category, or keywords.';

  String get onboarding2Title => isTamil
      ? 'புக்மார்க் செய்து தகுதியைச் சரிபார்க்கவும்'
      : 'Bookmark & Check Eligibility';
  String get onboarding2Body => isTamil
      ? 'வயது, வருமானம், தொழில் மற்றும் மாநிலம் அடிப்படையில் உங்களுக்குப் பொருத்தமான திட்டங்களைச் சேமியுங்கள்.'
      : 'Check eligibility using your age, income, occupation, and state, and organize saved bookmarks.';

  String get onboarding3Title => isTamil
      ? 'ஆவணப் பட்டியல் & விண்ணப்ப வழிகாட்டி'
      : 'Document Checklists & Step Guidance';
  String get onboarding3Body => isTamil
      ? 'தேவையான ஆவணங்களைச் சரிபார்த்து, அதிகாரப்பூர்வ இணையதள இணைப்புகளுடன் விண்ணப்பிக்கவும்.'
      : 'Track required documents interactively and follow clear step-by-step official portal guidance.';

  // Auth
  String get welcomeBack => isTamil ? 'மீண்டும் வருக' : 'Welcome Back';
  String get createAccount =>
      isTamil ? 'புதிய கணக்கை உருவாக்கு' : 'Create Account';
  String get resetPassword =>
      isTamil ? 'கடவுச்சொல் மீட்டமை' : 'Reset Password';
  String get login => isTamil ? 'உள்நுழைக' : 'Login';
  String get register => isTamil ? 'பதிவு செய்க' : 'Register';
  String get forgotPassword =>
      isTamil ? 'கடவுச்சொல் மறந்துவிட்டதா?' : 'Forgot Password?';
  String get guestLogin =>
      isTamil ? 'விருந்தினராகத் தொடரவும்' : 'Continue as Guest';
  String get fullName => isTamil ? 'முழுப் பெயர்' : 'Full Name';
  String get emailLabel => isTamil ? 'மின்னஞ்சல்' : 'Email Address';
  String get passwordLabel => isTamil ? 'கடவுச்சொல்' : 'Password';
  String get confirmPasswordLabel =>
      isTamil ? 'கடவுச்சொல்லை உறுதிப்படுத்து' : 'Confirm Password';
  String get stateLabel => isTamil ? 'மாநிலம்' : 'State';

  // Home Dashboard
  String get homeGreeting =>
      isTamil ? 'அரசுத் திட்ட வழிகாட்டி' : 'Your Citizen Scheme Guide';
  String get searchHint => isTamil
      ? 'திட்டம், துறை அல்லது ஆவணம் தேடு...'
      : 'Search schemes, departments, keywords...';
  String get popularSchemes =>
      isTamil ? 'பிரபலமான திட்டங்கள்' : 'Popular Schemes';
  String get categoriesTitle =>
      isTamil ? 'சேவை வகைகள்' : 'Service Categories';
  String get savedSchemesTitle =>
      isTamil ? 'சேமிக்கப்பட்ட திட்டங்கள்' : 'Saved Schemes';
  String get citizenExamplesTitle =>
      isTamil ? 'எளிய குடிமக்கள் எடுத்துக்காட்டுகள்' : 'Clear Citizen Examples';
  String get quickToolsTitle =>
      isTamil ? 'விரைவு கருவிகள்' : 'Citizen Quick Tools';

  // Tools & Advanced features
  String get eligibilityChecker =>
      isTamil ? 'தகுதி சரிபார்ப்பு' : 'Eligibility Checker';
  String get compareSchemes =>
      isTamil ? 'திட்ட ஒப்பீடு' : 'Compare Schemes';
  String get activityTracker =>
      isTamil ? 'செயல்பாடு கண்காணிப்பு' : 'Activity Tracker';
  String get notificationsTitle =>
      isTamil ? 'அறிவிப்புகள்' : 'Notifications';
  String get helpFaqTitle =>
      isTamil ? 'உதவி & கேள்விகள் (FAQ)' : 'Help & FAQ';
  String get profileSettingsTitle =>
      isTamil ? 'சுயவிவரம் & அமைப்புகள்' : 'Profile & Settings';

  // Scheme Detail Tabs
  String get tabOverview => isTamil ? 'விவரம்' : 'Overview';
  String get tabRequirements => isTamil ? 'தகுதி & ஆவணம்' : 'Eligibility & Docs';
  String get tabExamples => isTamil ? 'எடுத்துக்காட்டு' : 'Examples';
  String get tabNextSteps => isTamil ? 'விண்ணப்ப படிகள்' : 'Apply Steps';

  String get benefitsLabel => isTamil ? 'நன்மைகள்' : 'Benefits';
  String get eligibilityLabel => isTamil ? 'தகுதி விதிகள்' : 'Eligibility';
  String get documentsLabel =>
      isTamil ? 'தேவையான ஆவணங்கள்' : 'Required Documents';
  String get officialPortalLabel =>
      isTamil ? 'அதிகாரப்பூர்வ இணையதளம்' : 'Official Government Link';
  String get openPortal =>
      isTamil ? 'இணையதளம் திறக்க' : 'Open Official Portal';
  String get verifiedOn => isTamil ? 'சரிபார்க்கப்பட்ட தேதி' : 'Verified Date';

  // Profile & Settings
  String get editProfile => isTamil ? 'சுயவிவரம் திருத்து' : 'Edit Profile';
  String get notificationSettings =>
      isTamil ? 'அறிவிப்பு அமைப்புகள்' : 'Notification Settings';
  String get privacyPolicy =>
      isTamil ? 'தனியுரிமைக் கொள்கை' : 'Privacy Policy';
  String get logout => isTamil ? 'வெளியேறு' : 'Logout';
  String get saveChanges => isTamil ? 'மாற்றங்களைச் சேமி' : 'Save Changes';
}
