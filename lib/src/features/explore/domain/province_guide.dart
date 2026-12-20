import 'package:flutter/material.dart';

import 'package:tiaw_jung/src/core/widgets/illustrations.dart';
import 'package:tiaw_jung/src/features/explore/domain/thai_provinces.dart';
import 'package:tiaw_jung/src/theme/app_colors.dart';

/// A short bilingual piece of copy.
class Bi {
  const Bi(this.en, this.th);

  final String en;
  final String th;

  String of(BuildContext context) => Localizations.localeOf(context).languageCode == 'th' ? th : en;
}

/// What the region step and every place without its own guide fall back to.
class RegionGuide {
  const RegionGuide({required this.blurb, required this.art, this.bestTime = _coolSeason});

  final Bi blurb;
  final LandmarkKind art;

  /// The usual dry, pleasant season across the region.
  final Bi bestTime;

  static RegionGuide of(ThaiRegion region) => switch (region) {
    ThaiRegion.north => const RegionGuide(
      blurb: Bi('Misty peaks, old temples and a cool season', 'ภูเขาหมอก วัดเก่า และหน้าหนาวที่เย็นสบาย'),
      art: LandmarkKind.mountain,
    ),
    ThaiRegion.northeast => const RegionGuide(
      blurb: Bi('Khmer ruins, the Mekong and spicy food', 'ปราสาทขอม แม่น้ำโขง และอาหารรสจัด'),
      art: LandmarkKind.ruins,
    ),
    ThaiRegion.central => const RegionGuide(
      blurb: Bi('Bangkok, rivers and ancient capitals', 'กรุงเทพฯ สายน้ำ และเมืองหลวงเก่า'),
      art: LandmarkKind.chedi,
    ),
    ThaiRegion.east => const RegionGuide(
      blurb: Bi('Islands, beaches and fruit orchards', 'เกาะ ชายหาด และสวนผลไม้'),
      art: LandmarkKind.beach,
      bestTime: _drySeason,
    ),
    ThaiRegion.west => const RegionGuide(
      blurb: Bi('Rivers, waterfalls and jungle', 'แม่น้ำ น้ำตก และป่าเขา'),
      art: LandmarkKind.river,
    ),
    ThaiRegion.south => const RegionGuide(
      blurb: Bi('Beaches, islands and limestone cliffs', 'ชายหาด เกาะ และผาหินปูน'),
      art: LandmarkKind.karst,
      bestTime: _drySeason,
    ),
  };
}

/// Hand-written notes for a well-known province. Provinces without one show
/// their region's guide instead (see [PlaceInfo]).
class ProvinceGuide {
  const ProvinceGuide({
    required this.about,
    required this.art,
    required this.days,
    required this.bestTime,
    required this.thingsToDo,
    this.picked = false,
  });

  final Bi about;
  final LandmarkKind art;

  /// A comfortable number of days to spend there.
  final int days;
  final Bi bestTime;
  final List<Bi> thingsToDo;

  /// Shown under "Picked for you" on the home screen.
  final bool picked;
}

const _coolSeason = Bi('Nov – Feb', 'พ.ย. – ก.พ.');
const _drySeason = Bi('Dec – Apr', 'ธ.ค. – เม.ย.');
const _andaman = Bi('Nov – Apr', 'พ.ย. – เม.ย.');

const provinceGuides = <String, ProvinceGuide>{
  'Bangkok': ProvinceGuide(
    about: Bi(
      'The capital on the Chao Phraya: grand palaces, canals, rooftop views and food at every hour.',
      'เมืองหลวงริมเจ้าพระยา พระราชวัง คลอง วิวดาดฟ้า และของกินทุกเวลา',
    ),
    art: LandmarkKind.city,
    days: 3,
    bestTime: _coolSeason,
    thingsToDo: [
      Bi('Grand Palace & Wat Pho', 'พระบรมมหาราชวังและวัดโพธิ์'),
      Bi('Chao Phraya boat ride', 'ล่องเรือเจ้าพระยา'),
      Bi('Yaowarat street food', 'สตรีทฟู้ดเยาวราช'),
    ],
  ),
  'Phra Nakhon Si Ayutthaya': ProvinceGuide(
    about: Bi(
      'The old royal capital, its brick temples and prangs ringed by rivers.',
      'ราชธานีเก่า วัดและปรางค์อิฐที่ล้อมด้วยแม่น้ำ',
    ),
    art: LandmarkKind.ruins,
    days: 1,
    bestTime: _coolSeason,
    thingsToDo: [
      Bi('Wat Mahathat', 'วัดมหาธาตุ'),
      Bi('Cycle the historical park', 'ปั่นจักรยานในอุทยานประวัติศาสตร์'),
      Bi('Boat noodles', 'ก๋วยเตี๋ยวเรือ'),
    ],
  ),
  'Sukhothai': ProvinceGuide(
    about: Bi(
      'Peaceful ruins of the first Thai kingdom, best seen by bicycle at sunrise.',
      'โบราณสถานอาณาจักรแรกของไทย สวยที่สุดตอนปั่นจักรยานยามเช้า',
    ),
    art: LandmarkKind.ruins,
    days: 2,
    bestTime: _coolSeason,
    thingsToDo: [
      Bi('Sukhothai Historical Park', 'อุทยานประวัติศาสตร์สุโขทัย'),
      Bi('Wat Si Chum', 'วัดศรีชุม'),
      Bi('Loy Krathong (Nov)', 'งานลอยกระทง (พ.ย.)'),
    ],
  ),
  'Chiang Mai': ProvinceGuide(
    about: Bi(
      'The north\'s old walled city, ringed by mountains, with temples, night markets and cool mornings.',
      'เมืองเก่ามีกำแพงของภาคเหนือ ล้อมด้วยภูเขา มีวัด ตลาดกลางคืน และเช้าที่เย็นสบาย',
    ),
    art: LandmarkKind.chedi,
    days: 3,
    bestTime: _coolSeason,
    thingsToDo: [
      Bi('Doi Suthep temple', 'วัดพระธาตุดอยสุเทพ'),
      Bi('Sunday Walking Street', 'ถนนคนเดินวันอาทิตย์'),
      Bi('Khao soi lunch', 'ข้าวซอยมื้อเที่ยง'),
    ],
    picked: true,
  ),
  'Chiang Rai': ProvinceGuide(
    about: Bi(
      'Tea hills on the Golden Triangle and the dazzling White Temple.',
      'ไร่ชาบนสามเหลี่ยมทองคำ และวัดร่องขุ่นสีขาว',
    ),
    art: LandmarkKind.whiteTemple,
    days: 2,
    bestTime: _coolSeason,
    thingsToDo: [
      Bi('Wat Rong Khun', 'วัดร่องขุ่น'),
      Bi('Doi Mae Salong tea', 'ชาดอยแม่สลอง'),
      Bi('Golden Triangle', 'สามเหลี่ยมทองคำ'),
    ],
  ),
  'Nan': ProvinceGuide(
    about: Bi(
      'A slow, pretty old town of murals and teak houses, with mountain roads all around.',
      'เมืองเก่าเงียบสงบ มีจิตรกรรมฝาผนังและบ้านไม้สัก รอบด้วยถนนบนดอย',
    ),
    art: LandmarkKind.roof,
    days: 2,
    bestTime: _coolSeason,
    thingsToDo: [
      Bi('Wat Phumin murals', 'จิตรกรรมวัดภูมินทร์'),
      Bi('Bo Kluea salt wells', 'บ่อเกลือ'),
      Bi('Doi Samer Dao viewpoint', 'จุดชมวิวดอยเสมอดาว'),
    ],
  ),
  'Mae Hong Son': ProvinceGuide(
    about: Bi(
      'A misty valley town reached by a famous winding road; Pai is on the way.',
      'เมืองในหุบเขาหมอก ไปถึงด้วยถนนคดเคี้ยวขึ้นชื่อ ผ่านปายระหว่างทาง',
    ),
    art: LandmarkKind.mountain,
    days: 3,
    bestTime: _coolSeason,
    thingsToDo: [
      Bi('Pai canyon & hot springs', 'กองแลนและบ่อน้ำร้อนปาย'),
      Bi('Chong Kham lake', 'หนองจองคำ'),
      Bi('Ban Rak Thai tea village', 'หมู่บ้านรักไทย'),
    ],
    picked: true,
  ),
  'Kanchanaburi': ProvinceGuide(
    about: Bi(
      'River valleys, the Death Railway bridge and tiered emerald waterfalls.',
      'หุบเขาริมแม่น้ำ สะพานข้ามแม่น้ำแคว และน้ำตกสีมรกต',
    ),
    art: LandmarkKind.river,
    days: 2,
    bestTime: _coolSeason,
    thingsToDo: [
      Bi('River Kwai bridge', 'สะพานข้ามแม่น้ำแคว'),
      Bi('Erawan Falls', 'น้ำตกเอราวัณ'),
      Bi('Raft house stay', 'พักแพริมน้ำ'),
    ],
    picked: true,
  ),
  'Prachuap Khiri Khan': ProvinceGuide(
    about: Bi(
      'Hua Hin\'s easy-going beaches and the limestone caves of Sam Roi Yot.',
      'ชายหาดสบาย ๆ ของหัวหิน และถ้ำหินปูนสามร้อยยอด',
    ),
    art: LandmarkKind.beach,
    days: 2,
    bestTime: _drySeason,
    thingsToDo: [
      Bi('Hua Hin night market', 'ตลาดโต้รุ่งหัวหิน'),
      Bi('Phraya Nakhon Cave', 'ถ้ำพระยานคร'),
      Bi('Seafood on the beach', 'ซีฟู้ดริมหาด'),
    ],
  ),
  'Nakhon Ratchasima': ProvinceGuide(
    about: Bi(
      'The gateway to Isan, with Khao Yai\'s forests and Phimai\'s Khmer temple.',
      'ประตูสู่อีสาน มีป่าเขาใหญ่และปราสาทหินพิมาย',
    ),
    art: LandmarkKind.mountain,
    days: 2,
    bestTime: _coolSeason,
    thingsToDo: [
      Bi('Khao Yai National Park', 'อุทยานแห่งชาติเขาใหญ่'),
      Bi('Phimai Historical Park', 'อุทยานประวัติศาสตร์พิมาย'),
      Bi('Pad mee Korat', 'ผัดหมี่โคราช'),
    ],
  ),
  'Khon Kaen': ProvinceGuide(
    about: Bi(
      'A lively Isan city of lakes, silk weaving and dinosaur fossils.',
      'เมืองอีสานคึกคัก มีบึง ผ้าไหม และฟอสซิลไดโนเสาร์',
    ),
    art: LandmarkKind.city,
    days: 1,
    bestTime: _coolSeason,
    thingsToDo: [
      Bi('Wat Nong Wang pagoda', 'พระมหาธาตุแก่นนคร'),
      Bi('Chonnabot silk', 'ผ้าไหมชนบท'),
      Bi('Som tam & grilled chicken', 'ส้มตำไก่ย่าง'),
    ],
  ),
  'Udon Thani': ProvinceGuide(
    about: Bi(
      'Gateway to the Red Lotus Sea and the Bronze Age finds at Ban Chiang.',
      'ประตูสู่ทะเลบัวแดงและแหล่งโบราณคดีบ้านเชียง',
    ),
    art: LandmarkKind.lotus,
    days: 1,
    bestTime: Bi('Dec – Feb', 'ธ.ค. – ก.พ.'),
    thingsToDo: [
      Bi('Red Lotus Sea at dawn', 'ทะเลบัวแดงยามเช้า'),
      Bi('Ban Chiang museum', 'พิพิธภัณฑ์บ้านเชียง'),
      Bi('Night market', 'ตลาดกลางคืน'),
    ],
  ),
  'Nong Khai': ProvinceGuide(
    about: Bi('A sleepy Mekong riverside town looking across to Laos.', 'เมืองริมโขงเงียบสงบ มองข้ามไปฝั่งลาว'),
    art: LandmarkKind.river,
    days: 1,
    bestTime: _coolSeason,
    thingsToDo: [
      Bi('Mekong sunset walk', 'เดินเล่นริมโขงยามเย็น'),
      Bi('Sala Kaew Ku', 'ศาลาแก้วกู่'),
      Bi('Tha Sadet market', 'ตลาดท่าเสด็จ'),
    ],
  ),
  'Ubon Ratchathani': ProvinceGuide(
    about: Bi(
      'Where Thailand sees the sunrise first, with cliff paintings above the Mekong.',
      'ที่แรกที่เห็นพระอาทิตย์ขึ้นในไทย มีภาพเขียนบนผาเหนือแม่น้ำโขง',
    ),
    art: LandmarkKind.chedi,
    days: 2,
    bestTime: _coolSeason,
    thingsToDo: [
      Bi('Pha Taem cliffs', 'ผาแต้ม'),
      Bi('Sam Phan Bok', 'สามพันโบก'),
      Bi('Candle Festival (Jul)', 'แห่เทียนพรรษา (ก.ค.)'),
    ],
  ),
  'Chon Buri': ProvinceGuide(
    about: Bi(
      'Pattaya\'s busy beaches and quieter islands an hour or two from Bangkok.',
      'หาดพัทยาที่คึกคักและเกาะที่เงียบกว่า ห่างกรุงเทพฯ ราวชั่วโมงหรือสอง',
    ),
    art: LandmarkKind.beach,
    days: 2,
    bestTime: _drySeason,
    thingsToDo: [
      Bi('Ko Lan day trip', 'เที่ยวเกาะล้าน'),
      Bi('Sanctuary of Truth', 'ปราสาทสัจธรรม'),
      Bi('Bang Saen seafood', 'อาหารทะเลบางแสน'),
    ],
  ),
  'Trat': ProvinceGuide(
    about: Bi('The jumping-off point for Ko Chang and Ko Kut\'s clear water.', 'จุดเริ่มต้นไปเกาะช้างและเกาะกูดน้ำใส'),
    art: LandmarkKind.beach,
    days: 3,
    bestTime: _drySeason,
    thingsToDo: [
      Bi('Ko Chang beaches', 'หาดเกาะช้าง'),
      Bi('Ko Kut waterfalls', 'น้ำตกเกาะกูด'),
      Bi('Snorkel trip', 'ดำน้ำตื้น'),
    ],
  ),
  'Phuket': ProvinceGuide(
    about: Bi(
      'Thailand\'s biggest island: beaches, old-town shophouses and island hopping.',
      'เกาะใหญ่ที่สุดของไทย ชายหาด ตึกเก่าในเมือง และการเที่ยวเกาะ',
    ),
    art: LandmarkKind.beach,
    days: 3,
    bestTime: _andaman,
    thingsToDo: [
      Bi('Phuket Old Town', 'ย่านเมืองเก่าภูเก็ต'),
      Bi('Phi Phi day trip', 'เที่ยวเกาะพีพี'),
      Bi('Promthep Cape sunset', 'พระอาทิตย์ตกแหลมพรหมเทพ'),
    ],
  ),
  'Krabi': ProvinceGuide(
    about: Bi(
      'Limestone cliffs rising from turquoise water, with beaches only reachable by boat.',
      'หน้าผาหินปูนตั้งตระหง่านกลางน้ำทะเลสีเทอร์ควอยซ์ และหาดที่ไปได้ทางเรือเท่านั้น',
    ),
    art: LandmarkKind.karst,
    days: 3,
    bestTime: _andaman,
    thingsToDo: [
      Bi('Railay Beach', 'หาดไร่เลย์'),
      Bi('Four-island boat trip', 'ทัวร์ 4 เกาะ'),
      Bi('Emerald Pool', 'สระมรกต'),
    ],
    picked: true,
  ),
  'Surat Thani': ProvinceGuide(
    about: Bi(
      'Ferries to Ko Samui, Ko Pha-ngan and Ko Tao, plus the lakes of Khao Sok.',
      'เรือไปเกาะสมุย เกาะพะงัน เกาะเต่า และทะเลสาบเขาสก',
    ),
    art: LandmarkKind.karst,
    days: 3,
    bestTime: Bi('Jan – Aug', 'ม.ค. – ส.ค.'),
    thingsToDo: [
      Bi('Ko Samui', 'เกาะสมุย'),
      Bi('Khao Sok lake', 'เขื่อนเชี่ยวหลาน'),
      Bi('Ang Thong Marine Park', 'อุทยานทางทะเลหมู่เกาะอ่างทอง'),
    ],
    picked: true,
  ),
  'Songkhla': ProvinceGuide(
    about: Bi(
      'Hat Yai\'s markets and food, and Songkhla\'s old town by the lagoon.',
      'ตลาดและของกินหาดใหญ่ กับย่านเมืองเก่าสงขลาริมทะเลสาบ',
    ),
    art: LandmarkKind.city,
    days: 2,
    bestTime: Bi('Feb – Sep', 'ก.พ. – ก.ย.'),
    thingsToDo: [
      Bi('Songkhla Old Town', 'ย่านเมืองเก่าสงขลา'),
      Bi('Samila Beach', 'หาดสมิหลา'),
      Bi('Hat Yai night market', 'ตลาดกลางคืนหาดใหญ่'),
    ],
  ),
};

/// Everything a place card or detail page needs, guide or not.
class PlaceInfo {
  PlaceInfo(this.province) : guide = provinceGuides[province.nameEn];

  final ThaiProvince province;
  final ProvinceGuide? guide;

  RegionGuide get region => RegionGuide.of(province.region);
  LandmarkKind get art => guide?.art ?? region.art;
  int get days => guide?.days ?? 1;
  Bi get about => guide?.about ?? region.blurb;
  Bi get bestTime => guide?.bestTime ?? region.bestTime;

  Color color(AppColors colors) => province.region.color(colors);
  Color tint(AppColors colors) => Color.alphaBlend(color(colors).withValues(alpha: 0.18), colors.card);

  /// The landmark's own color: a white temple stays white, the rest wear
  /// the region's hue.
  Color artColor(AppColors colors) => switch (art) {
    LandmarkKind.chedi => colors.mustard,
    LandmarkKind.lotus => colors.terracotta,
    _ => color(colors),
  };

  static List<PlaceInfo> get picked => [
    for (final p in thaiProvinces)
      if (provinceGuides[p.nameEn]?.picked ?? false) PlaceInfo(p),
  ];

  static ThaiProvince? byName(String nameEn) {
    for (final p in thaiProvinces) {
      if (p.nameEn == nameEn) return p;
    }
    return null;
  }
}
