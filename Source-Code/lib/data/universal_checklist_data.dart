import '../models/checklist_item.dart';

/// Universal document & portal readiness items helpful for nearly all citizen schemes.
const List<ReadinessChecklistItem> universalReadinessItems = [
  ReadinessChecklistItem(
    id: 'univ-aadhaar-mobile',
    title: 'Link active mobile number to Aadhaar',
    subtitle: 'Required for instant e-KYC and OTP logins on government portals.',
    categoryLabel: 'Identity',
  ),
  ReadinessChecklistItem(
    id: 'univ-bank-dbt',
    title: 'Confirm NPCI / DBT seeding on bank account',
    subtitle: 'Ensures scholarships and subsidies reach your preferred savings account.',
    categoryLabel: 'Banking',
  ),
  ReadinessChecklistItem(
    id: 'univ-income-cert',
    title: 'Renew current-year Income Certificate',
    subtitle: 'Most welfare and scholarship portals require a certificate issued within 6–12 months.',
    categoryLabel: 'Certificates',
  ),
  ReadinessChecklistItem(
    id: 'univ-residence-ration',
    title: 'Verify Ration Card / Residence Proof details',
    subtitle: 'Check that family member spellings match Aadhaar across documents.',
    categoryLabel: 'Family Proof',
  ),
  ReadinessChecklistItem(
    id: 'univ-digilocker-pdfs',
    title: 'Save clean PDF scans (<200 KB) of key IDs',
    subtitle: 'Keep legible PDFs of Aadhaar, passbook front page, and marksheets ready offline.',
    categoryLabel: 'Digital Prep',
  ),
  ReadinessChecklistItem(
    id: 'univ-acknowledgment',
    title: 'Store application receipt & reference number',
    subtitle: 'Always save the submission acknowledgment PDF for status tracking.',
    categoryLabel: 'Tracking',
  ),
];
