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
    'https://thekoalanews.com/wp-content/uploads/2025/02/German-Visa.jpg',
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
    'https://proofoffunds.com/wp-content/uploads/2021/09/how-do-i-show-proof-of-funds.jpg',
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
    'https://static.pw.live/5eb393ee95fab7468a79d189/GLOBAL_CMS/3a0a3387-1227-4ec3-9f3f-fb528e4190cc.webp',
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
    'https://www.nihanglaw.ca/wp-content/uploads/2025/02/English-Test-Options.png',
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
    'https://www.spectrumlaw.net.au/wp-content/uploads/2021/07/ProcessServerInner.jpg',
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
    'https://japanhealthonline.com/en/wp/wp-content/uploads/2024/11/informa24_09_26_0010-scaled.jpg',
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
    'https://www.fjsolicitors.co.uk/wp-content/uploads/2022/12/drafting-legal-documents-scaled-1200x900.jpg',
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
    'https://www.praktischarzt.de/wp-content/uploads/2023/03/Becoming-a-medical-doctor-or-physician-in-Germany.jpg',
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
    'https://www.gnbcc.net/Pix/News/2025-07-18_0_money.png',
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
    'https://media.licdn.com/dms/image/v2/D5612AQFaBgy-dXnl2w/article-cover_image-shrink_720_1280/article-cover_image-shrink_720_1280/0/1678739634202?e=2147483647&v=beta&t=adDA4HVt06TzLfN1lfD5RVdR-7CI_PtG4Dk47tok5e0',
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
    'https://i.ytimg.com/vi/arCpaGv78n4/sddefault.jpg',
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
    'https://techfinancials.co.za/wp-content/uploads/2023/07/future-of-work-in-South-Africa.png',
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
    'https://www.alhamd.ae/wp-content/uploads/2025/05/dubai-police-clearance-certificate-verification-process-uae.jpg-768x512.png',
    tags: const ['Documents', 'Visas'],
    readMinutes: 6,
    publishedAt: DateTime.utc(2025, 9, 10, 9, 0, 0),
    isTop: false,
    isFeatured: true,
  ),
];
