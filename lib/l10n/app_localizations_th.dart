// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Thai (`th`).
class AppLocalizationsTh extends AppLocalizations {
  AppLocalizationsTh([String locale = 'th']) : super(locale);

  @override
  String get locationOpenInGoogleMaps => 'เปิดใน Google Maps';

  @override
  String get commonCancel => 'ยกเลิก';

  @override
  String get commonSave => 'บันทึก';

  @override
  String get commonDelete => 'ลบ';

  @override
  String get commonSomethingWentWrong => 'เกิดข้อผิดพลาด';

  @override
  String get navBackToSwitcher => 'กลับไป Jung Studio';

  @override
  String get tripsTitle => 'ทริปของฉัน';

  @override
  String get tripsEmptyTitle => 'ยังไม่มีทริป';

  @override
  String get tripsEmptyBody => 'สร้างทริปใหม่ หรือเข้าร่วมด้วยรหัสจากเพื่อน';

  @override
  String get tripsCreateButton => 'สร้างทริป';

  @override
  String get tripsJoinButton => 'เข้าร่วมทริป';

  @override
  String get tripsLoadError => 'โหลดรายการทริปไม่สำเร็จ';

  @override
  String get createTripTitle => 'ทริปใหม่';

  @override
  String get createTripNameLabel => 'ชื่อทริป';

  @override
  String get createTripNameRequired => 'กรุณากรอกชื่อทริป';

  @override
  String get createTripDestinationLabel => 'จุดหมาย (ไม่บังคับ)';

  @override
  String get createTripStartDateLabel => 'วันเริ่ม';

  @override
  String get createTripEndDateLabel => 'วันกลับ';

  @override
  String get createTripSubmitButton => 'สร้างทริปแล้วเลือกภาค';

  @override
  String get joinTripTitle => 'เข้าร่วมทริป';

  @override
  String get joinTripCodeLabel => 'รหัสทริป';

  @override
  String get joinTripCodeHint => 'เช่น PAI482';

  @override
  String get joinTripSubmitButton => 'เข้าร่วม';

  @override
  String get joinTripNotFound => 'ไม่พบทริปที่ใช้รหัสนี้';

  @override
  String tripDetailDayLabel(int number, String date) {
    return 'วันที่ $number · $date';
  }

  @override
  String get tripDetailEmptyDay => 'ยังไม่มีแผนสำหรับวันนี้';

  @override
  String get tripDetailAddStopButton => 'เพิ่มจุดหมาย';

  @override
  String get tripDetailInviteHint => 'ชวนเพื่อนด้วยรหัส';

  @override
  String get tripDetailCopyCode => 'คัดลอก';

  @override
  String tripDetailCodeCopied(String code) {
    return 'คัดลอก $code แล้ว ส่งให้เพื่อนเพื่อเข้าร่วมทริป';
  }

  @override
  String tripDetailDayNumber(int number) {
    return 'วันที่ $number';
  }

  @override
  String get tripDetailAddShort => 'เพิ่ม';

  @override
  String tripDetailAddToDay(int number) {
    return 'เพิ่มจุดแวะในวันที่ $number';
  }

  @override
  String get homePickTripTitle => 'วางแผนในทริปไหน?';

  @override
  String get tripMembersTitle => 'สมาชิก';

  @override
  String get tripLeaveButton => 'ออกจากทริป';

  @override
  String get tripLeaveConfirmTitle => 'ออกจากทริปนี้ใช่ไหม?';

  @override
  String get tripLeaveConfirmBody =>
      'คุณจะต้องใช้รหัสเข้าร่วมเพื่อกลับเข้ามาอีกครั้ง';

  @override
  String get stopFormAddTitle => 'เพิ่มจุดหมาย';

  @override
  String get stopFormEditTitle => 'แก้ไขจุดหมาย';

  @override
  String get stopFormNameLabel => 'ชื่อสถานที่';

  @override
  String get stopFormNameRequired => 'กรุณากรอกชื่อสถานที่';

  @override
  String get stopFormDayLabel => 'วันที่';

  @override
  String get stopFormTimeLabel => 'เวลา (ไม่บังคับ)';

  @override
  String get stopFormAddTime => 'ใส่เวลา';

  @override
  String get stopFormAddressLabel => 'ตำแหน่ง';

  @override
  String get stopFormAddressHint => 'แตะเพื่อเลือกบนแผนที่';

  @override
  String get stopFormNoteLabel => 'โน้ต (ไม่บังคับ)';

  @override
  String get stopFormSaveButton => 'บันทึกจุดหมาย';

  @override
  String get stopFormDeleteButton => 'ลบจุดหมาย';

  @override
  String get locationPickerTitle => 'เลือกตำแหน่ง';

  @override
  String get locationSearchHint => 'ค้นหา หรือวางลิงก์ Google Maps';

  @override
  String get locationPickerTapToPlace => 'แตะบนแผนที่เพื่อปักหมุด';

  @override
  String get locationResolvingAddress => 'กำลังค้นหาที่อยู่…';

  @override
  String get locationConfirmButton => 'ยืนยัน';

  @override
  String get locationPermissionDenied => 'ไม่ได้รับอนุญาตให้เข้าถึงตำแหน่ง';

  @override
  String get locationSearchNoResults => 'ไม่พบผลลัพธ์';

  @override
  String get locationLinkUnreadable =>
      'อ่านลิงก์ย่อนี้ไม่ได้ ใน Google Maps ให้คัดลอกพิกัดของหมุด (เช่น 13.7563, 100.5018) แล้ววางแทน';

  @override
  String get profileTitle => 'โปรไฟล์';

  @override
  String get profileGuestName => 'ผู้เยี่ยมชม';

  @override
  String get profileGuestBadge => 'บัญชีผู้เยี่ยมชม';

  @override
  String get profileEmailLabel => 'อีเมล';

  @override
  String get profilePhoneLabel => 'เบอร์โทรศัพท์';

  @override
  String get profileAddressLabel => 'ที่อยู่';

  @override
  String get profileMemberSinceLabel => 'เป็นสมาชิกตั้งแต่';

  @override
  String get profileNotSet => 'ยังไม่ได้ระบุ';

  @override
  String get profileEditButton => 'แก้ไขโปรไฟล์';

  @override
  String get profileEditTitle => 'แก้ไขโปรไฟล์';

  @override
  String get profileFullNameLabel => 'ชื่อ-นามสกุล';

  @override
  String get profileFullNameRequired => 'กรุณากรอกชื่อ';

  @override
  String get profileSavedMessage => 'อัปเดตโปรไฟล์แล้ว';

  @override
  String get profileSignOut => 'ออกจากระบบ';

  @override
  String get profilePreferences => 'การตั้งค่า';

  @override
  String get profileLanguage => 'ภาษา';

  @override
  String get profileTheme => 'ธีม';

  @override
  String get themeModeSystem => 'ตามอุปกรณ์';

  @override
  String get themeModeLight => 'สว่าง';

  @override
  String get themeModeDark => 'มืด';

  @override
  String get profileChangePasswordButton => 'เปลี่ยนรหัสผ่าน';

  @override
  String get profileChangePasswordTitle => 'เปลี่ยนรหัสผ่าน';

  @override
  String get profileCurrentPasswordLabel => 'รหัสผ่านปัจจุบัน';

  @override
  String get profileNewPasswordLabel => 'รหัสผ่านใหม่';

  @override
  String get profileConfirmPasswordLabel => 'ยืนยันรหัสผ่านใหม่';

  @override
  String get profilePasswordTooShort => 'ใช้อย่างน้อย 6 ตัวอักษร';

  @override
  String get profilePasswordsDoNotMatch => 'รหัสผ่านไม่ตรงกัน';

  @override
  String get profilePasswordMustDiffer =>
      'กรุณาเลือกรหัสผ่านที่ต่างจากรหัสผ่านปัจจุบัน';

  @override
  String get profileWrongCurrentPassword => 'รหัสผ่านปัจจุบันไม่ถูกต้อง';

  @override
  String get profilePasswordChanged => 'เปลี่ยนรหัสผ่านเรียบร้อยแล้ว';

  @override
  String get tripDetailPlanOnMapTitle => 'วางแผนบนแผนที่';

  @override
  String get provincePlannerTitle => 'วางแผนบนแผนที่';

  @override
  String get provincePlannerMapLabel => 'แผนที่จังหวัดของประเทศไทย';

  @override
  String get provincePlannerStepRegion => 'เลือกภาค';

  @override
  String provincePlannerStepProvince(String region) {
    return 'เลือกจังหวัด · $region';
  }

  @override
  String get provincePlannerAllRegions => 'ทุกภาค';

  @override
  String provincePlannerProvinceCount(int count) {
    return '$count จังหวัด';
  }

  @override
  String get provincePlannerTapHint => 'แตะจังหวัดบนแผนที่หรือในรายการ';

  @override
  String provincePlannerPopularSpot(String place) {
    return 'ห้ามพลาด: $place';
  }

  @override
  String get provincePlannerAddButton => 'เพิ่ม';

  @override
  String get provincePlannerInTrip => 'อยู่ในทริปแล้ว';

  @override
  String provincePlannerPickDay(String province) {
    return 'ไป$provinceวันไหน?';
  }

  @override
  String provincePlannerAdded(String province, int day) {
    return 'เพิ่ม$provinceในวันที่ $day ของทริปแล้ว';
  }

  @override
  String get regionNorth => 'ภาคเหนือ';

  @override
  String get regionNortheast => 'ภาคอีสาน';

  @override
  String get regionCentral => 'ภาคกลาง';

  @override
  String get regionEast => 'ภาคตะวันออก';

  @override
  String get regionWest => 'ภาคตะวันตก';

  @override
  String get regionSouth => 'ภาคใต้';

  @override
  String get createTripNameHint => 'เที่ยวเหนือชิล ๆ';

  @override
  String get createTripDestinationHint => 'เชียงใหม่ น่าน…';

  @override
  String get createTripPickDate => 'เลือกวันที่';

  @override
  String get createTripEndBeforeStart => 'วันกลับอยู่ก่อนวันเริ่ม';

  @override
  String get createTripWhoGoing => 'ใครไปบ้าง';

  @override
  String get createTripWhoGoingBody =>
      'สร้างทริปแล้วส่งรหัสเข้าร่วมให้เพื่อนได้เลย';

  @override
  String get homeGreeting => 'สวัสดีนักเดินทาง';

  @override
  String homeGreetingName(String name) {
    return 'สวัสดี $name';
  }

  @override
  String get homeTitle => 'ไปเที่ยวไหนดี?';

  @override
  String get homeSearchHint => 'ค้นหาทริปหรือจังหวัด';

  @override
  String get homeOpenMap => 'แผนที่';

  @override
  String get homeNavHome => 'หน้าหลัก';

  @override
  String get homeNextTrip => 'ทริปถัดไป';

  @override
  String homeNextTripIn(int days) {
    return 'ทริปถัดไป · อีก $days วัน';
  }

  @override
  String get homeTripNow => 'กำลังเที่ยวอยู่';

  @override
  String get homeExploreByRegion => 'เที่ยวตามภาค';

  @override
  String homeExploreRegion(String region) {
    return 'เที่ยว$region';
  }

  @override
  String get homeSeeMap => 'ดูแผนที่';

  @override
  String get homePickedForYou => 'แนะนำสำหรับคุณ';

  @override
  String get homePlacesMatching => 'จังหวัด';

  @override
  String get homeNoTripsMatch => 'ไม่พบทริปที่ค้นหา';

  @override
  String get homeCreateTripFirst => 'สร้างทริปก่อน แล้ววางแผนบนแผนที่ได้เลย';

  @override
  String provincePlannerStepOf(int step, int total) {
    return 'ขั้นที่ $step จาก $total';
  }

  @override
  String provincePlannerChooseIn(String region) {
    return 'เลือกจังหวัดใน$region';
  }

  @override
  String get provincePlannerListView => 'การ์ด';

  @override
  String get provincePlannerMapView => 'แผนที่';

  @override
  String provincePlannerAddedCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'เพิ่มแล้ว $count จังหวัด',
      zero: 'ยังไม่ได้เพิ่มจังหวัด',
    );
    return '$_temp0';
  }

  @override
  String provincePlannerAboutDays(int days, String region) {
    return 'ประมาณ $days วันใน$region';
  }

  @override
  String get provincePlannerViewTrip => 'ดูทริป';

  @override
  String placeAddToTrip(String place) {
    return 'เพิ่ม$placeลงทริป';
  }

  @override
  String placeRemoveFromTrip(String place) {
    return 'เอา$placeออกจากทริป';
  }

  @override
  String placeDays(int count) {
    return '$count วัน';
  }

  @override
  String placeDaysUnit(int count) {
    return 'วัน';
  }

  @override
  String get placeSeeDetails => 'ดูรายละเอียด';

  @override
  String get placeRemoveButton => 'เอาออก';

  @override
  String get placeAbout => 'เกี่ยวกับที่นี่';

  @override
  String get placeGoodToKnow => 'ข้อมูลน่ารู้';

  @override
  String get placeBestTime => 'ช่วงที่ดีที่สุด';

  @override
  String get placeStay => 'อยู่ประมาณ';

  @override
  String get placeThingsToDo => 'สิ่งที่น่าทำ';

  @override
  String get placeAddToATrip => 'เพิ่มลงทริป';

  @override
  String get placeChooseTrip => 'เพิ่มลงทริปไหน?';

  @override
  String get placeNoTrips => 'คุณยังไม่มีทริป';

  @override
  String placeAddToDay(int day) {
    return 'เพิ่มในวันที่ $day';
  }

  @override
  String get placePickAnotherDay => 'เลือกวันอื่น';

  @override
  String placeInTripOnDay(int day) {
    return 'อยู่ในทริป · วันที่ $day';
  }

  @override
  String tripDetailTravellers(int count) {
    return '$count คน';
  }

  @override
  String get journeyDone => 'ผ่านไปแล้ว';

  @override
  String get journeyEmptyTitle => 'การเดินทางเริ่มต้นที่นี่';

  @override
  String get journeyEmptyBody =>
      'เลือกภาคบนแผนที่แล้วแตะจังหวัดที่อยากไป หรือเพิ่มจุดแวะเองก็ได้';
}
