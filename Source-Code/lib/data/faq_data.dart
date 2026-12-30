/// Bilingual FAQ item for citizen assistance in Tamil and English.
class FaqItem {
  const FaqItem({
    required this.questionEn,
    required this.answerEn,
    required this.questionTa,
    required this.answerTa,
  });

  final String questionEn;
  final String answerEn;
  final String questionTa;
  final String answerTa;
}

const List<FaqItem> saveviaFaqItems = [
  FaqItem(
    questionEn: 'How does Savevia verify government scheme details?',
    answerEn:
        'Each scheme entry is curated from official portals such as myscheme.gov.in, scholarships.gov.in, pmkisan.gov.in, and beneficiary.nha.gov.in, with a visible verification date and direct official link.',
    questionTa: 'Savevia அரசுத் திட்ட விவரங்களை எவ்வாறு சரிபார்க்கிறது?',
    answerTa:
        'ஒவ்வொரு திட்டமும் myscheme.gov.in, scholarships.gov.in, pmkisan.gov.in போன்ற அதிகாரப்பூர்வ அரசு இணையதளங்களிலிருந்து சரிபார்க்கப்பட்டு, சரிபார்ப்பு தேதியுடன் வழங்கப்படுகிறது.',
  ),
  FaqItem(
    questionEn: 'Do my bookmarks and checklists stay saved offline?',
    answerEn:
        'Yes. Savevia stores your bookmarks, personal notes, checklist completion status, notifications, and activity history locally in an SQLite database on your device.',
    questionTa: 'என் புக்மார்க் மற்றும் சரிபார்ப்பு பட்டியல்கள் ஆஃப்லைனில் சேமிக்கப்படுமா?',
    answerTa:
        'ஆம். உங்கள் புக்மார்க்குகள், தனிப்பட்ட குறிப்புகள், ஆவணப் பட்டியல் மற்றும் செயல்பாட்டு வரலாறு உங்கள் சாதனத்தின் SQLite தரவுத்தளத்தில் பாதுகாப்பாகச் சேமிக்கப்படுகின்றன.',
  ),
  FaqItem(
    questionEn: 'How does the Eligibility Checker work?',
    answerEn:
        'Enter your age, annual household income, occupation, and state. Savevia evaluates age bounds, state availability, income limits, and target groups to rank fitting schemes.',
    questionTa: 'தகுதி சரிபார்ப்பு (Eligibility Checker) எவ்வாறு செயல்படுகிறது?',
    answerTa:
        'உங்கள் வயது, ஆண்டு வருமானம், தொழில் மற்றும் மாநிலத்தைத் தேர்ந்தெடுத்தால், அதற்கேற்ற தகுதியான திட்டங்களை Savevia காரணங்களுடன் வரிசைப்படுத்தும்.',
  ),
  FaqItem(
    questionEn: 'What is NPCI / Aadhaar DBT seeding and why is it needed?',
    answerEn:
        'Direct Benefit Transfer (DBT) sends scholarships and subsidies straight to the bank account mapped with your Aadhaar on NPCI. Confirm with your bank branch before applying.',
    questionTa: 'ஆதார் DBT இணைப்பு (NPCI Seeding) ஏன் அவசியம்?',
    answerTa:
        'கல்வி உதவித்தொகை மற்றும் மானியங்கள் நேரடியாக உங்கள் வங்கிக் கணக்கில் வர, உங்கள் ஆதார் எண் வங்கிக் கணக்குடன் NPCI மூலம் இணைக்கப்பட்டிருக்க வேண்டும்.',
  ),
  FaqItem(
    questionEn: 'Can I switch between Tamil and English anytime?',
    answerEn:
        'Yes. You can switch between English and தமிழ் from Onboarding, Profile & Settings, or the language toggle without losing any saved bookmarks or checklists.',
    questionTa: 'தமிழ் மற்றும் ஆங்கில மொழிகளுக்கு இடையே எப்போது வேண்டுமானாலும் மாறலாமா?',
    answerTa: 'ஆம். அமைப்புகள் (Settings) வழியாக எப்போது வேண்டுமானாலும் மொழியை மாற்றலாம்.',
  ),
];
