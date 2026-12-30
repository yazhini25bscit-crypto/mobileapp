import '../core/constants/scheme_categories.dart';
import '../models/checklist_item.dart';
import '../models/eligibility_rule.dart';
import '../models/scheme.dart';
import '../models/scheme_example.dart';

/// Curated agriculture, MSME entrepreneurship, and senior citizen schemes.
const List<Scheme> livelihoodSchemes = [
  Scheme(
    id: 'pm-kisan-income',
    title: 'PM-KISAN Farmer Income Support',
    titleTa: 'பி.எம். கிசான் விவசாயிகள் வருமான ஆதரவுத் திட்டம்',
    shortName: 'PM-KISAN Support',
    ministry: 'Ministry of Agriculture & Farmers Welfare',
    ministryTa: 'மத்திய வேளாண்மை மற்றும் விவசாயிகள் நல அமைச்சகம்',
    category: SchemeCategory.agriculture,
    summary:
        'Provides predictable income support of ₹6,000 per year in three equal installments to landholding farmer families for seasonal crop inputs.',
    summaryTa:
        'நிலம் வைத்திருக்கும் விவசாயக் குடும்பங்களுக்கு ஆண்டுக்கு ₹6,000 வீதம் மூன்று சம தவணைகளில் நேரடி வங்கி உதவி வழங்குகிறது.',
    benefit: BenefitSummary(
      headline: '₹6,000 / year in 3 installments of ₹2,000',
      headlineTa: 'ஆண்டுக்கு ₹6,000 (₹2,000 வீதம் 3 தவணைகள்)',
      benefitType: 'Direct Income Support',
      disbursementMode: 'Aadhaar-Based DBT (Every 4 Months)',
    ),
    targetGroups: ['Farmer', 'Rural'],
    eligibilityRules: [
      EligibilityRule(
        label: 'Cultivable Landholding',
        requirement:
            'Farmer family with cultivable land recorded in state land revenue records',
      ),
      EligibilityRule(
        label: 'Mandatory e-KYC & Land Seeding',
        requirement: 'e-KYC completed and bank account linked with NPCI DBT mapper',
      ),
    ],
    requiredDocuments: [
      'Aadhaar Card (with mobile OTP or biometric e-KYC)',
      'Land Ownership Record (Khatauni / Patta / RoR)',
      'Aadhaar-Seeded Bank Passbook',
    ],
    examples: [
      SchemeExample(
        id: 'ex-kisan-1',
        personaTitle: 'Ramesh, Smallholder Paddy Farmer (1.5 Acres)',
        locationType: 'Rural Village',
        scenario:
            'Ramesh needed timely funds before sowing season for certified seeds and fertilizer.',
        benefitReceived: '₹2,000 installment credited prior to Kharif sowing',
        outcome:
            'Checked his "Land Seeding" and "e-KYC" status flags using Savevia’s step guide and resolved a pending bank seeding mismatch.',
      ),
    ],
    nextSteps: [
      ChecklistStep(
        id: 'kisan-step-1',
        stepNumber: 1,
        title: 'Complete Farmer e-KYC',
        description:
            'Verify Aadhaar via OTP on pmkisan.gov.in or biometric scan at nearest CSC.',
        estimatedTime: '10 mins',
      ),
      ChecklistStep(
        id: 'kisan-step-2',
        stepNumber: 2,
        title: 'Verify Land Seeding with Revenue Officer',
        description:
            'Ensure land record mutation/patta is updated under your name in state portal.',
        estimatedTime: '2–5 days',
      ),
      ChecklistStep(
        id: 'kisan-step-3',
        stepNumber: 3,
        title: 'Confirm Beneficiary Status Flags',
        description:
            'Check that e-KYC, Land Seeding, and Aadhaar Bank Seeding all show "Yes".',
        estimatedTime: '5 mins',
      ),
    ],
    applicationChannel: ApplicationChannel.hybrid,
    officialPortalLabel: 'PM-KISAN Portal (pmkisan.gov.in)',
    officialUrl: 'https://pmkisan.gov.in/',
    verifiedDate: '21 Dec 2026',
    minAge: 18,
    processingWindow: 'Next 4-month installment cycle after state approval',
    deadlineNote: 'Open year-round for new registrations',
    isFeatured: true,
    tags: ['farmer', 'agriculture', 'crop', 'income', 'rural', 'kisan'],
    commonPitfalls: [
      'Skipping Aadhaar e-KYC causes installments to pause even for previously approved farmers.',
    ],
  ),
  Scheme(
    id: 'pm-mudra-microcredit',
    title: 'PM MUDRA Micro-Enterprise Credit',
    titleTa: 'பிரதம மந்திரி முத்ரா சிறு தொழில் கடன் திட்டம்',
    shortName: 'MUDRA Loan',
    ministry: 'Ministry of Finance',
    ministryTa: 'மத்திய நிதி அமைச்சகம்',
    category: SchemeCategory.enterprise,
    summary:
        'Offers collateral-free working capital and equipment loans for small shops, tailors, food stalls, repair units, and micro-manufacturers.',
    summaryTa:
        'சிறு கடைகள், தையல், உணவு விற்பனை மற்றும் சிறு தொழில்களுக்கு பிணையற்ற கடன் உதவி வழங்குகிறது.',
    benefit: BenefitSummary(
      headline:
          'Collateral-free loans: Shishu (≤₹50K), Kishore (≤₹5L), Tarun (≤₹10L)',
      headlineTa: 'பிணையற்ற கடன்: சிசு (₹50K), கிஷோர் (₹5L), தருண் (₹10L)',
      benefitType: 'Collateral-Free Business Credit',
      disbursementMode: 'Bank / NBFC / JanSamarth Sanction',
    ),
    targetGroups: [
      'Small Business',
      'Artisan',
      'Woman',
      'Youth',
      'Urban',
      'Rural',
    ],
    eligibilityRules: [
      EligibilityRule(
        label: 'Non-Farm Income Activity',
        requirement:
            'Small manufacturing, trading, retail shop, or service enterprise',
      ),
      EligibilityRule(
        label: 'Clean Credit Standing',
        requirement:
            'No prior loan default with any bank or financial institution',
      ),
    ],
    requiredDocuments: [
      'Aadhaar, PAN Card & Passport Photos',
      'Business Proof / Udyam Registration / Local Trade License',
      '6-Month Bank Statement & Equipment/Stock Quotation',
      'One-Page Business Viability & Cash-Flow Note',
    ],
    examples: [
      SchemeExample(
        id: 'ex-mudra-1',
        personaTitle: 'Farida, Home Bakery & Tiffin Entrepreneur',
        locationType: 'Urban Neighbourhood',
        scenario:
            'Farida wanted ₹45,000 to buy a commercial deck oven and packaging supplies without pledging gold or property.',
        benefitReceived: '₹45,000 MUDRA Shishu loan at standard bank interest',
        outcome:
            'Used Savevia’s document checklist to prepare her Udyam registration and equipment quote before visiting her bank branch.',
      ),
    ],
    nextSteps: [
      ChecklistStep(
        id: 'mudra-step-1',
        stepNumber: 1,
        title: 'Register Free Udyam Micro-Enterprise ID',
        description:
            'Generate your Udyam Aadhaar certificate online to formalize your small business.',
        estimatedTime: '15 mins',
      ),
      ChecklistStep(
        id: 'mudra-step-2',
        stepNumber: 2,
        title: 'Prepare Equipment Quote & 1-Page Plan',
        description:
            'Collect vendor proforma invoice and estimate monthly revenue vs EMI.',
        estimatedTime: '1 day',
      ),
      ChecklistStep(
        id: 'mudra-step-3',
        stepNumber: 3,
        title: 'Apply via JanSamarth or Home Bank Branch',
        description:
            'Submit application digitally on JanSamarth or directly with your bank manager.',
        estimatedTime: '30 mins',
      ),
    ],
    applicationChannel: ApplicationChannel.hybrid,
    officialPortalLabel: 'JanSamarth Portal (jansamarth.in)',
    officialUrl: 'https://www.jansamarth.in/',
    verifiedDate: '17 Dec 2026',
    minAge: 18,
    maxAge: 65,
    processingWindow: '15–30 working days after bank appraisal',
    deadlineNote: 'Open year-round',
    isFeatured: true,
    tags: ['business', 'loan', 'msme', 'shop', 'startup', 'collateral free'],
    commonPitfalls: [
      'Visiting the bank without a vendor quotation or Udyam certificate delays sanction.',
    ],
  ),
  Scheme(
    id: 'pm-vishwakarma-artisan',
    title: 'PM Vishwakarma Artisan Toolkit & Credit',
    titleTa: 'பி.எம். விஸ்வகர்மா கைவினைஞர் கருவி மற்றும் கடன் திட்டம்',
    shortName: 'Vishwakarma Artisan',
    ministry: 'Ministry of Micro, Small & Medium Enterprises',
    ministryTa: 'குறு, சிறு மற்றும் நடுத்தரத் தொழில் அமைச்சகம்',
    category: SchemeCategory.enterprise,
    summary:
        'Supports traditional artisans and craftspeople (carpenters, tailors, potters, goldsmiths, masons, cobblers) with training, toolkit vouchers, and low-interest loans.',
    summaryTa:
        'தச்சர், தையல்காரர், குயவர் உள்ளிட்ட பாரம்பரிய கைவினைஞர்களுக்கு ₹15,000 கருவி வவுச்சர், பயிற்சி மற்றும் 5% வட்டி கடன் வழங்குகிறது.',
    benefit: BenefitSummary(
      headline:
          '₹15,000 toolkit e-voucher + ₹500/day training stipend + 5% loan',
      headlineTa: '₹15,000 கருவி வவுச்சர் + ₹500/நாள் பயிற்சி உதவி + 5% கடன்',
      benefitType: 'Toolkit Grant & Concessional Credit',
      disbursementMode: 'e-RUPI Voucher + Bank Credit',
    ),
    targetGroups: ['Artisan', 'Small Business', 'Rural', 'Urban'],
    eligibilityRules: [
      EligibilityRule(
        label: '18 Recognized Traditional Trades',
        requirement:
            'Engaged in self-employed manual/tool-based craft (tailoring, carpentry, masonry, etc.)',
      ),
      EligibilityRule(
        label: 'Age & Family Limit',
        requirement:
            'Minimum age 18 years; one member per family, non-government employee',
      ),
    ],
    requiredDocuments: [
      'Aadhaar Card & Active Mobile Number',
      'Ration Card / Family Member Details',
      'Bank Account Passbook',
    ],
    examples: [
      SchemeExample(
        id: 'ex-vish-1',
        personaTitle: 'Gopal, Traditional Wooden Furniture Carpenter',
        locationType: 'Semi-Urban Town',
        scenario:
            'Gopal wanted modern electric planers and safety tools to accept higher-quality carpentry orders.',
        benefitReceived:
            '5-day paid training (₹2,500 stipend) + ₹15,000 toolkit voucher',
        outcome:
            'Registered at his local CSC after verifying his trade eligibility in Savevia and later qualified for a 5% interest ₹1 Lakh loan.',
      ),
    ],
    nextSteps: [
      ChecklistStep(
        id: 'vish-step-1',
        stepNumber: 1,
        title: 'Enroll via CSC Biometric Verification',
        description:
            'Visit a Common Service Centre with Aadhaar and ration card to register your trade.',
        estimatedTime: '20 mins',
      ),
      ChecklistStep(
        id: 'vish-step-2',
        stepNumber: 2,
        title: 'Await Gram Panchayat / ULB Verification',
        description:
            'Track 3-stage local and district verification on pmvishwakarma.gov.in.',
        estimatedTime: '2–4 weeks',
      ),
      ChecklistStep(
        id: 'vish-step-3',
        stepNumber: 3,
        title: 'Complete Skill Training & Claim Toolkit',
        description:
            'Attend 5–7 day basic training to unlock your ₹15,000 e-RUPI toolkit voucher.',
        estimatedTime: '1 week',
      ),
    ],
    applicationChannel: ApplicationChannel.hybrid,
    officialPortalLabel: 'PM Vishwakarma Portal (pmvishwakarma.gov.in)',
    officialUrl: 'https://pmvishwakarma.gov.in/',
    verifiedDate: '13 Dec 2026',
    minAge: 18,
    processingWindow: '3–6 weeks across 3-tier verification',
    deadlineNote: 'Open year-round',
    tags: ['artisan', 'carpenter', 'tailor', 'toolkit', 'craft', 'msme'],
    commonPitfalls: [
      'Applying if another family member already received PM Vishwakarma benefits.',
    ],
  ),
  Scheme(
    id: 'scss-senior-pension',
    title: 'Senior Citizen Savings & Pension Security',
    titleTa: 'மூத்த குடிமக்கள் சேமிப்பு மற்றும் ஓய்வூதியத் திட்டம் (SCSS)',
    shortName: 'Senior Savings (SCSS)',
    ministry: 'Ministry of Finance',
    ministryTa: 'மத்திய நிதி அமைச்சகம்',
    category: SchemeCategory.seniors,
    summary:
        'Government-backed quarterly income deposit scheme offering guaranteed returns and capital safety for retired and senior citizens.',
    summaryTa:
        'ஓய்வு பெற்ற மூத்த குடிமக்களுக்கு உத்தரவாதமான காலாண்டு வட்டி வருமானம் தரும் அரசு சேமிப்புத் திட்டம்.',
    benefit: BenefitSummary(
      headline:
          '8.2% p.a. guaranteed quarterly payout (up to ₹30 Lakh deposit)',
      headlineTa: 'ஆண்டுக்கு 8.2% உத்தரவாதக் காலாண்டு வட்டி வருமானம்',
      benefitType: 'Quarterly Pension Return',
      disbursementMode: 'Auto-Credit to Linked Savings Account',
    ),
    targetGroups: ['Senior Citizen', 'Family', 'Urban', 'Rural'],
    eligibilityRules: [
      EligibilityRule(
        label: 'Age Qualification',
        requirement:
            'Resident Indian aged 60 years or above (55+ for voluntary retirees within 1 month of benefits)',
      ),
      EligibilityRule(
        label: 'Deposit Range',
        requirement:
            'Minimum ₹1,000 up to maximum ₹30,00,000 per individual',
      ),
    ],
    requiredDocuments: [
      'Aadhaar Card & PAN Card',
      'Age Proof (Birth Certificate / Passport / Voter ID)',
      '2 Passport Photographs & Nominee Details',
      'Retirement Proof (only if aged 55–59)',
    ],
    examples: [
      SchemeExample(
        id: 'ex-scss-1',
        personaTitle: 'Narayanan, Age 63 Retired Clerk',
        locationType: 'Urban City',
        scenario:
            'Narayanan wanted a safe monthly/quarterly household supplement from his ₹6 Lakh retirement corpus without market risk.',
        benefitReceived:
            '₹12,300 guaranteed interest every quarter (₹49,200/year)',
        outcome:
            'Prepared his nominee details and KYC checklist in Savevia and opened the joint account with his spouse in one branch visit.',
      ),
    ],
    nextSteps: [
      ChecklistStep(
        id: 'scss-step-1',
        stepNumber: 1,
        title: 'Choose Post Office or Authorized Bank',
        description:
            'Confirm whether your existing savings bank supports SCSS quarterly auto-credit.',
        estimatedTime: '15 mins',
      ),
      ChecklistStep(
        id: 'scss-step-2',
        stepNumber: 2,
        title: 'Submit Form-A with Nominee & KYC',
        description:
            'Include spouse as joint holder or nominee for seamless family continuity.',
        estimatedTime: '45 mins',
      ),
      ChecklistStep(
        id: 'scss-step-3',
        stepNumber: 3,
        title: 'Verify Form 15H (If Applicable)',
        description:
            'Submit Form 15H if total taxable income is below the exemption limit to avoid TDS.',
        estimatedTime: '10 mins',
      ),
    ],
    applicationChannel: ApplicationChannel.offline,
    officialPortalLabel: 'India Post / Authorized Public & Private Banks',
    officialUrl: 'https://www.indiapost.gov.in/',
    verifiedDate: '11 Dec 2026',
    minAge: 55,
    maxAge: 100,
    processingWindow: 'Same-day account activation',
    deadlineNote: 'Open year-round',
    tags: ['senior', 'pension', 'retirement', 'quarterly', 'savings', '60+'],
    commonPitfalls: [
      'Forgetting to submit Form 15H in April if total annual income is non-taxable.',
    ],
  ),
];
