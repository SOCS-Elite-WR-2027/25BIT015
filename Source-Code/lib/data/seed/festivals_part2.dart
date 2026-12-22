import '../models/models.dart';

/// Festival content part 2: Krishna Jayanthi through Vaikunta Ekadasi.
final List<Festival> kFestivalsPart2 = <Festival>[
  Festival(
    id: 'krishna',
    categoryId: 'religious',
    slug: 'krishna-jayanthi',
    nameEn: 'Krishna Jayanthi',
    nameTa: 'கிருஷ்ண ஜெயந்தி',
    emoji: '🦚',
    colorA: 0xFF1F4B6E,
    colorB: 0xFFD6A64F,
    popularity: 84,
    region: 'Tamil Nadu',
    approxMonth: 9,
    approxDay: 4,
    dateLabel: 'approx. 4 September 2026',
    dateNote:
        'Krishna Jayanthi (Gokulashtami) falls on Ashtami tithi with Rohini star in the month of Aavani; the Gregorian date moves yearly.',
    relatedIds: <String>['vinayagar', 'vaikunta', 'deepavali'],
    shortDescription:
        'The joyous birthday of Lord Krishna, celebrated with tiny footprints at home, butter and savoury snacks.',
    introduction:
        'Krishna Jayanthi, also known as Gokulashtami or Janmashtami in Tamil Nadu, marks the birth of Lord Krishna. Homes welcome the infant Krishna by drawing small footprints with rice flour paste from the doorstep right into the pooja room.',
    significance:
        'The festival celebrates devotion, playfulness and the protection of dharma. For families with children, it is especially warm and lively, with little ones dressed up as Krishna or Radha.',
    historicalBackground:
        'Devotion to Krishna (Kannan) runs deep in Tamil Vaishnava literature, particularly in the hymns of Periyalvar, Andal and the Divya Prabandham. Household celebrations featuring seedai and murukku are well-established across Tamil Nadu.',
    customs:
        'In the morning, families draw rice-flour footprints (Krishnan kaal) leading from the entrance to the altar. Young children are dressed as little Krishna with a peacock feather and flute. Prayers are usually performed in the evening around moonrise.',
    rituals:
        'A lamp is lit before an image of infant Krishna. Homemade snacks, butter, curd, flattened rice (aval) and fruits are offered as naivedyam, and hymns from the Divya Prabandham or Bhagavatam are recited.',
    foods:
        'Uppu seedai, vella seedai, thattai, murukku, butter with sugar, aval payasam and freshly churned curd are traditional Krishna Jayanthi offerings.',
    regionalVariations:
        'In some temples, especially Guruvayur-influenced shrines and parts of Chennai and Tirunelveli, uriadi (breaking a pot of curd hung high) is organised as a community game.',
    celebrationGuide:
        'Clean the home and prepare rice-flour batter for drawing tiny footprints. Make simple snacks like aval and seedai in the afternoon, decorate the pooja altar with jasmine and a peacock feather, and offer evening prayers.',
    facts: <String>[
      'Rice-flour baby footprints drawn from the front door symbolise Krishna walking into the home.',
      'Sweet and savoury seedai are the hallmark Tamil snacks for Gokulashtami.',
      'The festival follows the lunar Ashtami tithi and Rohini nakshatra, so dates shift every year.',
      'Children across Tamil Nadu are commonly dressed in silk dhotis and peacock crowns for the day.',
    ],
    dates: <FestivalDate>[
      FestivalDate(
        festivalId: 'krishna',
        year: 2026,
        startDate: DateTime(2026, 9, 4),
        tamilMonth: 'Aavani',
        notes: 'Lunar date (Ashtami/Rohini) - verify with a local panchang.',
      ),
    ],
  ),
  Festival(
    id: 'navaratri',
    categoryId: 'cultural',
    slug: 'navaratri',
    nameEn: 'Navaratri',
    nameTa: 'நவராத்திரி',
    emoji: '🪔',
    colorA: 0xFF701C32,
    colorB: 0xFFB85C38,
    isFeatured: true,
    popularity: 90,
    region: 'Tamil Nadu',
    approxMonth: 10,
    approxDay: 11,
    dateLabel: 'approx. 11 - 19 October 2026',
    dateNote:
        'Navaratri spans nine nights following Mahalaya Amavasya in Purattasi/Aippasi; confirm exact lunar start and end dates each year.',
    relatedIds: <String>['saraswati', 'vijayadashami', 'adipooram'],
    shortDescription:
        'Nine nights honouring Durga, Lakshmi and Saraswati, celebrated in Tamil homes with colourful Golu doll displays.',
    introduction:
        'Navaratri ("nine nights") is dedicated to the three forms of the Divine Feminine: Durga (strength) for the first three nights, Lakshmi (prosperity) for the next three, and Saraswati (wisdom) for the final three. In Tamil Nadu its signature feature is Bommai Golu — stepped arrangements of traditional clay dolls.',
    significance:
        'Golu brings neighbours together across generations. Each doll tells a story from epics, village life or nature, preserving craft traditions and turning homes into welcoming cultural salons for nine evenings.',
    historicalBackground:
        'The Golu (Kolu) tradition flourished in South Indian courts and households during the Vijayanagara and Nayak periods and remains strongest across Tamil Nadu, Karnataka and Andhra Pradesh.',
    customs:
        'Families set up an odd number of steps (usually 5, 7 or 9) covered in cloth, arranging Marapachi dolls at the top alongside deities, saints and everyday scenes. Friends and relatives are invited every evening to sing and exchange thamboolam (betel leaves, turmeric, kumkum, fruit and a small gift).',
    rituals:
        'Each evening a lamp is lit, Lalitha Sahasranamam or devotional songs are sung, a different variety of sundal is offered, and guests receive thamboolam before leaving.',
    foods:
        'Nine different varieties of sundal (spiced boiled legumes such as chickpeas, green gram, peanuts, black-eyed peas and sweet corn) are prepared across the nine days, alongside sweet pongal and payasam.',
    regionalVariations:
        'In Madurai, Thanjavur and Mylapore (Chennai), elaborate Golu displays are a neighbourhood highlight. In northern India the same nine nights are marked with Garba or Ramlila.',
    celebrationGuide:
        'Plan your Golu steps a week ahead and unpack clay dolls carefully. Prepare a simple legume sundal each evening, keep thamboolam bags ready for visitors, and encourage children to share songs or stories.',
    facts: <String>[
      'Golu steps are almost always arranged in odd numbers: 3, 5, 7, 9 or 11.',
      'Traditional Marapachi wooden dolls are often passed down through families as heirlooms.',
      'Serving a different sundal each day makes protein-rich legumes the star of Navaratri.',
      'The festival concludes on the tenth day, Vijayadashami.',
    ],
    dates: <FestivalDate>[
      FestivalDate(
        festivalId: 'navaratri',
        year: 2026,
        startDate: DateTime(2026, 10, 11),
        endDate: DateTime(2026, 10, 19),
        tamilMonth: 'Purattasi / Aippasi',
        notes: 'Nine lunar nights - confirm exact dates with a panchang.',
      ),
    ],
  ),
  Festival(
    id: 'saraswati',
    categoryId: 'traditional',
    slug: 'saraswati-pooja',
    nameEn: 'Saraswati Pooja',
    nameTa: 'சரஸ்வதி பூஜை',
    emoji: '📚',
    colorA: 0xFF5D3A6A,
    colorB: 0xFFE8C987,
    popularity: 86,
    region: 'Tamil Nadu',
    approxMonth: 10,
    approxDay: 19,
    dateLabel: 'approx. 19 October 2026',
    dateNote:
        'Observed on Mahanavami, the ninth day of Navaratri; date depends on the lunar calendar.',
    relatedIds: <String>['navaratri', 'vijayadashami', 'adipooram'],
    shortDescription:
        'The ninth day of Navaratri, honouring Goddess Saraswati, books, musical instruments and the tools of every trade (Ayudha Pooja).',
    introduction:
        'Saraswati Pooja falls on the ninth day (Mahanavami) of Navaratri and is celebrated alongside Ayudha Pooja. Students place their books and instruments before the goddess of learning, while workshops, offices and homes clean and bless the tools that support their livelihood.',
    significance:
        'The day expresses gratitude for knowledge, skill and honest work. Setting aside books and tools for a day reminds everyone that tools and learning deserve respect, not merely use.',
    historicalBackground:
        'Worship of tools (Ayudha Pooja) and knowledge (Saraswati Pooja) is deeply woven into Tamil artisan, agricultural and scholarly traditions, documented across southern India for centuries.',
    customs:
        'Books, notebooks, pens, laptops, musical instruments, kitchen appliances and vehicles are cleaned, dotted with sandalwood and kumkum, and garlanded with flowers and mango leaves. On this day people pause studying or operating heavy tools.',
    rituals:
        'Items are placed neatly before an image of Saraswati. A lamp is lit, flowers are offered, and traditional snacks like puffed rice (pori) and roasted gram are presented as naivedyam.',
    foods:
        'Pori (puffed rice), pottukadalai (roasted gram), kadalai (peanuts), sundal, vadai, payasam and sweet aval are commonly offered and shared.',
    regionalVariations:
        'In industrial hubs like Coimbatore and Chennai, factories and vehicle owners decorate machines and buses prominently with banana stems, mango leaves and white pumpkin.',
    celebrationGuide:
        'Tidy your study desk, workspace and tools the day before. Apply a small sandalwood and kumkum dot, offer a simple prayer with pori and fruit, and keep the items undisturbed until the following morning (Vijayadashami).',
    facts: <String>[
      'Ayudha Pooja honours the tools of every profession — from ploughs and looms to laptops and pens.',
      'Puffed rice (pori) and roasted gram are the classic Saraswati Pooja offerings.',
      'In Tamil Nadu, many families avoid reading or working with the blessed tools until Vijayadashami morning.',
      'Banana stalks tied to pillars and shopfronts are a familiar festive sight across the state.',
    ],
    dates: <FestivalDate>[
      FestivalDate(
        festivalId: 'saraswati',
        year: 2026,
        startDate: DateTime(2026, 10, 19),
        tamilMonth: 'Aippasi',
        notes: 'Mahanavami (lunar date) - verify with a local panchang.',
      ),
    ],
  ),
  Festival(
    id: 'vijayadashami',
    categoryId: 'traditional',
    slug: 'vijayadashami',
    nameEn: 'Vijayadashami',
    nameTa: 'விஜயதசமி',
    emoji: '✨',
    colorA: 0xFF701C32,
    colorB: 0xFFD6A64F,
    popularity: 85,
    region: 'Tamil Nadu',
    approxMonth: 10,
    approxDay: 20,
    dateLabel: 'approx. 20 October 2026',
    dateNote:
        'Falls on the tenth day (Dashami) immediately after Navaratri; verify lunar timing with a panchang.',
    relatedIds: <String>['saraswati', 'navaratri', 'tamilnewyear'],
    shortDescription:
        'The auspicious tenth day marking the victory of good over evil and the ideal day to begin learning new arts and skills.',
    introduction:
        'Vijayadashami concludes the Navaratri celebrations on the tenth day. Across Tamil Nadu, it is regarded as one of the most auspicious mornings to begin a child\'s formal education (Vidyarambham), start music or dance classes, or launch a new endeavour.',
    significance:
        'Victory here means clarity over ignorance and goodness over arrogance. The day carries a gentle forward-looking energy — taking up the blessed books and tools again with renewed purpose.',
    historicalBackground:
        'Vijayadashami has been celebrated across India for centuries, combining traditions of the Goddess\'s victory with the beginning of learning and seasonal renewal.',
    customs:
        'Families perform a brief morning prayer before retrieving the books and instruments kept for Saraswati Pooja. Parents guide young children to trace the first letters of the Tamil alphabet in a tray of raw rice (Ezhutharivithal / Vidyarambham).',
    rituals:
        'After morning prayers, students read a few lines from their textbooks, musicians play a short piece and artisans start their tools ceremonially. In the evening, one doll from the Golu is gently laid down (Padi Irukku) to mark the close of Navaratri.',
    foods:
        'Sweet pongal, payasam, sundal and simple festive lunches are prepared before packing away the Golu dolls.',
    regionalVariations:
        'Schools, Bharatanatyam academies and Carnatic music teachers across Tamil Nadu hold special new-student enrolments on this morning. In Mysuru and northern India, grand processions or Dussehra celebrations take place.',
    celebrationGuide:
        'Wake early, complete a brief prayer before the study desk or altar, read or practise something meaningful for a few minutes, and symbolically close Golu in the evening before storing the dolls carefully for next year.',
    facts: <String>[
      'Vidyarambham — tracing first letters in raw rice — is a cherished Vijayadashami milestone for young children.',
      'Classical music and dance classes across Tamil Nadu commonly open new batches on this day.',
      'Laying one Golu doll gently on its side in the evening traditionally closes Navaratri.',
      'It is considered one of the most auspicious mornings to begin any new learning journey.',
    ],
    dates: <FestivalDate>[
      FestivalDate(
        festivalId: 'vijayadashami',
        year: 2026,
        startDate: DateTime(2026, 10, 20),
        tamilMonth: 'Aippasi',
        notes: 'Dashami lunar date - approximate for 2026, confirm with a panchang.',
      ),
    ],
  ),
  Festival(
    id: 'deepavali',
    categoryId: 'cultural',
    slug: 'deepavali',
    nameEn: 'Deepavali',
    nameTa: 'தீபாவளி',
    emoji: '🎇',
    colorA: 0xFF701C32,
    colorB: 0xFFE3BC6A,
    isFeatured: true,
    popularity: 99,
    region: 'Tamil Nadu',
    approxMonth: 11,
    approxDay: 8,
    dateLabel: 'approx. 8 November 2026',
    dateNote:
        'Observed on Naraka Chaturdashi in the Tamil month of Aippasi (new-moon eve); lunar date shifts each year.',
    relatedIds: <String>['karthigai', 'navaratri', 'pong'],
    shortDescription:
        'The festival of lights celebrating the triumph of light over darkness, marked with dawn oil baths, new clothes and sweets.',
    introduction:
        'Deepavali (meaning "row of lamps") is one of the grandest festivals celebrated in Tamil Nadu. Falling on Naraka Chaturdashi in the Tamil month of Aippasi, Tamil Deepavali begins long before sunrise with a ceremonial sesame-oil bath, new clothes, heartfelt greetings, rows of glowing lamps and plates of homemade sweets and snacks.',
    significance:
        'Deepavali marks the triumph of light over darkness, wisdom over ignorance and goodness over arrogance. In Tamil tradition it recalls Lord Krishna defeating Narakasura, who asked that the day be remembered with joy and lamps rather than sorrow.',
    historicalBackground:
        'Deepavali traditions have been celebrated across India for centuries and recorded in historical travel accounts and literature. In Tamil Nadu, the early-morning oil bath ("Ganga Snanam") gives the festival its distinctive rhythm compared to northern celebrations.',
    customs:
        'Celebrations begin before dawn with the question "Ganga Snanam aacha?" ("Have you taken the sacred bath?"). New clothes are kept beside the lamp the previous night, blessed with a dot of turmeric and kumkum, and worn after the bath. Elders bless younger family members, and neighbours exchange boxes of homemade sweets and savouries.',
    rituals:
        'Warm sesame oil (nallennai) with pepper and cumin is applied to the head before a warm bath at dawn (commonly called Ganga Snanam). Families wear new clothes, light the brass vilakku and clay agal lamps, offer sweets and Deepavali marundhu (digestive herbal sweet), and visit elders.',
    foods:
        'Traditional Deepavali sweets include Mysore pak, laddu, adhirasam, badusha, jangiri and halwa. Classic savoury snacks include butter murukku, mullu murukku, ribbon pakoda, omapodi, mixture and thattai. Many Tamil homes also prepare Deepavali legiyam (marundhu) — a warming ginger-spice herbal paste taken in the morning to aid digestion.',
    regionalVariations:
        'Unlike North India where the main evening pooja is held on Amavasya for Lakshmi, Tamil Nadu celebrates the peak day on Naraka Chaturdashi morning with the dawn oil bath. In districts such as Sivakasi, Madurai, Coimbatore and Chennai, families gather warmly with lamps and sweets; eco-friendly green celebrations and quieter hours are increasingly encouraged.',
    celebrationGuide:
        'Deep clean the house and shop for new clothes a week earlier. Prepare sweets and savouries (like adhirasam, Mysore pak and murukku) over the weekend before. On Deepavali eve, keep new clothes ready with turmeric. Wake before sunrise for the oil bath, dress up, light lamps, enjoy a festive breakfast with Deepavali marundhu, and share sweets with family and neighbours.',
    facts: <String>[
      'Tamil Deepavali is celebrated mainly on Naraka Chaturdashi morning, starting before sunrise.',
      'The traditional dawn greeting in Tamil homes is "Ganga Snanam aacha?"',
      'Deepavali marundhu (legiyam) is a spiced herbal sweet uniquely popular in Tamil households.',
      'Clay agal lamps lined along thresholds welcome light, warmth and prosperity.',
    ],
    dates: <FestivalDate>[
      FestivalDate(
        festivalId: 'deepavali',
        year: 2026,
        startDate: DateTime(2026, 11, 8),
        tamilMonth: 'Aippasi',
        notes: 'Naraka Chaturdashi (lunar date) - verify with a panchang.',
      ),
    ],
  ),
  Festival(
    id: 'karthigai',
    categoryId: 'seasonal',
    slug: 'karthigai-deepam',
    nameEn: 'Karthigai Deepam',
    nameTa: 'கார்த்திகை தீபம்',
    emoji: '🪔',
    colorA: 0xFF9E3A1E,
    colorB: 0xFFE8B84B,
    isFeatured: true,
    popularity: 93,
    region: 'Tamil Nadu',
    approxMonth: 11,
    approxDay: 24,
    dateLabel: 'approx. 24 November 2026',
    dateNote:
        'Observed on the full moon coinciding with the Karthigai star in the month of Karthigai; exact Gregorian date shifts annually.',
    relatedIds: <String>['deepavali', 'thaipoosam', 'vaikunta'],
    shortDescription:
        'The ancient Tamil festival of lamps when homes glow with clay agal diyas and Thiruvannamalai lights the sacred beacon.',
    introduction:
        'Karthigai Deepam is one of the oldest festivals celebrated in Tamil Nadu, falling on the full moon day aligned with the Karthigai star in the Tamil month of Karthigai. At dusk, families line their doorways, balconies and courtyards with dozens of earthen oil lamps (agal vilakku).',
    significance:
        'Light symbolises knowledge, purity and the presence of the divine. At Thiruvannamalai, the Maha Deepam lit atop Annamalai hill commemorates Lord Shiva appearing as an infinite column of fire (Jyotirlinga).',
    historicalBackground:
        'Karthigai Deepam is mentioned in Sangam literature, including the Akananuru and works of the poetess Avvaiyar, making it one of the most enduring documented festivals of Tamil heritage.',
    customs:
        'Homes are cleaned and decorated with wet rice-flour kolams. At sunset, clay oil lamps filled with sesame oil or ghee and cotton wicks are lit in every room and along entrances and compound walls.',
    rituals:
        'Families place a main lamp at the doorstep and altar, recite devotional verses (such as Thevaram or Thiruppugazh), and watch the lighting of the Maha Deepam at Thiruvannamalai. Many devotees also undertake Girivalam (walking around Annamalai hill) on the full moon.',
    foods:
        'Nel pori urundai (puffed paddy rice balls with jaggery), aval pori urundai, appam, adhirasam and sweet pongal are the traditional Karthigai Deepam treats.',
    regionalVariations:
        'Thiruvannamalai hosts the iconic ten-day festival culminating in the giant hilltop beacon visible for kilometres. In villages, tall palm-frond structures (Chokkapanai) are ceremonially lit in front of temples.',
    celebrationGuide:
        'Soak new clay agal lamps in water for an hour and dry them before use so they drink less oil. Prepare cotton wicks and jaggery pori urundai in the afternoon, draw a kolam at the doorway, and light the lamps together at dusk.',
    facts: <String>[
      'Karthigai Deepam is directly referenced in ancient Sangam Tamil poetry.',
      'Thiruvannamalai\'s hilltop Maha Deepam burns continuously for eleven days using ghee and camphor.',
      'Nel pori urundai (puffed paddy rice and jaggery balls) is the signature sweet of this festival.',
      'Soaking new clay lamps in water beforehand keeps them from absorbing too much oil.',
    ],
    dates: <FestivalDate>[
      FestivalDate(
        festivalId: 'karthigai',
        year: 2026,
        startDate: DateTime(2026, 11, 24),
        tamilMonth: 'Karthigai',
        notes: 'Full moon + Karthigai star - confirm exact Gregorian date with a panchang.',
      ),
    ],
  ),
  Festival(
    id: 'vaikunta',
    categoryId: 'regional',
    slug: 'vaikunta-ekadasi',
    nameEn: 'Vaikunta Ekadasi',
    nameTa: 'வைகுண்ட ஏகாதசி',
    emoji: '🌟',
    colorA: 0xFF3E3568,
    colorB: 0xFFD6A64F,
    popularity: 80,
    region: 'Srirangam & Tamil Nadu',
    approxMonth: 12,
    approxDay: 20,
    dateLabel: 'approx. 20 December 2026',
    dateNote:
        'Falls on the eleventh lunar day (Ekadasi) of the waxing moon in Margazhi; date shifts every year and occasionally occurs twice in a Gregorian year.',
    relatedIds: <String>['krishna', 'karthigai', 'pong'],
    shortDescription:
        'The sacred Margazhi day at Vishnu temples when the Paramapada Vasal (Gateway to Heaven) is opened at dawn.',
    introduction:
        'Vaikunta Ekadasi is one of the most sacred days in Vaishnava tradition, occurring during the cool, devotional month of Margazhi. Before sunrise, Vishnu temples open the special northern door known as the Paramapada Vasal or Sorga Vasal (Gateway to Vaikunta).',
    significance:
        'Passing through the Paramapada Vasal while reflecting on devotion and humility symbolises moving closer to spiritual peace and liberation. The day falls at the heart of Margazhi, Tamil Nadu\'s month of dawn music and Tiruppavai.',
    historicalBackground:
        'The Sri Ranganathaswamy temple in Srirangam hosts a celebrated twenty-one-day festival (Pagal Pathu and Ira Pathu) centred on Vaikunta Ekadasi, accompanied by the continuous chanting of the Nalayira Divya Prabandham.',
    customs:
        'Devotees wake early in the crisp Margazhi morning, visit Vishnu temples to walk through the Sorga Vasal, and listen to or recite the Tiruppavai and Vishnu Sahasranamam.',
    rituals:
        'Many devotees observe a day-long fast (or take only fruit/milk), stay awake singing devotional songs in the evening, and break the fast the next morning on Dwadasi with a traditional sattvic meal.',
    foods:
        'On Ekadasi itself, fasting devotees avoid rice and take fruit, milk or light sundal. The following morning (Dwadasi) features a special meal including agathi keerai (agathi leaves), nellikkai (Indian gooseberry) and sundakkai.',
    regionalVariations:
        'Srirangam draws devotees from across India during Vaikunta Ekadasi. Triplicane Parthasarathy Temple in Chennai and major Vishnu shrines in Kanchipuram and Madurai also mark the dawn opening.',
    celebrationGuide:
        'Check the temple\'s exact Sorga Vasal opening hour the evening before, dress warmly for the early-morning Margazhi chill, carry patience for queues, and spend time listening to the morning Tiruppavai recitals.',
    facts: <String>[
      'The northern temple door opened on this day is called Paramapada Vasal or Sorga Vasal.',
      'Srirangam\'s celebrations span 21 days divided into Pagal Pathu (day ten) and Ira Pathu (night ten).',
      'Margazhi is also celebrated across Tamil Nadu for dawn kolams and the Tiruppavai recitals.',
      'Breaking the fast on Dwadasi morning traditionally includes agathi keerai and gooseberry.',
    ],
    dates: <FestivalDate>[
      FestivalDate(
        festivalId: 'vaikunta',
        year: 2026,
        startDate: DateTime(2026, 12, 20),
        tamilMonth: 'Margazhi',
        notes: 'Lunar Ekadasi date in Margazhi - confirm with a panchang.',
      ),
    ],
  ),
];
