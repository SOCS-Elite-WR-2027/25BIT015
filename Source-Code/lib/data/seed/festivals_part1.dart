import 'package:material_ui/material_ui.dart';

import '../models/models.dart';

/// The six discovery categories.
const List<FestivalCategory> kFestivalCategories = <FestivalCategory>[
  FestivalCategory(
    id: 'religious',
    slug: 'religious',
    nameEn: 'Religious',
    nameTa: 'மதம்',
    description: 'Poojas, temple festivals and devotional observances.',
    icon: Icons.temple_hindu_outlined,
    sortOrder: 1,
  ),
  FestivalCategory(
    id: 'harvest',
    slug: 'harvest',
    nameEn: 'Harvest',
    nameTa: 'அறுவடை',
    description: 'Thanksgiving for the crop, the rain and the land.',
    icon: Icons.grass_outlined,
    sortOrder: 2,
  ),
  FestivalCategory(
    id: 'traditional',
    slug: 'traditional',
    nameEn: 'Traditional',
    nameTa: 'பாரம்பரியம்',
    description: 'Customs that mark the Tamil calendar and family life.',
    icon: Icons.auto_awesome_outlined,
    sortOrder: 3,
  ),
  FestivalCategory(
    id: 'seasonal',
    slug: 'seasonal',
    nameEn: 'Seasonal',
    nameTa: 'பருவகாலம்',
    description: 'Observances tied to rivers, monsoon and the seasons.',
    icon: Icons.wb_sunny_outlined,
    sortOrder: 4,
  ),
  FestivalCategory(
    id: 'cultural',
    slug: 'cultural',
    nameEn: 'Cultural',
    nameTa: 'கலாச்சாரம்',
    description: 'Arts, music, dance and community celebration.',
    icon: Icons.palette_outlined,
    sortOrder: 5,
  ),
  FestivalCategory(
    id: 'regional',
    slug: 'regional',
    nameEn: 'Regional',
    nameTa: 'பிராந்தியம்',
    description: 'Celebrations famous in a particular district or region.',
    icon: Icons.map_outlined,
    sortOrder: 6,
  ),
];

/// Festival content part 1: Pongal through Vinayagar Chaturthi.
final List<Festival> kFestivalsPart1 = <Festival>[
  Festival(
    id: 'pong',
    categoryId: 'harvest',
    slug: 'pongal',
    nameEn: 'Pongal',
    nameTa: 'பொங்கல்',
    emoji: '🌾',
    colorA: 0xFF701C32,
    colorB: 0xFFD6A64F,
    isFeatured: true,
    popularity: 100,
    region: 'Tamil Nadu',
    approxMonth: 1,
    approxDay: 15,
    dateLabel: '14 - 17 January 2026',
    dateNote:
        'Thai 1 falls on 14 January every year, so the four Pongal days are stable; the date shown covers Bhogi, Thai Pongal, Mattu Pongal and Kaanum Pongal.',
    relatedIds: <String>['thaipoosam', 'tamilnewyear', 'adiperukku'],
    shortDescription:
        'The four-day Tamil harvest festival of thanksgiving to the Sun, the rain and the land.',
    introduction:
        'Pongal is a four-day harvest festival observed across Tamil Nadu in the month of Thai, in mid-January. Families cook the freshly harvested rice in a pot of milk until it boils over - the word pongal means "to boil over" - which is taken as a sign of abundance for the year ahead.',
    significance:
        'Pongal opens the Tamil month of Thai and coincides with the sun\'s northward path (Uttarayana). It is a thanksgiving to nature for the crop, the rain, the cattle and the hands that worked the field, and it is one of the few festivals that is celebrated in homes as much as in temples.',
    historicalBackground:
        'Harvest thanksgiving appears in Sangam literature, and temple inscriptions from the Chola period record gifts of grain during the Thai month. The domestic form of the festival - cooking the new rice at dawn and feeding the cattle - has been carried on in Tamil villages for centuries.',
    customs:
        'Day one is Bhogi, when old and unused belongings are set aside and the house is cleaned. Day two is Thai Pongal, the main day of cooking the new rice. Day three is Mattu Pongal, honouring cattle. Day four is Kaanum Pongal, when families go out and thank the land, the siblings and the neighbours.',
    rituals:
        'A kolam is drawn at the entrance at dawn, a fresh turmeric plant is tied around the boiling pot, and the pot is set on the fire while the household calls out "Pongalo Pongal" as the milk rises. The first cooked portion is offered to the Sun god Surya before anyone eats.',
    foods:
        'Sakkarai pongal (rice cooked with jaggery, milk and ghee), ven pongal with pepper and cumin, vadai, payasam, ripe plantain, sugarcane and a piece of turmeric root are the classic Pongal foods.',
    regionalVariations:
        'Bhogi is observed with particular enthusiasm around Chennai and in the northern districts, while Mattu Pongal is strongest in farming belts such as Thanjavur and Madurai. In neighbouring Andhra Pradesh and Karnataka the same solar day is celebrated as Sankranti.',
    celebrationGuide:
        'Clean and repaint the house before Bhogi. On Thai Pongal, wake early, draw a large kolam, cook the new rice in an open pot and offer it to the Sun. On Mattu Pongal, wash and decorate the cattle with bells and paint. On Kaanum Pongal, visit the river or beach with family and share the food.',
    facts: <String>[
      'The word "Pongal" literally means "to boil over" in Tamil.',
      'Thai Pongal always falls on 14 or 15 January because the Tamil calendar follows the solar year.',
      'Sugarcane, turmeric and the kolam are the three sights most closely tied to the festival.',
      'Mattu Pongal and Kaanum Pongal give the festival four distinct days rather than one.',
    ],
    dates: <FestivalDate>[
      FestivalDate(
        festivalId: 'pong',
        year: 2026,
        startDate: DateTime(2026, 1, 14),
        endDate: DateTime(2026, 1, 17),
        tamilMonth: 'Thai',
        notes: 'Bhogi 14 Jan, Thai Pongal 15 Jan, Mattu Pongal 16 Jan, Kaanum Pongal 17 Jan.',
      ),
    ],
  ),
  Festival(
    id: 'thaipoosam',
    categoryId: 'religious',
    slug: 'thaipoosam',
    nameEn: 'Thai Poosam',
    nameTa: 'தைப்பூசம்',
    emoji: '🔱',
    colorA: 0xFF8A2A45,
    colorB: 0xFFE3BC6A,
    popularity: 88,
    region: 'Tamil Nadu',
    approxMonth: 1,
    approxDay: 31,
    dateLabel: 'approx. 31 January 2026',
    dateNote:
        'Thai Poosam follows the Poosam star in the Tamil month of Thai, so the Gregorian date moves each year - confirm with a panchang.',
    relatedIds: <String>['pong', 'vinayagar', 'krishna'],
    shortDescription:
        'The day Lord Murugan received the divine spear from his parents to defeat the demon Soorapadman.',
    introduction:
        'Thai Poosam is dedicated to Lord Murugan and is observed on the Poosam star of the Tamil month of Thai. It recalls the day Parvati gave Murugan the vel (divine spear) so that he could defeat the demon Soorapadman.',
    significance:
        'The festival is a celebration of victory of knowledge and courage over confusion and evil. The vel symbolises the destruction of ignorance, which is why devotees take vows and fulfil them on this day.',
    historicalBackground:
        'The association of Murugan with the Poosam star is ancient in Tamil devotional tradition, and the grandest expression of the festival is the Kavadi procession at Palani and other Murugan temples, which has been documented for centuries.',
    customs:
        'Devotees fulfil vows (nerthigai) by carrying kavadi, offering milk or shaving their head. Temples decorate the flag mast (kodimaram) and hold processions in the evening.',
    rituals:
        'Abhishekam is performed on the deity with milk, sandalwood paste and rose water. Devotees pierce the skin with small vel-shaped ornaments only after a period of fasting and prayer.',
    foods:
        'Pongal and sweet pongal are offered as neivedyam, and devotees usually break their fast with prasadam such as vadai, payasam and fruit.',
    regionalVariations:
        'Palani, Thiruchendur and Swamimalai are the main centres. In Malaysia and Singapore the Thaipusam kavadi procession is a major public event.',
    celebrationGuide:
        'Fast or eat light before the visit, dress in colour (yellow and red are traditional), carry your offering to the temple and attend the evening procession. Families often combine the visit with a trip to a Murugan shrine on a hill.',
    facts: <String>[
      'Thai Poosam falls on the Poosam star of Thai, which shifts every year in the Gregorian calendar.',
      'The vel given to Murugan by Parvati is the festival\'s central symbol.',
      'Kavadi bearing is a vow of devotion, not a requirement for all devotees.',
      'The festival is widely observed by Tamil communities in Malaysia, Singapore and Sri Lanka.',
    ],
    dates: <FestivalDate>[
      FestivalDate(
        festivalId: 'thaipoosam',
        year: 2026,
        startDate: DateTime(2026, 1, 31),
        tamilMonth: 'Thai',
        notes: 'Approximate Gregorian date - lunar/star-based, verify before planning.',
      ),
    ],
  ),
  Festival(
    id: 'tamilnewyear',
    categoryId: 'traditional',
    slug: 'tamil-new-year',
    nameEn: 'Tamil New Year',
    nameTa: 'தமிழ்ப் புத்தாண்டு',
    emoji: '🌅',
    colorA: 0xFF701C32,
    colorB: 0xFF4A7A5A,
    isFeatured: true,
    popularity: 95,
    region: 'Tamil Nadu',
    approxMonth: 4,
    approxDay: 14,
    dateLabel: '14 April 2026',
    dateNote:
        'The Tamil New Year begins on Chithirai 1, which always falls on 14 or 15 April.',
    relatedIds: <String>['chithirai', 'pong', 'vijayadashami'],
    shortDescription:
        'Chithirai 1 marks the first day of the Tamil calendar year and a fresh beginning for every home.',
    introduction:
        'Tamil New Year, also called Varusha Pirappu, falls on the first day of the Tamil month of Chithirai in mid-April. It is the first day of the Tamil calendar year and is observed by families with prayer, new clothes and an auspicious first sight of the day.',
    significance:
        'The New Year marks the sun\'s entry into Aries and the start of a fresh agricultural and social cycle. It is a day for elders, for new beginnings and for setting the tone of the year ahead.',
    historicalBackground:
        'The Tamil calendar has been used to date inscriptions, temple grants and agricultural cycles for well over a thousand years, and Chithirai 1 has long been the reference point for the year in Tamil society.',
    customs:
        'On the first morning, families keep the front door open, place a tray of mango leaves and a mirror, and greet each other with "Puthandu Vazthukal". Elders are greeted first, and the panchangam (almanac) is read for the year ahead.',
    rituals:
        'After bathing and wearing new clothes, families worship at home and then at the temple. The year\'s first sight is deliberately taken of something auspicious - a mirror, a lamp, fruit or the almanac.',
    foods:
        'The New Year lunch is a specific sequence: vadai, payasam, mango pachadi, beetroot pachadi, raw mango pickle, banana, jaggery and then the main rice course. Each dish carries a wish - the sweet payasam for sweetness, the pachadi for the mix of experiences in life.',
    regionalVariations:
        'In some districts the first dish is a neem-flower pachadi to accept that the year will hold both bitter and sweet. Among Sri Lankan Tamils the day is observed with temple visits and family meals in the same way.',
    celebrationGuide:
        'Clean and decorate the house the day before. Cook the traditional lunch in the given order, visit the temple in the morning, greet elders and relatives, and read or listen to the year\'s panchangam.',
    facts: <String>[
      'Varusha Pirappu begins on Chithirai 1, which always falls on 14 or 15 April.',
      'Mango pachadi on the New Year plate is meant to hold both sweet and bitter flavours together.',
      'The Tamil calendar follows the sun, which is why the New Year date does not drift.',
      'The day is also celebrated as the New Year in Kerala, Karnataka and Andhra Pradesh as Vishu, Ugadi and Puthandu respectively.',
    ],
    dates: <FestivalDate>[
      FestivalDate(
        festivalId: 'tamilnewyear',
        year: 2026,
        startDate: DateTime(2026, 4, 14),
        tamilMonth: 'Chithirai',
        notes: 'Chithirai 1 - stable solar date, 14 or 15 April.',
      ),
    ],
  ),
  Festival(
    id: 'chithirai',
    categoryId: 'cultural',
    slug: 'chithirai-thiruvizha',
    nameEn: 'Chithirai Thiruvizha',
    nameTa: 'சித்திரைத் திருவிழா',
    emoji: '🛕',
    colorA: 0xFF9A3B55,
    colorB: 0xFFD6A64F,
    popularity: 70,
    region: 'Madurai',
    approxMonth: 4,
    approxDay: 14,
    dateLabel: 'mid-April 2026 (approx.)',
    dateNote:
        'The festival runs for about ten days from Chithirai 1; individual events fall on specific days, so check the temple programme.',
    relatedIds: <String>['tamilnewyear', 'pong', 'deepavali'],
    shortDescription:
        'Madurai\'s ten-day temple festival, ending with the celestial wedding of Meenakshi and Sundareswarar.',
    introduction:
        'Chithirai Thiruvizha is the annual festival of the Meenakshi Amman temple in Madurai, running for roughly ten days from the first day of Chithirai. It brings together two great celebrations: the wedding of Goddess Meenakshi and Lord Sundareswarar, and the journey of Lord Kallazhagar into the river.',
    significance:
        'The festival is one of the largest temple festivals in South India and expresses Madurai\'s identity as a city built around its temple. For devotees it is a chance to see the deities taken in procession through the streets they have walked for centuries.',
    historicalBackground:
        'The Meenakshi temple and its festival are recorded in the Sangam-era and later Pandyan and Nayak history of Madurai; the wedding celebration (Meenakshi Thirukalyanam) and the Kallazhagar river entry are long-established parts of the city\'s ritual calendar.',
    customs:
        'Each day has a different procession and vehicle (vahanam). The celestial wedding is performed on a fixed day, and on the final days Lord Kallazhagar travels to the Vaigai river and enters the water at night.',
    rituals:
        'Devotees watch the temple car (ther) being pulled through the streets, offer prayers at each procession, and gather in large numbers at the Vaigai river for the Theppa Thiruvizha (float festival) and Kallazhagar\'s entry.',
    foods:
        'Street food around the temple - jalebi, sundal, murukku, flavoured milk and filter coffee - is part of the experience, along with the temple\'s own prasadam.',
    regionalVariations:
        'The scale is greatest in Madurai, but similar Chithirai celebrations are held at other Amman temples across Tamil Nadu, each with local processions.',
    celebrationGuide:
        'Plan for ten days rather than one. Arrive early for the temple car day, book accommodation in Madurai in advance, wear comfortable footwear and keep hydrated in the April heat.',
    facts: <String>[
      'The festival lasts about ten days and closes with the Kallazhagar river entry at the Vaigai.',
      'Meenakshi Thirukalyanam, the celestial wedding, is the emotional centre of the festival.',
      'Madurai\'s temple car is one of the largest travelling shrine structures in the state.',
      'The Theppa Thiruvizha float festival is held on the Vaigai river during the celebration.',
    ],
    dates: <FestivalDate>[
      FestivalDate(
        festivalId: 'chithirai',
        year: 2026,
        startDate: DateTime(2026, 4, 14),
        endDate: DateTime(2026, 4, 27),
        tamilMonth: 'Chithirai',
        notes: 'Approximate ten-day span from Chithirai 1; confirm individual event dates with the temple.',
      ),
    ],
  ),
  Festival(
    id: 'adiperukku',
    categoryId: 'seasonal',
    slug: 'aadi-perukku',
    nameEn: 'Aadi Perukku',
    nameTa: 'ஆடிப்பெருக்கு',
    emoji: '🌊',
    colorA: 0xFF2E6F8E,
    colorB: 0xFFD6A64F,
    popularity: 75,
    region: 'Kaveri basin',
    approxMonth: 8,
    approxDay: 2,
    dateLabel: 'Aadi 18 - approx. 2 August 2026',
    dateNote:
        'Aadi Perukku is fixed to the 18th day of the Tamil month of Aadi, which falls in early August.',
    relatedIds: <String>['adipooram', 'pong', 'karthigai'],
    shortDescription:
        'A river festival on the 18th day of Aadi, honouring the water that feeds the Tamil countryside.',
    introduction:
        'Aadi Perukku is observed on the 18th day of the Tamil month of Aadi, when rivers are believed to swell with the monsoon. People gather at riverbanks to give thanks for the water that fills the fields and the wells.',
    significance:
        'Water is the subject of the festival. Aadi is a month of austerity and goddess worship, and Perukku - which means "rising high" - marks the moment the rivers are at their fullest and most life-giving.',
    historicalBackground:
        'Worship of rivers is ancient in Tamil tradition, and Aadi Perukku is part of a wider pattern of water festivals connected to the monsoon and to river systems such as the Kaveri, the Vaigai and the Tamiraparani.',
    customs:
        'Families travel to the nearest river, lake or tank and set out a meal on the bank. Married women offer prayers for the wellbeing of their families, and new couples often visit the water together.',
    rituals:
        'Offerings of turmeric, kumkum and flowers are placed in the water, lamps are floated, and the river itself is worshipped as the provider. Many people take a dip before praying.',
    foods:
        'The meal is cooked or packed at home and eaten on the bank: vadai, pongal, payasam, ripe fruit, and the season\'s vegetables, all shared with the family.',
    regionalVariations:
        'Along the Kaveri the festival is strongly linked to irrigation channels and temples on the river. In Chennai, marina and river outings are common, and in the south it is celebrated at the Tamiraparani.',
    celebrationGuide:
        'Reach the riverbank early, carry a packed meal and a mat, dress modestly for the prayers, and take your rubbish home with you. Weekends near the date are very crowded.',
    facts: <String>[
      'Aadi Perukku falls on the 18th day of Aadi - the 18th is an auspicious number in Tamil tradition.',
      'The name means the river "rising high" during the monsoon.',
      'The festival is essentially a thanksgiving to water rather than a temple festival.',
      'It is one of the few festivals centred on a riverbank rather than a shrine.',
    ],
    dates: <FestivalDate>[
      FestivalDate(
        festivalId: 'adiperukku',
        year: 2026,
        startDate: DateTime(2026, 8, 2),
        tamilMonth: 'Aadi',
        notes: 'Aadi 18 - Gregorian date is approximate and shifts with the Tamil month.',
      ),
    ],
  ),
  Festival(
    id: 'adipooram',
    categoryId: 'religious',
    slug: 'aadi-pooram',
    nameEn: 'Aadi Pooram',
    nameTa: 'ஆடிப்பூரம்',
    emoji: '🌺',
    colorA: 0xFF8A2A45,
    colorB: 0xFFE8C987,
    popularity: 72,
    region: 'Tamil Nadu',
    approxMonth: 8,
    approxDay: 4,
    dateLabel: 'Aadi 20 - approx. 4 August 2026',
    dateNote:
        'Aadi Pooram is the 20th day of the Tamil month of Aadi; the Gregorian date shifts slightly each year.',
    relatedIds: <String>['adiperukku', 'navaratri', 'saraswati'],
    shortDescription:
        'The day of Goddess Andal, celebrated with songs, flowers and prayers for marriage and family wellbeing.',
    introduction:
        'Aadi Pooram falls on the 20th day of Aadi and honours Andal, the poet-saint of Srivilliputhur. It is a festival of flowers, songs and prayers, especially for young women and for families hoping for a good marriage.',
    significance:
        'The month of Aadi belongs to the goddesses, and Aadi Pooram is its most widely observed day. Devotees sing the Tiruppavai and Nachiyar Tirumoli and seek Andal\'s blessing for a happy household.',
    historicalBackground:
        'Andal is traditionally regarded as the only female alvar poet of Sri Vaishnavism, and her two works are recited across Tamil Nadu. Aadi Pooram grew around the annual worship of Andal at Srivilliputhur and spread to Amman temples everywhere.',
    customs:
        'Temples decorate the deity with flowers and hold a special alankaram. Young women pray for a suitable partner, and families exchange Aadi Pooram gifts, notably the traditional pair of glass bangles.',
    rituals:
        'The Tiruppavai is recited, the deity is bathed and dressed in flowers, and offerings of fruit, flowers and pongal are made. Many households keep a small shrine for Andal for the day.',
    foods:
        'Sakkarai pongal, vadai, payasam and seasonal fruit such as jackfruit and mango are offered and shared.',
    regionalVariations:
        'Srivilliputhur is the main centre, but every Amman temple observes the day. In many districts it is the occasion for the yearly gift of bangles to daughters and daughters-in-law.',
    celebrationGuide:
        'Visit an Amman temple early, wear new or festive clothes, offer flowers and recite or listen to the Tiruppavai, and share food and bangles with the women of the family.',
    facts: <String>[
      'Aadi Pooram marks the 20th day of the Tamil month of Aadi.',
      'Glass bangles are the signature Aadi Pooram gift in Tamil households.',
      'The Tiruppavai, Andal\'s thirty verses, is recited on this day.',
      'The festival belongs to the goddesses - Aadi is considered an auspicious month for Amman worship.',
    ],
    dates: <FestivalDate>[
      FestivalDate(
        festivalId: 'adipooram',
        year: 2026,
        startDate: DateTime(2026, 8, 4),
        tamilMonth: 'Aadi',
        notes: 'Aadi 20 - approximate Gregorian date.',
      ),
    ],
  ),
  Festival(
    id: 'vinayagar',
    categoryId: 'religious',
    slug: 'vinayagar-chaturthi',
    nameEn: 'Vinayagar Chaturthi',
    nameTa: 'விநாயகர் சதுர்த்தி',
    emoji: '🐘',
    colorA: 0xFF701C32,
    colorB: 0xFFE3BC6A,
    isFeatured: true,
    popularity: 92,
    region: 'Tamil Nadu',
    approxMonth: 8,
    approxDay: 16,
    dateLabel: 'approx. 16 August 2026',
    dateNote:
        'Vinayagar Chaturthi falls on the fourth day of the bright fortnight of the month Aavani/Purattasi; the date shifts every year.',
    relatedIds: <String>['krishna', 'thaipoosam', 'navaratri'],
    shortDescription:
        'The birthday of Lord Ganesha, observed with clay idols, modak and ten days of pooja.',
    introduction:
        'Vinayagar Chaturthi celebrates the birth of Lord Ganesha, the remover of obstacles, on the fourth day of the bright lunar fortnight. Homes and public pandals set up clay idols of Ganesha for a few days of prayer before the immersion.',
    significance:
        'Ganesha is invoked before every new beginning, so his birthday is a day for starting work, signing documents and praying for success. The festival also draws neighbourhoods together through shared pandals and processions.',
    historicalBackground:
        'The public, community form of the festival became widespread in Maharashtra in the nineteenth century and spread through Indian cities; in Tamil Nadu it has long been observed in homes, and public celebration has grown steadily in the last few decades.',
    customs:
        'A clay Ganesha is placed at home or in a pandal, offered modak and durva grass every day, and immersed in water on the final day. Homes keep the door open and welcome visitors to see the idol.',
    rituals:
        'The pooja includes the offering of 21 modak or laddu, durva grass, red flowers and a lamp. Ganesh Panchasratram or Vakratunda Mahakaya is recited, and the immersion is accompanied by songs.',
    foods:
        'Modak and kozhukattai are the signature sweets, along with sundal, vadai, payasam and banana offered as naivedyam.',
    regionalVariations:
        'In Tamil Nadu the festival is often marked with music and drama in public pandals, and in Chennai the eco-friendly clay idols have become a point of public emphasis.',
    celebrationGuide:
        'Buy a clay idol rather than one with painted chemical immersion. Set it up on a clean platform, offer a lamp and a sweet each day, and choose an immersion spot or a community tank arranged by your area.',
    facts: <String>[
      'The festival falls on Vinayaka Chaturthi, the fourth day of the bright fortnight.',
      'Modak - and in Tamil Nadu kozhukattai - is Ganesha\'s favourite offering.',
      'Durva grass with three blades is considered especially sacred to Ganesha.',
      'Clay idols dissolve in water; painted and plaster-of-Paris idols do not.',
    ],
    dates: <FestivalDate>[
      FestivalDate(
        festivalId: 'vinayagar',
        year: 2026,
        startDate: DateTime(2026, 8, 16),
        tamilMonth: 'Aavani',
        notes: 'Lunar date - approximate Gregorian date for 2026, verify with a panchang.',
      ),
    ],
  ),
];
