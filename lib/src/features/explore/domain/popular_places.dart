import 'package:tiaw_jung/src/features/explore/domain/province_guide.dart';
import 'package:tiaw_jung/src/features/explore/domain/thai_provinces.dart';

/// Which little pin a popular place wears on the map. Each value has a
/// matching `assets/places/<name>.svg`.
enum SpotKind {
  temple,
  ruins,
  beach,
  island,
  karst,
  mountain,
  waterfall,
  forest,
  lake,
  flower,
  market,
  cave,
  elephant,
  monkey,
  dino,
  frog,
  mosque,
  tower,
  park;

  String get asset => 'packages/tiaw_jung/assets/places/$name.svg';
}

/// The one place most visitors go to in a province, pinned on the map.
class PopularPlace {
  const PopularPlace(this.province, this.name, this.kind, this.latitude, this.longitude);

  /// English province name, the same key as [ThaiProvince.nameEn].
  final String province;
  final Bi name;
  final SpotKind kind;
  final double latitude;
  final double longitude;

  static PopularPlace? of(ThaiProvince province) => popularPlaces[province.nameEn];
}

PopularPlace _p(String province, String en, String th, SpotKind kind, double lat, double lng) =>
    PopularPlace(province, Bi(en, th), kind, lat, lng);

/// One well-known spot for each of the 77 provinces, keyed by English
/// province name. Coordinates are approximate (good to a few km), enough to
/// sit the pin in the right part of the province.
final popularPlaces = <String, PopularPlace>{
  for (final place in <PopularPlace>[
    // North
    _p('Chiang Mai', 'Doi Suthep', 'ดอยสุเทพ', SpotKind.temple, 18.8048, 98.9216),
    _p('Chiang Rai', 'White Temple', 'วัดร่องขุ่น', SpotKind.temple, 19.8243, 99.7633),
    _p('Lampang', 'Wat Phra That Lampang Luang', 'วัดพระธาตุลำปางหลวง', SpotKind.temple, 18.2177, 99.3893),
    _p('Lamphun', 'Wat Phra That Hariphunchai', 'วัดพระธาตุหริภุญชัย', SpotKind.temple, 18.5772, 99.0084),
    _p('Mae Hong Son', 'Pai Canyon', 'กองแลนปาย', SpotKind.mountain, 19.3226, 98.4395),
    _p('Nan', 'Wat Phumin', 'วัดภูมินทร์', SpotKind.temple, 18.7756, 100.7717),
    _p('Phayao', 'Kwan Phayao', 'กว๊านพะเยา', SpotKind.lake, 19.1680, 99.8960),
    _p('Phrae', 'Phae Mueang Phi', 'แพะเมืองผี', SpotKind.mountain, 18.2350, 100.2010),
    _p('Uttaradit', 'Sirikit Dam', 'เขื่อนสิริกิติ์', SpotKind.lake, 17.7627, 100.5563),
    // Northeast
    _p('Amnat Charoen', 'Phra Mongkhon Ming Mueang', 'พระมงคลมิ่งเมือง', SpotKind.temple, 15.8740, 104.6290),
    _p('Bueng Kan', 'Three Whale Rock', 'หินสามวาฬ', SpotKind.mountain, 18.2550, 103.9300),
    _p('Buri Ram', 'Phanom Rung', 'ปราสาทหินพนมรุ้ง', SpotKind.ruins, 14.5318, 102.9420),
    _p('Chaiyaphum', 'Siam tulip fields', 'ทุ่งดอกกระเจียว', SpotKind.flower, 15.6370, 101.4020),
    _p('Kalasin', 'Sirindhorn Dinosaur Museum', 'พิพิธภัณฑ์สิรินธร', SpotKind.dino, 16.6800, 103.5480),
    _p('Khon Kaen', 'Phra Mahathat Kaen Nakhon', 'พระมหาธาตุแก่นนคร', SpotKind.temple, 16.4155, 102.8350),
    _p('Loei', 'Phu Kradueng', 'ภูกระดึง', SpotKind.mountain, 16.8710, 101.8030),
    _p('Maha Sarakham', 'Phra That Na Dun', 'พระธาตุนาดูน', SpotKind.temple, 15.7120, 103.0270),
    _p('Mukdahan', 'Mukdahan Tower', 'หอแก้วมุกดาหาร', SpotKind.tower, 16.5200, 104.7250),
    _p('Nakhon Phanom', 'Wat Phra That Phanom', 'วัดพระธาตุพนม', SpotKind.temple, 16.9430, 104.7200),
    _p('Nakhon Ratchasima', 'Khao Yai', 'เขาใหญ่', SpotKind.forest, 14.6000, 101.4000),
    _p('Nong Bua Lam Phu', 'Erawan Cave', 'ถ้ำเอราวัณ', SpotKind.cave, 17.3330, 102.0400),
    _p('Nong Khai', 'Sala Kaew Ku', 'ศาลาแก้วกู่', SpotKind.temple, 17.8790, 102.7770),
    _p('Roi Et', 'Phra Maha Chedi Chai Mongkhon', 'พระมหาเจดีย์ชัยมงคล', SpotKind.temple, 16.2700, 104.1700),
    _p('Sakon Nakhon', 'Wat Phra That Choeng Chum', 'วัดพระธาตุเชิงชุม', SpotKind.temple, 17.1580, 104.1490),
    _p('Si Sa Ket', 'Million Bottle Temple', 'วัดล้านขวด', SpotKind.temple, 14.6200, 104.4180),
    _p('Surin', 'Elephant village', 'หมู่บ้านช้างตากลาง', SpotKind.elephant, 15.2610, 103.4950),
    _p('Ubon Ratchathani', 'Pha Taem cliffs', 'ผาแต้ม', SpotKind.mountain, 15.4070, 105.4950),
    _p('Udon Thani', 'Red Lotus Sea', 'ทะเลบัวแดง', SpotKind.flower, 17.1880, 103.0400),
    _p('Yasothon', 'Phaya Khan Khak Museum', 'พิพิธภัณฑ์พญาคันคาก', SpotKind.frog, 15.7930, 104.1450),
    // Central
    _p('Bangkok', 'Grand Palace', 'พระบรมมหาราชวัง', SpotKind.temple, 13.7500, 100.4913),
    _p('Ang Thong', 'Wat Muang', 'วัดม่วง', SpotKind.temple, 14.6000, 100.3400),
    _p('Chai Nat', 'Chao Phraya Dam', 'เขื่อนเจ้าพระยา', SpotKind.lake, 15.1600, 100.1830),
    _p(
      'Kamphaeng Phet',
      'Kamphaeng Phet Historical Park',
      'อุทยานประวัติศาสตร์กำแพงเพชร',
      SpotKind.ruins,
      16.4970,
      99.5200,
    ),
    _p('Lop Buri', 'Phra Prang Sam Yot', 'พระปรางค์สามยอด', SpotKind.monkey, 14.8030, 100.6140),
    _p('Nakhon Nayok', 'Sarika Waterfall', 'น้ำตกสาริกา', SpotKind.waterfall, 14.3020, 101.2620),
    _p('Nakhon Pathom', 'Phra Pathom Chedi', 'พระปฐมเจดีย์', SpotKind.temple, 13.8197, 100.0600),
    _p('Nakhon Sawan', 'Bueng Boraphet', 'บึงบอระเพ็ด', SpotKind.lake, 15.6950, 100.2400),
    _p('Nonthaburi', 'Ko Kret', 'เกาะเกร็ด', SpotKind.island, 13.9120, 100.4980),
    _p('Pathum Thani', 'Dream World', 'ดรีมเวิลด์', SpotKind.park, 14.0000, 100.6760),
    _p('Phetchabun', 'Wat Pha Sorn Kaew', 'วัดพระธาตุผาซ่อนแก้ว', SpotKind.temple, 16.5470, 101.0300),
    _p('Phichit', 'Bueng Si Fai', 'บึงสีไฟ', SpotKind.lake, 16.4600, 100.3500),
    _p('Phitsanulok', 'Phra Phuttha Chinnarat', 'พระพุทธชินราช', SpotKind.temple, 16.8270, 100.2610),
    _p('Phra Nakhon Si Ayutthaya', 'Wat Mahathat', 'วัดมหาธาตุ', SpotKind.ruins, 14.3569, 100.5676),
    _p('Samut Prakan', 'Erawan Museum', 'พิพิธภัณฑ์ช้างเอราวัณ', SpotKind.elephant, 13.6280, 100.5880),
    _p('Samut Sakhon', 'Mahachai market', 'ตลาดมหาชัย', SpotKind.market, 13.5470, 100.2760),
    _p('Samut Songkhram', 'Amphawa Floating Market', 'ตลาดน้ำอัมพวา', SpotKind.market, 13.4250, 99.9550),
    _p('Saraburi', 'Wat Phra Phutthabat', 'วัดพระพุทธบาท', SpotKind.temple, 14.7180, 100.7880),
    _p('Sing Buri', 'Wat Phra Non Chaksi', 'วัดพระนอนจักรสีห์', SpotKind.temple, 14.8930, 100.4050),
    _p('Sukhothai', 'Sukhothai Historical Park', 'อุทยานประวัติศาสตร์สุโขทัย', SpotKind.ruins, 17.0170, 99.7040),
    _p('Suphan Buri', 'Sam Chuk Old Market', 'ตลาดสามชุก', SpotKind.market, 14.7560, 100.0920),
    _p('Uthai Thani', 'Wat Tha Sung', 'วัดท่าซุง', SpotKind.temple, 15.3700, 100.0300),
    // East
    _p('Chachoengsao', 'Wat Sothon', 'วัดโสธรวรารามวรวิหาร', SpotKind.temple, 13.6740, 101.0790),
    _p('Chanthaburi', 'Phlio Waterfall', 'น้ำตกพลิ้ว', SpotKind.waterfall, 12.5250, 102.1750),
    _p('Chon Buri', 'Pattaya Beach', 'หาดพัทยา', SpotKind.beach, 12.9350, 100.8880),
    _p('Prachin Buri', 'Wat Kaew Phichit', 'วัดแก้วพิจิตร', SpotKind.temple, 14.0500, 101.3700),
    _p('Rayong', 'Ko Samet', 'เกาะเสม็ด', SpotKind.island, 12.5650, 101.4520),
    _p('Sa Kaeo', 'Rong Kluea Market', 'ตลาดโรงเกลือ', SpotKind.market, 13.6900, 102.5300),
    _p('Trat', 'Ko Chang', 'เกาะช้าง', SpotKind.island, 12.0500, 102.3300),
    // West
    _p('Kanchanaburi', 'Erawan Falls', 'น้ำตกเอราวัณ', SpotKind.waterfall, 14.3680, 99.1440),
    _p('Phetchaburi', 'Phra Nakhon Khiri', 'พระนครคีรี (เขาวัง)', SpotKind.temple, 13.1100, 99.9370),
    _p('Prachuap Khiri Khan', 'Phraya Nakhon Cave', 'ถ้ำพระยานคร', SpotKind.cave, 12.1950, 100.0100),
    _p('Ratchaburi', 'Damnoen Saduak Floating Market', 'ตลาดน้ำดำเนินสะดวก', SpotKind.market, 13.5200, 99.9590),
    _p('Tak', 'Thi Lo Su Waterfall', 'น้ำตกทีลอซู', SpotKind.waterfall, 15.9300, 98.7500),
    // South
    _p('Chumphon', 'Thung Wua Laen Beach', 'หาดทุ่งวัวแล่น', SpotKind.beach, 10.6000, 99.2400),
    _p('Krabi', 'Railay Beach', 'หาดไร่เลย์', SpotKind.karst, 8.0110, 98.8380),
    _p('Nakhon Si Thammarat', 'Wat Phra Mahathat', 'วัดพระมหาธาตุวรมหาวิหาร', SpotKind.temple, 8.4110, 99.9670),
    _p('Narathiwat', 'Ao Manao', 'อ่าวมะนาว', SpotKind.beach, 6.4560, 101.8000),
    _p('Pattani', 'Pattani Central Mosque', 'มัสยิดกลางปัตตานี', SpotKind.mosque, 6.8640, 101.2460),
    _p('Phang Nga', 'Phang Nga Bay', 'อ่าวพังงา', SpotKind.karst, 8.2750, 98.5010),
    _p('Phatthalung', 'Thale Noi', 'ทะเลน้อย', SpotKind.lake, 7.7950, 100.1400),
    _p('Phuket', 'Patong Beach', 'หาดป่าตอง', SpotKind.beach, 7.8960, 98.3000),
    _p('Ranong', 'Ko Phayam', 'เกาะพยาม', SpotKind.island, 9.7300, 98.4000),
    _p('Satun', 'Ko Lipe', 'เกาะหลีเป๊ะ', SpotKind.island, 6.4880, 99.3030),
    _p('Songkhla', 'Samila Beach', 'หาดสมิหลา', SpotKind.beach, 7.2100, 100.5650),
    _p('Surat Thani', 'Ko Samui', 'เกาะสมุย', SpotKind.island, 9.5120, 100.0140),
    _p('Trang', 'Emerald Cave', 'ถ้ำมรกต', SpotKind.cave, 7.3700, 99.3000),
    _p('Yala', 'Aiyoeweng Sea of Mist', 'ทะเลหมอกอัยเยอร์เวง', SpotKind.mountain, 5.8250, 101.1050),
  ])
    place.province: place,
};
