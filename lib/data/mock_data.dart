import 'package:material_ui/material_ui.dart';

import 'models.dart';

abstract final class MockData {
  static const List<HeroBanner> banners = [
    HeroBanner(
      eyebrow: 'HIGH JEWELLERY 2026',
      title: 'The Royal Polki\nHeirloom Edit',
      subtitle: 'Uncut syndicate polki framed in 22KT antique kundan & Zambian emeralds.',
      ctaLabel: 'Explore Polki',
      imageAsset: 'assets/images/hero_polki.jpg',
      targetCategory: ProductCategory.bridal,
    ),
    HeroBanner(
      eyebrow: 'DIAMOND ATELIER',
      title: 'Luminous Fire,\nModern Grace',
      subtitle: 'GIA-certified VVS1 solitaire & collar creations crafted in 18KT gold.',
      ctaLabel: 'Shop Diamonds',
      imageAsset: 'assets/images/hero_diamond.jpg',
      targetCategory: ProductCategory.necklaces,
    ),
    HeroBanner(
      eyebrow: 'SHUBH MUHURAT',
      title: 'Bridal Heritage\nCollection',
      subtitle: 'Hand-carved temple gold harams, kadas & chandbalis for timeless vows.',
      ctaLabel: 'View Bridal',
      imageAsset: 'assets/images/hero_bridal.jpg',
      targetCategory: ProductCategory.bridal,
    ),
  ];

  static const List<JewelleryProduct> products = [
    JewelleryProduct(
      id: 'p1',
      sku: 'AUR-PK-1042',
      name: 'Maharani Polki & Emerald Haram',
      subtitle: '22KT Antique Gold · Uncut Polki',
      category: ProductCategory.bridal,
      metal: MetalType.gold22k,
      weightGrams: 64.5,
      makingPercent: 18,
      stoneCharges: 145000,
      imageAsset: 'assets/images/hero_polki.jpg',
      badge: 'Bridal Icon',
      occasion: 'Wedding',
      rating: 4.9,
      reviewCount: 48,
      diamondCarats: '6.8 ct Polki',
      availableSizes: ['18 in', '20 in', '22 in'],
      availableMetals: [MetalType.gold22k, MetalType.gold18k],
      description:
          'An heirloom-grade bridal collar meticulously handcrafted by Jaipur karigars. Features hand-foiled uncut Polki diamonds, luminous emerald drops, and reverse meenakari artistry.',
    ),
    JewelleryProduct(
      id: 'p2',
      sku: 'AUR-RG-2018',
      name: 'Celeste Solitaire Pavé Ring',
      subtitle: '18KT Yellow Gold · 0.90 ct VVS1',
      category: ProductCategory.rings,
      metal: MetalType.gold18k,
      weightGrams: 4.2,
      makingPercent: 14,
      stoneCharges: 185000,
      imageAsset: 'assets/images/prod_ring.jpg',
      badge: 'Bestseller',
      occasion: 'Engagement',
      rating: 4.9,
      reviewCount: 132,
      diamondCarats: '0.90 ct EF-VVS1',
      availableSizes: ['10', '12', '14', '16', '18'],
      availableMetals: [MetalType.gold18k, MetalType.gold22k],
      description:
          'A floating cathedral-set round brilliant solitaire crowned on a razor-thin micro-pavé shank, engineered for maximum light return from every angle.',
    ),
    JewelleryProduct(
      id: 'p3',
      sku: 'AUR-NK-3081',
      name: 'Aadhya Heritage Layered Choker',
      subtitle: '22KT BIS 916 · Filigree Craft',
      category: ProductCategory.necklaces,
      metal: MetalType.gold22k,
      weightGrams: 34.8,
      makingPercent: 15,
      stoneCharges: 0,
      imageAsset: 'assets/images/prod_necklace.jpg',
      badge: 'New Arrival',
      occasion: 'Festive',
      rating: 4.8,
      reviewCount: 76,
      availableSizes: ['16 in', '18 in'],
      availableMetals: [MetalType.gold22k, MetalType.gold18k],
      description:
          'Sculpted concentric arcs of pure 22KT yellow gold finished with hand-strung filigree beads and a soft velvet tie-back for effortless bridal drape.',
    ),
    JewelleryProduct(
      id: 'p4',
      sku: 'AUR-ER-4025',
      name: 'Noor Chandbali Jhumkas',
      subtitle: '22KT Gold · South Sea Pearls',
      category: ProductCategory.earrings,
      metal: MetalType.gold22k,
      weightGrams: 16.4,
      makingPercent: 16,
      stoneCharges: 18500,
      imageAsset: 'assets/images/prod_earrings.jpg',
      badge: 'Trending',
      occasion: 'Festive',
      rating: 4.8,
      reviewCount: 94,
      availableSizes: ['Standard'],
      availableMetals: [MetalType.gold22k, MetalType.gold18k],
      description:
          'Crescent-inspired temple jhumkas adorned with natural South Sea pearl tassels and Burmese ruby cabochons, balanced for all-evening comfort.',
    ),
    JewelleryProduct(
      id: 'p5',
      sku: 'AUR-BG-5011',
      name: 'Virasat Carved Kada Set (4 Pcs)',
      subtitle: '22KT Antique Finish · Deep Relief',
      category: ProductCategory.bangles,
      metal: MetalType.gold22k,
      weightGrams: 52.0,
      makingPercent: 14,
      stoneCharges: 0,
      imageAsset: 'assets/images/prod_bangles.jpg',
      badge: 'BIS 916',
      occasion: 'Wedding',
      rating: 4.9,
      reviewCount: 61,
      availableSizes: ['2.2', '2.4', '2.6', '2.8'],
      availableMetals: [MetalType.gold22k],
      description:
          'Four deeply embossed heirloom kadas displaying lotus and peacock reliefs with an invisible screw-hinge lock for effortless wear.',
    ),
    JewelleryProduct(
      id: 'p6',
      sku: 'AUR-MG-6004',
      name: 'Saira Marquise Mangalsutra',
      subtitle: '18KT Gold · Everyday Diamonds',
      category: ProductCategory.mangalsutra,
      metal: MetalType.gold18k,
      weightGrams: 7.6,
      makingPercent: 16,
      stoneCharges: 42000,
      imageAsset: 'assets/images/prod_mangalsutra.jpg',
      badge: 'Daily Luxe',
      occasion: 'Daily Wear',
      rating: 4.7,
      reviewCount: 83,
      diamondCarats: '0.45 ct VVS2',
      availableSizes: ['16 in', '18 in'],
      availableMetals: [MetalType.gold18k, MetalType.gold22k],
      description:
          'A minimalist interpretation of tradition featuring fine black onyx beads and a contemporary marquise diamond pendant designed for desk-to-dinner elegance.',
    ),
    JewelleryProduct(
      id: 'p7',
      sku: 'AUR-DM-7012',
      name: 'Lumière Diamond Collar Suite',
      subtitle: '18KT Gold · 4.20 ct Natural Diamonds',
      category: ProductCategory.necklaces,
      metal: MetalType.gold18k,
      weightGrams: 28.4,
      makingPercent: 19,
      stoneCharges: 410000,
      imageAsset: 'assets/images/hero_diamond.jpg',
      badge: 'Limited Edition',
      occasion: 'Reception',
      rating: 5.0,
      reviewCount: 22,
      diamondCarats: '4.20 ct EF-VVS1',
      availableSizes: ['15 in', '16 in'],
      availableMetals: [MetalType.gold18k],
      description:
          'An articulated red-carpet diamond collar paired with matching pear-drop earrings, hand-set for seamless fluid movement along the collarbone.',
    ),
    JewelleryProduct(
      id: 'p8',
      sku: 'AUR-BR-8033',
      name: 'Devi Temple Bridal Haram',
      subtitle: '22KT Matte Temple Gold · Hand-Carved',
      category: ProductCategory.bridal,
      metal: MetalType.gold22k,
      weightGrams: 82.0,
      makingPercent: 17,
      stoneCharges: 36000,
      imageAsset: 'assets/images/hero_bridal.jpg',
      badge: 'Masterpiece',
      occasion: 'Wedding',
      rating: 4.9,
      reviewCount: 37,
      availableSizes: ['24 in', '26 in'],
      availableMetals: [MetalType.gold22k],
      description:
          'Sacred Nakshi temple motifs hand-chiseled in deep 22KT gold with an antique patina, accompanied by matching heirloom jhumkas.',
    ),
    JewelleryProduct(
      id: 'p9',
      sku: 'AUR-CN-9005',
      name: 'Lakshmi-Ganesh Sovereign Coin',
      subtitle: '24KT Pure 999.9 Gold · Assay Card',
      category: ProductCategory.coins,
      metal: MetalType.gold24k,
      weightGrams: 5.0,
      makingPercent: 4,
      stoneCharges: 0,
      imageAsset: 'assets/images/gold_coin.jpg',
      badge: '999.9 Pure',
      occasion: 'Gifting',
      rating: 5.0,
      reviewCount: 245,
      availableSizes: ['1 gm', '2 gm', '5 gm', '10 gm'],
      availableMetals: [MetalType.gold24k],
      description:
          'Tamper-proof CertiCard 24KT fine gold coin embossed with auspicious Lakshmi-Ganesh relief. Zero deduction lifetime buyback guarantee.',
    ),
    JewelleryProduct(
      id: 'p10',
      sku: 'AUR-SV-1009',
      name: 'Aarti Royal Silver Diya & Coin Set',
      subtitle: '999 Fine Sterling Silver · Gift Box',
      category: ProductCategory.silver,
      metal: MetalType.silver999,
      weightGrams: 185.0,
      makingPercent: 12,
      stoneCharges: 0,
      imageAsset: 'assets/images/prod_silver.jpg',
      badge: 'Festive Gift',
      occasion: 'Gifting',
      rating: 4.8,
      reviewCount: 68,
      availableSizes: ['185 gm Set', '250 gm Set'],
      availableMetals: [MetalType.silver999],
      description:
          'Hand-burnished 999 sterling silver diya lamp paired with a lotus-embossed puja coin presented in a bespoke velvet keepsake box.',
    ),
  ];

  static const List<SipPlan> sipPlans = [
    SipPlan(
      id: 'sip_11_1',
      name: 'Suvarna Bachat Yojana',
      sanskritSubtitle: '11 + 1 Gold Jewellery Plan',
      payMonths: 11,
      bonusMonths: 1,
      minMonthly: 2000,
      defaultMonthly: 5000,
      highlight: '1 Month Installment FREE',
      badge: 'MOST POPULAR',
      gradientColors: [Color(0xFF2B2316), Color(0xFF14110C)],
      benefits: [
        'Pay 11 equal monthly installments, Aurelia contributes the 12th month.',
        'Lock in bonus value towards any 22KT Gold or Bridal jewellery.',
        'Zero hidden exit charges & seamless showroom redemption.',
      ],
    ),
    SipPlan(
      id: 'sip_7_1',
      name: 'Diamond Sparkle Plan',
      sanskritSubtitle: '7 + 1 Accelerated Plan',
      payMonths: 7,
      bonusMonths: 1,
      minMonthly: 3000,
      defaultMonthly: 6000,
      highlight: 'Fastest 14.2% Effective Bonus',
      badge: 'FAST TRACK',
      gradientColors: [Color(0xFF1B5B4A), Color(0xFF0D2E25)],
      benefits: [
        'Just 7 monthly payments to unlock 1 full bonus month.',
        'Ideal for solitaire rings, mangalsutras & diamond necklaces.',
        'Complimentary annual ultrasonic cleaning & prong inspection.',
      ],
    ),
    SipPlan(
      id: 'sip_18_1',
      name: 'Dhanvriddhi Growth Plan',
      sanskritSubtitle: '18 + 1 Sovereign Coin Builder',
      payMonths: 18,
      bonusMonths: 1,
      minMonthly: 2500,
      defaultMonthly: 10000,
      highlight: 'Build Long-Term Gold Wealth',
      badge: 'WEALTH BUILDER',
      gradientColors: [Color(0xFF5A2129), Color(0xFF270E12)],
      benefits: [
        'Redeem accumulated balance in 24KT certified gold coins or bridal sets.',
        'Priority booking for festive launches & private showroom previews.',
        'Flexible top-ups & automated monthly UPI AutoPay reminders.',
      ],
    ),
  ];

  static const List<Testimonial> testimonials = [
    Testimonial(
      name: 'Ananya & Rohan Mehta',
      city: 'Ahmedabad',
      quote:
          'We locked our bridal gold rate right from the app before the festive rally and saved over ₹38,000. The Polki craftsmanship left our entire family speechless.',
      tag: 'Bridal Trousseau',
      rating: 5,
    ),
    Testimonial(
      name: 'Dr. Priya Kulkarni',
      city: 'Mumbai',
      quote:
          'The 11+1 Suvarna Bachat plan feels effortless. Seeing my live gold balance and exact price breakup builds total trust before visiting the boutique.',
      tag: 'Gold SIP Member',
      rating: 5,
    ),
    Testimonial(
      name: 'Siddharth Shah',
      city: 'Surat',
      quote:
          'Bought a 5g Lakshmi-Ganesh coin and converted my Digital Gold savings for our anniversary solitaire. Transparent making charges, zero guesswork.',
      tag: 'Digital Gold',
      rating: 5,
    ),
  ];

  static const List<FaqEntry> buyFaqs = [
    FaqEntry(
      question: 'How pure is Aurelia Digital Gold?',
      answer:
          'Every gram you purchase is backed by 24KT 999.9 fine physical gold stored in fully insured, SEBI/LBMA-grade vaults in your name.',
    ),
    FaqEntry(
      question: 'Why does the buying rate lock for 5 minutes?',
      answer:
          'Bullion prices move every few seconds. Our live lock guarantees your exact quoted rate while you confirm your purchase amount.',
    ),
    FaqEntry(
      question: 'What is the minimum purchase amount?',
      answer:
          'You can begin accumulating pure 24KT gold or 999 silver from as little as ₹100 anytime, 24×7, including Sundays and festivals.',
    ),
  ];

  static const List<FaqEntry> leaseFaqs = [
    FaqEntry(
      question: 'How does Gold Leasing earn extra yield?',
      answer:
          'You can temporarily lease your idle Digital Gold to verified jewellers to earn up to 4% extra annual weight bonus credited directly in gold grams.',
    ),
    FaqEntry(
      question: 'Is my leased gold insured?',
      answer:
          'Yes. Leased inventory carries 100% comprehensive transit and vault insurance with sovereign-grade collateral protection.',
    ),
  ];

  static const List<FaqEntry> redeemFaqs = [
    FaqEntry(
      question: 'How can customers redeem Digital Gold?',
      answer:
          'Convert your balance anytime into hallmarked jewellery at any Aurelia showroom, order insured doorstep coins, or liquidate directly to your bank.',
    ),
    FaqEntry(
      question: 'Is there any time limit for redemption?',
      answer:
          'Never. Your Digital Gold and Silver balance remains safely vaulted with zero annual storage or locker fees.',
    ),
    FaqEntry(
      question: 'What is the minimum quantity for physical coin delivery?',
      answer:
          'Doorstep insured coin delivery starts at just 0.5 gram for gold and 10 grams for sterling silver.',
    ),
  ];

  static const List<ShowroomStore> stores = [
    ShowroomStore(
      name: 'Aurelia Flagship Salon',
      city: 'Ahmedabad',
      address: 'CG Road Heritage Promenade, Navrangpura, Ahmedabad 380009',
      hours: '10:30 AM – 8:30 PM (Open All Days)',
      phone: '+91 79 4012 9160',
      distance: '2.4 km',
      isFlagship: true,
    ),
    ShowroomStore(
      name: 'Aurelia Bridal Boutique',
      city: 'Mumbai',
      address: 'Turner Road, Bandra West, Mumbai 400050',
      hours: '11:00 AM – 9:00 PM (Open All Days)',
      phone: '+91 22 6814 9160',
      distance: '4.1 km',
      isFlagship: true,
    ),
    ShowroomStore(
      name: 'Aurelia Diamond Atelier',
      city: 'Surat',
      address: 'Ghod Dod Road, Near Athwa Gate, Surat 395007',
      hours: '10:30 AM – 8:30 PM (Tue–Sun)',
      phone: '+91 261 245 9160',
      distance: '6.8 km',
      isFlagship: false,
    ),
  ];

  static const List<AppNotification> initialNotifications = [
    AppNotification(
      id: 'n1',
      title: 'Welcome Bonus Credited',
      body: '100 Jewel Coins have been added to your vault wallet for signing in.',
      timeLabel: 'Just now',
      isRead: false,
    ),
    AppNotification(
      id: 'n2',
      title: 'Gold Rate Alert · 22KT',
      body: '22KT gold opened firm today. Lock your bridal rate with Book My Gold.',
      timeLabel: '2h ago',
      isRead: false,
    ),
    AppNotification(
      id: 'n3',
      title: 'New Royal Polki Edit Live',
      body: 'Explore 18 heirloom bridal creations handcrafted for the wedding season.',
      timeLabel: 'Yesterday',
      isRead: true,
    ),
  ];

  static List<WalletTransaction> initialTransactions() => [
    WalletTransaction(
      id: 't1',
      title: 'New Registration Bonus',
      subtitle: '100 Jewel Coins credited to wallet',
      amount: 100,
      kind: TxnKind.reward,
      timestamp: DateTime.now().subtract(const Duration(minutes: 12)),
      isCredit: true,
      status: 'Credited',
    ),
    WalletTransaction(
      id: 't2',
      title: '24KT Digital Gold Purchase',
      subtitle: 'Instant Vault Credit · 0.798 g',
      amount: 10300,
      kind: TxnKind.digitalGold,
      timestamp: DateTime.now().subtract(const Duration(days: 3)),
      grams: 0.798,
    ),
    WalletTransaction(
      id: 't3',
      title: 'Suvarna Bachat (11+1)',
      subtitle: 'Installment 4 of 11 paid',
      amount: 5000,
      kind: TxnKind.sip,
      timestamp: DateTime.now().subtract(const Duration(days: 9)),
    ),
    WalletTransaction(
      id: 't4',
      title: 'Silver 999 Digital Vault',
      subtitle: 'Festive Shagun · 25.000 g',
      amount: 3995,
      kind: TxnKind.digitalGold,
      timestamp: DateTime.now().subtract(const Duration(days: 18)),
      grams: 25.0,
    ),
  ];

  static List<ActiveSip> initialActiveSips() => [
    ActiveSip(
      id: 'as1',
      planName: 'Suvarna Bachat Yojana',
      monthlyAmount: 5000,
      paidMonths: 4,
      totalMonths: 11,
      bonusMonths: 1,
      startedAt: DateTime.now().subtract(const Duration(days: 110)),
    ),
  ];
}
