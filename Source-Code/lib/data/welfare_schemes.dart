import '../core/constants/scheme_categories.dart';
import '../models/checklist_item.dart';
import '../models/eligibility_rule.dart';
import '../models/scheme.dart';
import '../models/scheme_example.dart';

/// Curated healthcare, housing, and women & child welfare schemes.
const List<Scheme> welfareSchemes = [
  Scheme(
    id: 'pmjay-ayushman-health',
    title: 'Ayushman Bharat Cashless Health Cover',
    titleTa: 'ஆயுஷ்மான் பாரத் பணமில்லா மருத்துவக் காப்பீடு',
    shortName: 'Ayushman Health',
    ministry: 'Ministry of Health & Family Welfare',
    ministryTa: 'மத்திய சுகாதாரம் மற்றும் குடும்ப நல அமைச்சகம்',
    category: SchemeCategory.healthcare,
    summary:
        'Provides cashless secondary and tertiary hospitalization coverage up to ₹5 Lakh per eligible family per year across empaneled public and private hospitals.',
    summaryTa:
        'தகுதியுள்ள குடும்பங்களுக்கு அரசு மற்றும் அங்கீகரிக்கப்பட்ட தனியார் மருத்துவமனைகளில் ஆண்டுக்கு ₹5 லட்சம் வரை பணமில்லா சிகிச்சை வழங்குகிறது.',
    benefit: BenefitSummary(
      headline: 'Up to ₹5,00,000 / family / year cashless hospitalization',
      headlineTa: 'குடும்பத்திற்கு ஆண்டுக்கு ₹5,00,000 வரை பணமில்லா சிகிச்சை',
      benefitType: 'Health Insurance Cover',
      disbursementMode: 'Paperless Cashless Hospital Billing',
    ),
    targetGroups: ['Family', 'Senior Citizen', 'Rural', 'Urban'],
    eligibilityRules: [
      EligibilityRule(
        label: 'Household Inclusion',
        requirement:
            'Listed in SECC/eligible state ration or senior citizen 70+ universal bracket',
      ),
      EligibilityRule(
        label: 'Pre-existing Conditions',
        requirement:
            'Covered from Day 1 with no cap on family size or age',
      ),
    ],
    requiredDocuments: [
      'Aadhaar Card for e-KYC',
      'Ration Card or Family ID Document',
      'Active Mobile Number for Ayushman Card Download',
    ],
    examples: [
      SchemeExample(
        id: 'ex-pmjay-1',
        personaTitle: 'Lakshmi & Family (4 Members)',
        locationType: 'Rural District',
        scenario:
            'Lakshmi’s father needed urgent cataract and cardiac evaluation at a district specialty hospital.',
        benefitReceived: '₹1,15,000 surgical & diagnostic bill settled cashlessly',
        outcome:
            'Generated their Ayushman e-cards beforehand using Savevia’s e-KYC checklist and presented the card at the hospital Ayushman Mitra desk.',
      ),
      SchemeExample(
        id: 'ex-pmjay-2',
        personaTitle: 'Subhash, Age 72 Retired Shopkeeper',
        locationType: 'Urban Neighbourhood',
        scenario:
            'Subhash wanted medical protection for unexpected hospital admissions regardless of household income.',
        benefitReceived:
            'Dedicated ₹5 Lakh senior citizen Vaya Vandana cover',
        outcome:
            'Verified Aadhaar age eligibility and downloaded his family card within 15 minutes.',
      ),
    ],
    nextSteps: [
      ChecklistStep(
        id: 'pmjay-step-1',
        stepNumber: 1,
        title: 'Verify Name in Beneficiary List',
        description:
            'Check eligibility on beneficiary.nha.gov.in using mobile OTP and Ration/Aadhaar ID.',
        estimatedTime: '10 mins',
      ),
      ChecklistStep(
        id: 'pmjay-step-2',
        stepNumber: 2,
        title: 'Complete Aadhaar e-KYC & Photo',
        description:
            'Approve family member e-KYC via OTP or nearest Common Service Centre (CSC).',
        estimatedTime: '15 mins',
      ),
      ChecklistStep(
        id: 'pmjay-step-3',
        stepNumber: 3,
        title: 'Download & Save Digital Ayushman Card',
        description:
            'Keep PDF copies on your phone and note the nearest empaneled hospitals.',
        estimatedTime: '5 mins',
      ),
    ],
    applicationChannel: ApplicationChannel.hybrid,
    officialPortalLabel: 'NHA Beneficiary Portal (beneficiary.nha.gov.in)',
    officialUrl: 'https://beneficiary.nha.gov.in/',
    verifiedDate: '20 Dec 2026',
    processingWindow: 'Instant card generation after e-KYC approval',
    deadlineNote: 'Open year-round',
    isFeatured: true,
    tags: ['health', 'hospital', 'insurance', 'cashless', 'senior', 'medical'],
    commonPitfalls: [
      'Waiting until emergency admission to generate the Ayushman card instead of completing e-KYC in advance.',
    ],
  ),
  Scheme(
    id: 'pmay-housing-aid',
    title: 'Pradhan Mantri Awas Housing Assistance',
    titleTa: 'பிரதம மந்திரி வீட்டு வசதித் திட்டம் (PMAY)',
    shortName: 'PM Awas Housing',
    ministry: 'Ministry of Housing & Urban Affairs / Rural Development',
    ministryTa: 'வீட்டுவசதி மற்றும் நகர்ப்புற விவகார அமைச்சகம்',
    category: SchemeCategory.housing,
    summary:
        'Assists eligible families without a permanent pucca house through construction grants or home-loan interest subsidies.',
    summaryTa:
        'நிரந்தர வீடு இல்லாத தகுதியுள்ள குடும்பங்களுக்கு வீடு கட்ட மானியம் மற்றும் வட்டிச் சலுகை வழங்குகிறது.',
    benefit: BenefitSummary(
      headline: '₹1.20L – ₹2.50L construction subsidy / interest relief',
      headlineTa: 'வீடு கட்டுமானத்திற்கு ₹1.20 – ₹2.50 லட்சம் வரை மானியம்',
      benefitType: 'Housing Grant & Subsidy',
      disbursementMode: 'Stage-wise DBT to Bank Account',
    ),
    targetGroups: ['Family', 'Home Seeker', 'Woman', 'Rural', 'Urban'],
    eligibilityRules: [
      EligibilityRule(
        label: 'No Existing Pucca House',
        requirement:
            'Applicant or immediate family must not own a pucca house anywhere in India',
      ),
      EligibilityRule(
        label: 'Income Category',
        requirement:
            'EWS (up to ₹3L) or LIG (₹3L–₹6L) for urban subsidy; Gram Sabha verification for rural',
      ),
    ],
    requiredDocuments: [
      'Aadhaar Card of All Adult Family Members',
      'Income Certificate & Self-Declaration of No Pucca House',
      'Land Ownership / Plot Allotment Document (for self-construction)',
      'Bank Account Passbook Linked to Aadhaar',
    ],
    examples: [
      SchemeExample(
        id: 'ex-pmay-1',
        personaTitle: 'Kavitha & Suresh, Daily Wage Household',
        locationType: 'Municipal Town',
        scenario:
            'Kavitha’s family lived in a rented tin-roof room and owned a small 450 sq ft residential plot.',
        benefitReceived:
            '₹2,50,000 Beneficiary-Led Construction (BLC) support in 3 installments',
        outcome:
            'Applied in Kavitha’s name (prioritized female co-ownership) and tracked geo-tagged construction stages.',
      ),
    ],
    nextSteps: [
      ChecklistStep(
        id: 'pmay-step-1',
        stepNumber: 1,
        title: 'Confirm Urban or Rural Track',
        description:
            'Identify whether your address falls under Municipal (PMAY-U) or Panchayat (PMAY-G).',
        estimatedTime: '10 mins',
      ),
      ChecklistStep(
        id: 'pmay-step-2',
        stepNumber: 2,
        title: 'Prepare Land & Family Aadhaar Proofs',
        description:
            'Keep plot deed and income affidavit ready for municipal or panchayat inspection.',
        estimatedTime: '2–3 days',
      ),
      ChecklistStep(
        id: 'pmay-step-3',
        stepNumber: 3,
        title: 'Submit Application & Track Geo-Tagging',
        description:
            'Apply online or at the municipal housing cell and save your assessment ID.',
        estimatedTime: '30 mins',
      ),
    ],
    applicationChannel: ApplicationChannel.hybrid,
    officialPortalLabel: 'PMAY Portal (pmaymis.gov.in)',
    officialUrl: 'https://pmaymis.gov.in/',
    verifiedDate: '16 Dec 2026',
    minAge: 18,
    maxIncomeLakhs: 6.0,
    processingWindow: '60–120 days after physical verification',
    deadlineNote: 'Check municipal demand survey windows',
    isFeatured: true,
    tags: ['house', 'home', 'shelter', 'subsidy', 'construction', 'ews'],
    commonPitfalls: [
      'Submitting without adult female family member listed as owner/co-owner where required.',
    ],
  ),
  Scheme(
    id: 'pmmvy-maternity-benefit',
    title: 'Matru Vandana Maternity Support',
    titleTa: 'பிரதம மந்திரி மாத்ரு வந்தனா மகப்பேறு உதவித் திட்டம்',
    shortName: 'Maternity Benefit',
    ministry: 'Ministry of Women & Child Development',
    ministryTa: 'பெண்கள் மற்றும் குழந்தைகள் மேம்பாட்டு அமைச்சகம்',
    category: SchemeCategory.womenChild,
    summary:
        'Provides conditional cash assistance to pregnant and lactating mothers for wage compensation, nutrition, and timely child immunization.',
    summaryTa:
        'கர்ப்பிணி மற்றும் பாலூட்டும் தாய்மார்களுக்கு ஊட்டச்சத்து மற்றும் தடுப்பூசி பாதுகாப்பிற்காக நிதி உதவி வழங்குகிறது.',
    benefit: BenefitSummary(
      headline: '₹5,000 (first child) or ₹6,000 (second girl child) DBT',
      headlineTa: 'முதல் குழந்தைக்கு ₹5,000 / 2-வது பெண் குழந்தைக்கு ₹6,000',
      benefitType: 'Maternal Cash Support',
      disbursementMode: 'Direct Bank Transfer to Mother',
    ),
    targetGroups: ['Woman', 'Caregiver', 'Family', 'Rural', 'Urban'],
    eligibilityRules: [
      EligibilityRule(
        label: 'Age & Pregnancy Registration',
        requirement:
            'Mother aged 19+ registered at an Anganwadi or approved health facility',
      ),
      EligibilityRule(
        label: 'Eligible Household Criteria',
        requirement:
            'Applies to socially/economically eligible families (income < ₹8 Lakh or cardholders)',
      ),
    ],
    requiredDocuments: [
      'Mother & Child Protection (MCP) Card',
      'Mother’s Aadhaar Card',
      'Mother’s Individual Aadhaar-Seeded Bank/Post Office Account',
      'Eligibility Category Certificate (e.g. Income / Ration / e-Shram)',
    ],
    examples: [
      SchemeExample(
        id: 'ex-pmmvy-1',
        personaTitle: 'Priya, Expectant Mother Working in Tailoring',
        locationType: 'Semi-Urban Ward',
        scenario:
            'Priya had to pause tailoring shifts during her third trimester and wanted nutrition support.',
        benefitReceived: '₹5,000 across two verified milestones',
        outcome:
            'Registered her MCP card with the local Anganwadi worker and confirmed her single-holder bank account was DBT-ready.',
      ),
    ],
    nextSteps: [
      ChecklistStep(
        id: 'pmmvy-step-1',
        stepNumber: 1,
        title: 'Register Pregnancy & Collect MCP Card',
        description:
            'Visit the nearest Anganwadi Centre or PHC to get your MCP card stamped.',
        estimatedTime: '1 visit',
      ),
      ChecklistStep(
        id: 'pmmvy-step-2',
        stepNumber: 2,
        title: 'Verify Mother’s Own DBT Bank Account',
        description:
            'Ensure the account is in the mother’s name (not solely spouse’s) and Aadhaar-seeded.',
        estimatedTime: '15 mins',
      ),
      ChecklistStep(
        id: 'pmmvy-step-3',
        stepNumber: 3,
        title: 'Update Child Birth & Immunization Milestones',
        description:
            'Submit birth certificate and first-cycle vaccine details for final installment.',
        estimatedTime: '20 mins',
      ),
    ],
    applicationChannel: ApplicationChannel.hybrid,
    officialPortalLabel: 'PMMVY Portal / Anganwadi Centre',
    officialUrl: 'https://pmmvy.wcd.gov.in/',
    verifiedDate: '14 Dec 2026',
    minAge: 19,
    maxAge: 50,
    maxIncomeLakhs: 8.0,
    processingWindow: '30–45 days per milestone',
    deadlineNote: 'Register within 270 days of childbirth',
    tags: ['maternity', 'woman', 'child', 'nutrition', 'anganwadi', 'pregnancy'],
    commonPitfalls: [
      'Linking a joint account where Aadhaar DBT defaults to the wrong holder.',
    ],
  ),
  Scheme(
    id: 'ssy-girl-child-savings',
    title: 'Sukanya Samriddhi Girl Child Savings',
    titleTa: 'சுகன்யா சம்ரித்தி செல்வமகள் சேமிப்புத் திட்டம்',
    shortName: 'Sukanya Savings',
    ministry: 'Ministry of Finance',
    ministryTa: 'மத்திய நிதி அமைச்சகம்',
    category: SchemeCategory.womenChild,
    summary:
        'High-interest, tax-exempt government savings account for a girl child’s higher education and future financial security.',
    summaryTa:
        'பெண் குழந்தைகளின் உயர்கல்வி மற்றும் எதிர்காலப் பாதுகாப்பிற்கான அதிக வட்டி மற்றும் வரி விலக்கு கொண்ட அரசு சேமிப்புத் திட்டம்.',
    benefit: BenefitSummary(
      headline: '8.2% p.a. sovereign interest + EEE tax exemption',
      headlineTa: 'ஆண்டுக்கு 8.2% அரசு வட்டி + முழு வரி விலக்கு',
      benefitType: 'Sovereign Savings Scheme',
      disbursementMode: 'Post Office / Authorized Bank Account',
    ),
    targetGroups: ['Woman', 'Caregiver', 'Family', 'Student', 'Rural', 'Urban'],
    eligibilityRules: [
      EligibilityRule(
        label: 'Child Age Limit',
        requirement:
            'Girl child must be below 10 years of age at account opening',
      ),
      EligibilityRule(
        label: 'Account Limit',
        requirement:
            'Maximum two accounts per family (up to three for twin/triplet girls)',
      ),
    ],
    requiredDocuments: [
      'Girl Child’s Birth Certificate',
      'Parent / Legal Guardian Aadhaar & PAN Card',
      'Address Proof & Passport Photographs',
      'Minimum Initial Deposit (₹250)',
    ],
    examples: [
      SchemeExample(
        id: 'ex-ssy-1',
        personaTitle: 'Deepak & Shalini Saving for 4-Year-Old Daughter',
        locationType: 'Urban Suburb',
        scenario:
            'Parents wanted a safe long-term fund starting with ₹1,000/month toward future college tuition.',
        benefitReceived:
            'Tax-free compounding corpus with partial withdrawal allowed at age 18',
        outcome:
            'Used Savevia’s checklist to carry the birth certificate and guardian KYC to their neighborhood post office in one trip.',
      ),
    ],
    nextSteps: [
      ChecklistStep(
        id: 'ssy-step-1',
        stepNumber: 1,
        title: 'Gather Birth Certificate & Guardian KYC',
        description:
            'Prepare original and self-attested copies of birth certificate, Aadhaar, and PAN.',
        estimatedTime: '20 mins',
      ),
      ChecklistStep(
        id: 'ssy-step-2',
        stepNumber: 2,
        title: 'Open Account at Post Office or Public Bank',
        description:
            'Submit Form-1 with an initial deposit between ₹250 and ₹1.5 Lakh.',
        estimatedTime: '45 mins',
      ),
      ChecklistStep(
        id: 'ssy-step-3',
        stepNumber: 3,
        title: 'Enable Auto-Deposit Reminder',
        description:
            'Deposit at least ₹250 every financial year to keep the account active.',
        estimatedTime: '5 mins',
      ),
    ],
    applicationChannel: ApplicationChannel.offline,
    officialPortalLabel: 'India Post / Authorized Public & Private Banks',
    officialUrl: 'https://www.indiapost.gov.in/',
    verifiedDate: '19 Dec 2026',
    processingWindow: 'Same-day passbook issuance',
    deadlineNote: 'Open any time before girl turns 10',
    tags: ['girl child', 'savings', 'education', 'post office', 'tax free'],
    commonPitfalls: [
      'Forgetting the minimum ₹250 annual contribution, causing the account to turn inactive.',
    ],
  ),
];
