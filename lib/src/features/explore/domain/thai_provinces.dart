import 'package:flutter/material.dart';

import 'package:tiaw_jung/l10n/app_localizations.dart';
import 'package:tiaw_jung/src/theme/app_colors.dart';

/// Thailand's six geographic regions (the National Research Council's
/// six-region system), the first thing picked on the province planner.
enum ThaiRegion { north, northeast, central, east, west, south }

extension ThaiRegionX on ThaiRegion {
  String label(AppLocalizations l10n) => switch (this) {
    ThaiRegion.north => l10n.regionNorth,
    ThaiRegion.northeast => l10n.regionNortheast,
    ThaiRegion.central => l10n.regionCentral,
    ThaiRegion.east => l10n.regionEast,
    ThaiRegion.west => l10n.regionWest,
    ThaiRegion.south => l10n.regionSouth,
  };

  /// One mid-century hue per region, all from [AppColors] so the map
  /// repaints correctly in dark mode.
  Color color(AppColors colors) => switch (this) {
    ThaiRegion.north => colors.olive,
    ThaiRegion.northeast => colors.terracotta,
    ThaiRegion.central => colors.mustard,
    ThaiRegion.east => colors.primary,
    ThaiRegion.west => colors.clay,
    ThaiRegion.south => colors.teal,
  };
}

/// One of Thailand's 77 provinces. [nameEn] doubles as the key into the
/// bundled `assets/thailand_provinces.json` outlines.
class ThaiProvince {
  const ThaiProvince(this.nameEn, this.nameTh, this.region);

  final String nameEn;
  final String nameTh;
  final ThaiRegion region;

  /// The name in the app's current language.
  String localName(BuildContext context) => Localizations.localeOf(context).languageCode == 'th' ? nameTh : nameEn;
}

const thaiProvinces = <ThaiProvince>[
  // North (9)
  ThaiProvince('Chiang Mai', 'เชียงใหม่', ThaiRegion.north),
  ThaiProvince('Chiang Rai', 'เชียงราย', ThaiRegion.north),
  ThaiProvince('Lampang', 'ลำปาง', ThaiRegion.north),
  ThaiProvince('Lamphun', 'ลำพูน', ThaiRegion.north),
  ThaiProvince('Mae Hong Son', 'แม่ฮ่องสอน', ThaiRegion.north),
  ThaiProvince('Nan', 'น่าน', ThaiRegion.north),
  ThaiProvince('Phayao', 'พะเยา', ThaiRegion.north),
  ThaiProvince('Phrae', 'แพร่', ThaiRegion.north),
  ThaiProvince('Uttaradit', 'อุตรดิตถ์', ThaiRegion.north),
  // Northeast (20)
  ThaiProvince('Amnat Charoen', 'อำนาจเจริญ', ThaiRegion.northeast),
  ThaiProvince('Bueng Kan', 'บึงกาฬ', ThaiRegion.northeast),
  ThaiProvince('Buri Ram', 'บุรีรัมย์', ThaiRegion.northeast),
  ThaiProvince('Chaiyaphum', 'ชัยภูมิ', ThaiRegion.northeast),
  ThaiProvince('Kalasin', 'กาฬสินธุ์', ThaiRegion.northeast),
  ThaiProvince('Khon Kaen', 'ขอนแก่น', ThaiRegion.northeast),
  ThaiProvince('Loei', 'เลย', ThaiRegion.northeast),
  ThaiProvince('Maha Sarakham', 'มหาสารคาม', ThaiRegion.northeast),
  ThaiProvince('Mukdahan', 'มุกดาหาร', ThaiRegion.northeast),
  ThaiProvince('Nakhon Phanom', 'นครพนม', ThaiRegion.northeast),
  ThaiProvince('Nakhon Ratchasima', 'นครราชสีมา', ThaiRegion.northeast),
  ThaiProvince('Nong Bua Lam Phu', 'หนองบัวลำภู', ThaiRegion.northeast),
  ThaiProvince('Nong Khai', 'หนองคาย', ThaiRegion.northeast),
  ThaiProvince('Roi Et', 'ร้อยเอ็ด', ThaiRegion.northeast),
  ThaiProvince('Sakon Nakhon', 'สกลนคร', ThaiRegion.northeast),
  ThaiProvince('Si Sa Ket', 'ศรีสะเกษ', ThaiRegion.northeast),
  ThaiProvince('Surin', 'สุรินทร์', ThaiRegion.northeast),
  ThaiProvince('Ubon Ratchathani', 'อุบลราชธานี', ThaiRegion.northeast),
  ThaiProvince('Udon Thani', 'อุดรธานี', ThaiRegion.northeast),
  ThaiProvince('Yasothon', 'ยโสธร', ThaiRegion.northeast),
  // Central (22)
  ThaiProvince('Bangkok', 'กรุงเทพมหานคร', ThaiRegion.central),
  ThaiProvince('Ang Thong', 'อ่างทอง', ThaiRegion.central),
  ThaiProvince('Chai Nat', 'ชัยนาท', ThaiRegion.central),
  ThaiProvince('Kamphaeng Phet', 'กำแพงเพชร', ThaiRegion.central),
  ThaiProvince('Lop Buri', 'ลพบุรี', ThaiRegion.central),
  ThaiProvince('Nakhon Nayok', 'นครนายก', ThaiRegion.central),
  ThaiProvince('Nakhon Pathom', 'นครปฐม', ThaiRegion.central),
  ThaiProvince('Nakhon Sawan', 'นครสวรรค์', ThaiRegion.central),
  ThaiProvince('Nonthaburi', 'นนทบุรี', ThaiRegion.central),
  ThaiProvince('Pathum Thani', 'ปทุมธานี', ThaiRegion.central),
  ThaiProvince('Phetchabun', 'เพชรบูรณ์', ThaiRegion.central),
  ThaiProvince('Phichit', 'พิจิตร', ThaiRegion.central),
  ThaiProvince('Phitsanulok', 'พิษณุโลก', ThaiRegion.central),
  ThaiProvince('Phra Nakhon Si Ayutthaya', 'พระนครศรีอยุธยา', ThaiRegion.central),
  ThaiProvince('Samut Prakan', 'สมุทรปราการ', ThaiRegion.central),
  ThaiProvince('Samut Sakhon', 'สมุทรสาคร', ThaiRegion.central),
  ThaiProvince('Samut Songkhram', 'สมุทรสงคราม', ThaiRegion.central),
  ThaiProvince('Saraburi', 'สระบุรี', ThaiRegion.central),
  ThaiProvince('Sing Buri', 'สิงห์บุรี', ThaiRegion.central),
  ThaiProvince('Sukhothai', 'สุโขทัย', ThaiRegion.central),
  ThaiProvince('Suphan Buri', 'สุพรรณบุรี', ThaiRegion.central),
  ThaiProvince('Uthai Thani', 'อุทัยธานี', ThaiRegion.central),
  // East (7)
  ThaiProvince('Chachoengsao', 'ฉะเชิงเทรา', ThaiRegion.east),
  ThaiProvince('Chanthaburi', 'จันทบุรี', ThaiRegion.east),
  ThaiProvince('Chon Buri', 'ชลบุรี', ThaiRegion.east),
  ThaiProvince('Prachin Buri', 'ปราจีนบุรี', ThaiRegion.east),
  ThaiProvince('Rayong', 'ระยอง', ThaiRegion.east),
  ThaiProvince('Sa Kaeo', 'สระแก้ว', ThaiRegion.east),
  ThaiProvince('Trat', 'ตราด', ThaiRegion.east),
  // West (5)
  ThaiProvince('Kanchanaburi', 'กาญจนบุรี', ThaiRegion.west),
  ThaiProvince('Phetchaburi', 'เพชรบุรี', ThaiRegion.west),
  ThaiProvince('Prachuap Khiri Khan', 'ประจวบคีรีขันธ์', ThaiRegion.west),
  ThaiProvince('Ratchaburi', 'ราชบุรี', ThaiRegion.west),
  ThaiProvince('Tak', 'ตาก', ThaiRegion.west),
  // South (14)
  ThaiProvince('Chumphon', 'ชุมพร', ThaiRegion.south),
  ThaiProvince('Krabi', 'กระบี่', ThaiRegion.south),
  ThaiProvince('Nakhon Si Thammarat', 'นครศรีธรรมราช', ThaiRegion.south),
  ThaiProvince('Narathiwat', 'นราธิวาส', ThaiRegion.south),
  ThaiProvince('Pattani', 'ปัตตานี', ThaiRegion.south),
  ThaiProvince('Phang Nga', 'พังงา', ThaiRegion.south),
  ThaiProvince('Phatthalung', 'พัทลุง', ThaiRegion.south),
  ThaiProvince('Phuket', 'ภูเก็ต', ThaiRegion.south),
  ThaiProvince('Ranong', 'ระนอง', ThaiRegion.south),
  ThaiProvince('Satun', 'สตูล', ThaiRegion.south),
  ThaiProvince('Songkhla', 'สงขลา', ThaiRegion.south),
  ThaiProvince('Surat Thani', 'สุราษฎร์ธานี', ThaiRegion.south),
  ThaiProvince('Trang', 'ตรัง', ThaiRegion.south),
  ThaiProvince('Yala', 'ยะลา', ThaiRegion.south),
];
