import '../core/constants/scheme_categories.dart';
import '../models/checklist_item.dart';
import '../models/eligibility_rule.dart';
import '../models/scheme.dart';
import '../models/scheme_example.dart';

/// Curated education, scholarship, and youth skill development schemes.
const List<Scheme> educationSchemes = [
  Scheme(
    id: 'nsp-post-matric',
    title: 'Post-Matric Citizen Scholarship',
    shortName: 'Post-Matric Aid',
    ministry: 'Ministry of Social Justice & Education',
    category: SchemeCategory.education,
    summary:
        'Covers tuition fees and monthly maintenance allowance for students enrolled in Class 11 through postgraduate and technical diploma programs.',
    benefit: BenefitSummary(
      headline: 'Up to ₹25,000 / year + tuition reimbursement',
      benefitType: 'Scholarship Grant',
      disbursementMode: 'Direct Bank Transfer (DBT)',
    ),
    targetGroups: ['Student', 'Youth', 'Rural', 'Urban'],
    eligibilityRules: [
      EligibilityRule(
        label: 'Academic Enrollment',
        requirement: 'Enrolled in recognized Class 11, 12, degree, or ITI/polytechnic course',
      ),
      EligibilityRule(
        label: 'Family Income Ceiling',
        requirement: 'Annual household income up to ₹2.5 Lakh (valid income certificate)',
      ),
      EligibilityRule(
        label: 'Minimum Attendance',
        requirement: 'At least 75% attendance verified by the host institution',
      ),
    ],
    requiredDocuments: [
      'Aadhaar Card & Active Bank Passbook (DBT seeded)',
      'Valid Annual Family Income Certificate',
      'Previous Year Marksheet & Current Fee Receipt',
      'Bonafide Student Certificate from Institution',
    ],
    examples: [
      SchemeExample(
        id: 'ex-nsp-1',
        personaTitle: 'Ananya, 1st-Year B.Sc. Student',
        locationType: 'Semi-Urban Town',
        scenario:
            'Ananya comes from a tailoring household earning ₹1.8 Lakh/year and needed support for semester fees and hostel textbooks.',
        benefitReceived: '₹14,500 tuition + ₹5,500 annual maintenance allowance',
        outcome:
            'Bookmarked the scheme in August, gathered her bonafide letter early, and received DBT funds directly in her linked savings account.',
      ),
      SchemeExample(
        id: 'ex-nsp-2',
        personaTitle: 'Karthik, ITI Electrician Trainee',
        locationType: 'Rural Block',
        scenario:
            'Karthik enrolled in a government ITI diploma and was unsure if vocational courses qualified under post-matric aid.',
        benefitReceived: 'Full course fee waiver + ₹3,200 stipend support',
        outcome:
            'Verified ITI eligibility in Savevia, got his Aadhaar seeded at the bank branch, and submitted via his institute nodal officer.',
      ),
    ],
    nextSteps: [
      ChecklistStep(
        id: 'nsp-step-1',
        stepNumber: 1,
        title: 'Complete One-Time Registration (OTR)',
        description: 'Generate your OTR ID on the National Scholarship Portal using Aadhaar e-KYC.',
        estimatedTime: '15 mins',
        tip: 'Ensure your Aadhaar mobile number is active for OTP verification.',
      ),
      ChecklistStep(
        id: 'nsp-step-2',
        stepNumber: 2,
        title: 'Collect Institute Bonafide & Fee Receipt',
        description: 'Ask your college or school office for a signed bonafide certificate with institute code.',
        estimatedTime: '1–2 days',
      ),
      ChecklistStep(
        id: 'nsp-step-3',
        stepNumber: 3,
        title: 'Upload Scanned Proofs & Submit',
        description: 'Upload clear PDFs (<200 KB) of marksheet, income certificate, and fee receipt before deadline.',
        estimatedTime: '20 mins',
        tip: 'Download the final submitted acknowledgment PDF and note your application ID.',
      ),
    ],
    applicationChannel: ApplicationChannel.online,
    officialPortalLabel: 'National Scholarship Portal (scholarships.gov.in)',
    processingWindow: '60–90 days post-institute verification',
    deadlineNote: 'Annual cycle usually closes between October and December',
    isFeatured: true,
    tags: ['scholarship', 'college', 'tuition', 'iti', 'student', 'dbt'],
    commonPitfalls: [
      'Submitting an expired income certificate from a prior financial year.',
      'Bank account not mapped for NPCI/DBT direct transfers.',
    ],
  ),
  Scheme(
    id: 'skill-apprenticeship-naps',
    title: 'National Apprenticeship & Skill Stipend',
    shortName: 'Skill Apprenticeship',
    ministry: 'Ministry of Skill Development & Entrepreneurship',
    category: SchemeCategory.employment,
    summary:
        'Connects youth and fresh graduates with paid on-the-job industrial apprenticeships while subsidizing monthly stipends.',
    benefit: BenefitSummary(
      headline: '₹6,000 – ₹9,000 monthly stipend + industry certificate',
      benefitType: 'Paid Training & Stipend',
      disbursementMode: 'Monthly Employer + Govt DBT Share',
    ),
    targetGroups: ['Student', 'Youth', 'Job Seeker', 'Urban', 'Rural'],
    eligibilityRules: [
      EligibilityRule(
        label: 'Age Bracket',
        requirement: 'Citizen aged 14 to 35 years (18+ for hazardous trades)',
      ),
      EligibilityRule(
        label: 'Qualification',
        requirement: 'Passed Class 5–12, ITI trade certificate, or diploma/degree',
      ),
    ],
    requiredDocuments: [
      'Aadhaar Card & Passport Photograph',
      'Highest Educational Qualification Certificate',
      'Bank Account Details with IFSC Code',
      'Resume / Trade Preference Profile',
    ],
    examples: [
      SchemeExample(
        id: 'ex-naps-1',
        personaTitle: 'Rohan, Class 12 Graduate Seeking Technical Work',
        locationType: 'Industrial Town',
        scenario:
            'Rohan wanted hands-on automotive service experience without paying private training institute fees.',
        benefitReceived: '₹8,000/month stipend for 12 months + NCVT certificate',
        outcome:
            'Completed his profile checklist, applied to 3 local service workshops, and converted his apprenticeship into a full-time technician role.',
      ),
      SchemeExample(
        id: 'ex-naps-2',
        personaTitle: 'Meena, Commerce Graduate Exploring Retail Ops',
        locationType: 'Urban District',
        scenario:
            'Meena needed structured billing and inventory exposure after graduation.',
        benefitReceived: '₹9,000/month stipend + recognized experience credential',
        outcome:
            'Used Savevia next steps to verify her Aadhaar-bank seeding before signing her digital apprenticeship contract.',
      ),
    ],
    nextSteps: [
      ChecklistStep(
        id: 'naps-step-1',
        stepNumber: 1,
        title: 'Register Candidate Profile',
        description: 'Create an account on the Apprenticeship India portal and verify email/mobile.',
        estimatedTime: '15 mins',
      ),
      ChecklistStep(
        id: 'naps-step-2',
        stepNumber: 2,
        title: 'Complete e-KYC & Bank Verification',
        description: 'Link Aadhaar and bank account so government stipend share routes smoothly.',
        estimatedTime: '10 mins',
      ),
      ChecklistStep(
        id: 'naps-step-3',
        stepNumber: 3,
        title: 'Apply to Nearby Verified Establishments',
        description: 'Filter opportunities by district and trade, then accept your digital offer contract.',
        estimatedTime: '30 mins',
      ),
    ],
    applicationChannel: ApplicationChannel.online,
    officialPortalLabel: 'Apprenticeship India Portal (apprenticeshipindia.gov.in)',
    processingWindow: '2–4 weeks for employer shortlisting',
    deadlineNote: 'Rolling opportunities open year-round',
    isFeatured: false,
    tags: ['job', 'apprenticeship', 'stipend', 'training', 'youth', 'skill'],
    commonPitfalls: [
      'Forgetting to accept the digital contract on the portal after interview selection.',
    ],
  ),
  Scheme(
    id: 'nmmss-merit-support',
    title: 'National Means-Cum-Merit School Grant',
    shortName: 'Merit School Grant',
    ministry: 'Department of School Education & Literacy',
    category: SchemeCategory.education,
    summary:
        'Supports meritorious students from economically modest families to prevent school dropout after Class 8 and continue through Class 12.',
    benefit: BenefitSummary(
      headline: '₹12,000 / year (₹1,000 per month) from Class 9 to 12',
      benefitType: 'Annual Merit Scholarship',
      disbursementMode: 'Direct Bank Transfer (DBT)',
    ),
    targetGroups: ['Student', 'Rural', 'Urban'],
    eligibilityRules: [
      EligibilityRule(
        label: 'School Type',
        requirement: 'Studying in Government, Government-aided, or local body school',
      ),
      EligibilityRule(
        label: 'Academic Merit',
        requirement: 'Minimum 55% in Class 7/8 and qualify state selection test',
      ),
      EligibilityRule(
        label: 'Income Limit',
        requirement: 'Parental annual income must not exceed ₹3.5 Lakh',
      ),
    ],
    requiredDocuments: [
      'Class 7 & 8 Marksheets',
      'Parental Income Certificate',
      'Student Aadhaar & Joint/Minor Bank Account',
      'School Principal Verification Letter',
    ],
    examples: [
      SchemeExample(
        id: 'ex-nmmss-1',
        personaTitle: 'Divya, Class 9 Government School Student',
        locationType: 'Rural Village',
        scenario:
            'Divya scored 78% in Class 8 and wanted steady financial backing for science guides and exam fees.',
        benefitReceived: '₹12,000 annually renewed for 4 years (₹48,000 total)',
        outcome:
            'Her parents tracked the state exam schedule via Savevia and completed annual NSP renewal on time.',
      ),
    ],
    nextSteps: [
      ChecklistStep(
        id: 'nmmss-step-1',
        stepNumber: 1,
        title: 'Confirm State NMMS Exam Window',
        description: 'Check with your school headmaster for the state SCERT application form.',
        estimatedTime: '1 day',
      ),
      ChecklistStep(
        id: 'nmmss-step-2',
        stepNumber: 2,
        title: 'Appear for MAT & SAT Selection Test',
        description: 'Take the state-level Mental Ability and Scholastic Aptitude tests.',
        estimatedTime: '1 day',
      ),
      ChecklistStep(
        id: 'nmmss-step-3',
        stepNumber: 3,
        title: 'Claim Award on NSP Portal',
        description: 'Once shortlisted, submit bank and school details on NSP for annual DBT release.',
        estimatedTime: '20 mins',
      ),
    ],
    applicationChannel: ApplicationChannel.hybrid,
    officialPortalLabel: 'State SCERT Office & NSP Portal',
    processingWindow: 'Selection results within 2–3 months of exam',
    deadlineNote: 'State test registrations typically open Aug–Oct',
    tags: ['school', 'merit', 'scholarship', 'class 9', 'dropout prevention'],
    commonPitfalls: [
      'Missing the annual renewal upload after passing Class 9, 10, or 11.',
    ],
  ),
];
