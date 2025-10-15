import '../models/guide_post.dart';

/// Seed data (replace/extend with API later)
final List<GuidePost> kGuidePostsData = <GuidePost>[
  // ───────── Europe ─────────
  GuidePost(
    id: 'de-visa-2025',
    country: 'Germany',
    continent: 'Europe',
    title: 'Germany Skilled Worker Visa: Complete Checklist (2025)',
    excerpt:
    'All documents you need for the new points-based pathway: contracts, qualifications, insurance, and proof of funds.',
    heroImage:
    'https://images.unsplash.com/photo-1470938017644-581bd9737a31?q=80&w=1200&auto=format&fit=crop',
    tags: const ['Visas', 'Documents'],
    readMinutes: 7,
    publishedAt: DateTime.utc(2025, 10, 7, 9, 0, 0),
    isTop: true,
    isFeatured: true,
  ),
  GuidePost(
    id: 'uk-proof-funds',
    country: 'United Kingdom',
    continent: 'Europe',
    title: 'Proof of Funds for UK Work Routes: How Much & How to Show It',
    excerpt:
    'Exact bank balance rules, statement formats, and what to avoid so your application isn’t delayed.',
    heroImage:
    'https://images.unsplash.com/photo-1470938017644-581bd9737a31?q=80&w=1200&auto=format&fit=crop',
    tags: const ['Finance', 'Visas'],
    readMinutes: 4,
    publishedAt: DateTime.utc(2025, 9, 28, 8, 0, 0),
    isTop: false,
    isFeatured: false,
  ),
  GuidePost(
    id: 'ie-pcc',
    country: 'Ireland',
    continent: 'Europe',
    title: 'Ireland Critical Skills: Police Clearance & Document Apostille',
    excerpt:
    'Step-by-step for police clearance, apostille/legalisation, and timing before your visa appointment.',
    heroImage:
    'https://images.unsplash.com/photo-1566125882238-1a3f88fb9b5b?q=80&w=1200&auto=format&fit=crop',
    tags: const ['Documents', 'Visas'],
    readMinutes: 6,
    publishedAt: DateTime.utc(2025, 9, 20, 9, 0, 0),
    isTop: false,
    isFeatured: true,
  ),

  // ───────── North America ─────────
  GuidePost(
    id: 'ca-ielts',
    country: 'Canada',
    continent: 'North America',
    title: 'IELTS vs CELPIP: Which English Test for Canada Work Permits?',
    excerpt:
    'We compare formats, scoring, availability, and which pathways prefer each test so you can pick confidently.',
    heroImage:
    'https://images.unsplash.com/photo-1519681393784-d120267933ba?q=80&w=1200&auto=format&fit=crop',
    tags: const ['Language', 'Visas'],
    readMinutes: 5,
    publishedAt: DateTime.utc(2025, 10, 4, 10, 0, 0),
    isTop: true,
    isFeatured: false,
  ),
  GuidePost(
    id: 'us-h1b-docs',
    country: 'United States',
    continent: 'North America',
    title: 'H-1B Prep: Degrees, LCA, and Specialty Occupation Proof',
    excerpt:
    'What must be in your application packet: transcripts, experience letters, LCA, and SOC code alignment.',
    heroImage:
    'https://images.unsplash.com/photo-1520962910434-c0eaf88504f2?q=80&w=1200&auto=format&fit=crop',
    tags: const ['Visas', 'Documents'],
    readMinutes: 8,
    publishedAt: DateTime.utc(2025, 9, 22, 9, 0, 0),
    isTop: false,
    isFeatured: true,
  ),

  // ───────── Asia ─────────
  GuidePost(
    id: 'jp-health',
    country: 'Japan',
    continent: 'Asia',
    title: 'Japan Health Checks & Insurance for New Hires',
    excerpt:
    'From pre-employment medicals to residence card enrollment—your first-month health to-do list.',
    heroImage:
    'https://images.unsplash.com/photo-1536098561742-ca998e48cbcc?q=80&w=1200&auto=format&fit=crop',
    tags: const ['Healthcare', 'Documents'],
    readMinutes: 6,
    publishedAt: DateTime.utc(2025, 9, 30, 12, 0, 0),
    isTop: false,
    isFeatured: true,
  ),
  GuidePost(
    id: 'ae-offer-legalisation',
    country: 'United Arab Emirates',
    continent: 'Asia',
    title: 'UAE Work Visa: Degree Attestation & Offer Letter Legalisation',
    excerpt:
    'Where to attest, timelines, and common issues for degree/legalisation before UAE entry permit.',
    heroImage:
    'https://images.unsplash.com/photo-1506197603052-3cc9c3a201bd?q=80&w=1200&auto=format&fit=crop',
    tags: const ['Documents', 'Visas'],
    readMinutes: 6,
    publishedAt: DateTime.utc(2025, 10, 1, 8, 0, 0),
    isTop: false,
    isFeatured: false,
  ),

  // ───────── Africa ─────────
  GuidePost(
    id: 'za-medical',
    country: 'South Africa',
    continent: 'Africa',
    title: 'South Africa Critical Skills: Medicals & Radiology Guide',
    excerpt:
    'Clinic types, cost ranges, and what needs to be stamped for your submission.',
    heroImage:
    'https://images.unsplash.com/photo-1544989164-31dc3c645987?q=80&w=1200&auto=format&fit=crop',
    tags: const ['Healthcare', 'Documents'],
    readMinutes: 5,
    publishedAt: DateTime.utc(2025, 9, 18, 9, 0, 0),
    isTop: false,
    isFeatured: false,
  ),
  GuidePost(
    id: 'gh-bank-statements',
    country: 'Ghana',
    continent: 'Africa',
    title: 'Bank Statements for Work Visas: Ghana-Specific Formatting',
    excerpt:
    'How to request stamped statements and reference letters that pass verification abroad.',
    heroImage:
    'https://images.unsplash.com/photo-1500530855697-b586d89ba3ee?q=80&w=1200&auto=format&fit=crop',
    tags: const ['Finance', 'Documents'],
    readMinutes: 4,
    publishedAt: DateTime.utc(2025, 9, 15, 9, 0, 0),
    isTop: false,
    isFeatured: true,
  ),

  // ───────── Oceania ─────────
  GuidePost(
    id: 'au-skill-assessment',
    country: 'Australia',
    continent: 'Oceania',
    title: 'Australia Skill Assessment: Picking the Right Assessing Authority',
    excerpt:
    'ACS, Engineers Australia, VETASSESS & more—what evidence each prefers and how to avoid rework.',
    heroImage:
    'https://images.unsplash.com/photo-1506973035872-a4ec16b8e8d3?q=80&w=1200&auto=format&fit=crop',
    tags: const ['Documents', 'Visas'],
    readMinutes: 7,
    publishedAt: DateTime.utc(2025, 9, 26, 8, 0, 0),
    isTop: false,
    isFeatured: false,
  ),
  GuidePost(
    id: 'nz-health-insurance',
    country: 'New Zealand',
    continent: 'Oceania',
    title: 'NZ Accredited Employer Work Visa: Health & Insurance Basics',
    excerpt:
    'Chest X-ray, panel physicians, and when to arrange private cover vs. public eligibility.',
    heroImage:
    'https://images.unsplash.com/photo-1502786129293-79981df4e689?q=80&w=1200&auto=format&fit=crop',
    tags: const ['Healthcare', 'Visas'],
    readMinutes: 5,
    publishedAt: DateTime.utc(2025, 9, 24, 8, 0, 0),
    isTop: false,
    isFeatured: true,
  ),

  // ───────── South America ─────────
  GuidePost(
    id: 'br-digital-nomad',
    country: 'Brazil',
    continent: 'South America',
    title: 'Brazil Digital Nomad / Remote Work Visa: Proof of Income',
    excerpt:
    'Income thresholds, insurance requirements, and consulate-by-consulate quirks.',
    heroImage:
    'https://images.unsplash.com/photo-1507003211169-0a1dd7228f2d?q=80&w=1200&auto=format&fit=crop',
    tags: const ['Finance', 'Visas'],
    readMinutes: 4,
    publishedAt: DateTime.utc(2025, 9, 12, 9, 0, 0),
    isTop: false,
    isFeatured: false,
  ),
  GuidePost(
    id: 'ar-police-clearance',
    country: 'Argentina',
    continent: 'South America',
    title: 'Argentina Work Permit: Police Clearance & Legal Translations',
    excerpt:
    'How to obtain antecedentes penales and manage sworn translations for consular filings.',
    heroImage:
    'https://images.unsplash.com/photo-1502139214984-164d3f1b3976?q=80&w=1200&auto=format&fit=crop',
    tags: const ['Documents', 'Visas'],
    readMinutes: 6,
    publishedAt: DateTime.utc(2025, 9, 10, 9, 0, 0),
    isTop: false,
    isFeatured: true,
  ),
];
