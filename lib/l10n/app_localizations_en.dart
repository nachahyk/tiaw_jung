// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for English (`en`).
class AppLocalizationsEn extends AppLocalizations {
  AppLocalizationsEn([String locale = 'en']) : super(locale);

  @override
  String get commonCancel => 'Cancel';

  @override
  String get commonSave => 'Save';

  @override
  String get commonDelete => 'Delete';

  @override
  String get commonSomethingWentWrong => 'Something went wrong';

  @override
  String get navBackToSwitcher => 'Back to Jung Studio';

  @override
  String get tripsTitle => 'My Trips';

  @override
  String get tripsEmptyTitle => 'No trips yet';

  @override
  String get tripsEmptyBody =>
      'Create a trip or join one with a code from a friend.';

  @override
  String get tripsCreateButton => 'Create Trip';

  @override
  String get tripsJoinButton => 'Join Trip';

  @override
  String get tripsLoadError => 'Failed to load trips';

  @override
  String get createTripTitle => 'Create Trip';

  @override
  String get createTripNameLabel => 'Trip Name';

  @override
  String get createTripNameRequired => 'Name is required';

  @override
  String get createTripDestinationLabel => 'Destination (optional)';

  @override
  String get createTripStartDateLabel => 'Start Date';

  @override
  String get createTripEndDateLabel => 'End Date';

  @override
  String get createTripSubmitButton => 'Create Trip';

  @override
  String get joinTripTitle => 'Join Trip';

  @override
  String get joinTripCodeLabel => 'Trip Code';

  @override
  String get joinTripCodeHint => 'e.g. PAI482';

  @override
  String get joinTripSubmitButton => 'Join';

  @override
  String get joinTripNotFound => 'No trip found with that code';

  @override
  String tripDetailDayLabel(int number, String date) {
    return 'Day $number · $date';
  }

  @override
  String get tripDetailEmptyDay => 'Nothing planned yet';

  @override
  String get tripDetailAddStopButton => 'Add Stop';

  @override
  String tripDetailJoinCode(String code) {
    return 'Join code: $code';
  }

  @override
  String get tripMembersTitle => 'Members';

  @override
  String get tripLeaveButton => 'Leave Trip';

  @override
  String get tripLeaveConfirmTitle => 'Leave this trip?';

  @override
  String get tripLeaveConfirmBody =>
      'You\'ll need the join code to come back in.';

  @override
  String get stopFormAddTitle => 'Add Stop';

  @override
  String get stopFormEditTitle => 'Edit Stop';

  @override
  String get stopFormNameLabel => 'What is it?';

  @override
  String get stopFormNameRequired => 'Name is required';

  @override
  String get stopFormDayLabel => 'Day';

  @override
  String get stopFormTimeLabel => 'Time (optional)';

  @override
  String get stopFormAddressLabel => 'Location';

  @override
  String get stopFormAddressHint => 'Tap to pick on map';

  @override
  String get stopFormNoteLabel => 'Note (optional)';

  @override
  String get stopFormSaveButton => 'Save Stop';

  @override
  String get stopFormDeleteButton => 'Remove Stop';

  @override
  String get locationPickerTitle => 'Pick Location';

  @override
  String get locationSearchHint => 'Search for a place';

  @override
  String get locationPickerTapToPlace => 'Tap the map to place a pin';

  @override
  String get locationResolvingAddress => 'Finding address…';

  @override
  String get locationConfirmButton => 'Confirm';

  @override
  String get locationPermissionDenied => 'Location permission denied';

  @override
  String get locationSearchNoResults => 'No results found';

  @override
  String get profileTitle => 'Profile';

  @override
  String get profileGuestName => 'Guest';

  @override
  String get profileGuestBadge => 'Guest account';

  @override
  String get profileEmailLabel => 'Email';

  @override
  String get profilePhoneLabel => 'Phone';

  @override
  String get profileAddressLabel => 'Address';

  @override
  String get profileMemberSinceLabel => 'Member since';

  @override
  String get profileNotSet => 'Not set';

  @override
  String get profileEditButton => 'Edit profile';

  @override
  String get profileEditTitle => 'Edit profile';

  @override
  String get profileFullNameLabel => 'Full name';

  @override
  String get profileFullNameRequired => 'Please enter your name';

  @override
  String get profileSavedMessage => 'Profile updated';

  @override
  String get profileSignOut => 'Sign out';

  @override
  String get profilePreferences => 'Preferences';

  @override
  String get profileLanguage => 'Language';

  @override
  String get profileTheme => 'Theme';

  @override
  String get themeModeSystem => 'Match device';

  @override
  String get themeModeLight => 'Light';

  @override
  String get themeModeDark => 'Dark';

  @override
  String get profileChangePasswordButton => 'Change Password';

  @override
  String get profileChangePasswordTitle => 'Change password';

  @override
  String get profileCurrentPasswordLabel => 'Current Password';

  @override
  String get profileNewPasswordLabel => 'New Password';

  @override
  String get profileConfirmPasswordLabel => 'Confirm New Password';

  @override
  String get profilePasswordTooShort => 'Use at least 6 characters';

  @override
  String get profilePasswordsDoNotMatch => 'Passwords don\'t match';

  @override
  String get profilePasswordMustDiffer =>
      'Choose a password different from your current one';

  @override
  String get profileWrongCurrentPassword => 'Current password is incorrect';

  @override
  String get profilePasswordChanged => 'Your password has been changed.';

  @override
  String get tripDetailPlanOnMapTitle => 'Plan on the map';

  @override
  String get tripDetailPlanOnMapSubtitle =>
      'Pick a region, then tap provinces to add them';

  @override
  String get provincePlannerTitle => 'Plan on the map';

  @override
  String get provincePlannerMapLabel => 'Map of Thailand\'s provinces';

  @override
  String get provincePlannerStepRegion => 'Choose a region';

  @override
  String provincePlannerStepProvince(String region) {
    return 'Choose a province · $region';
  }

  @override
  String get provincePlannerAllRegions => 'All regions';

  @override
  String get provincePlannerRegionHint => 'Tap a region on the map or below';

  @override
  String provincePlannerProvinceCount(int count) {
    return '$count provinces';
  }

  @override
  String get provincePlannerTapHint =>
      'Tap a province on the map or in the list';

  @override
  String get provincePlannerAddButton => 'Add';

  @override
  String get provincePlannerInTrip => 'In your trip';

  @override
  String provincePlannerPickDay(String province) {
    return 'Which day for $province?';
  }

  @override
  String provincePlannerAdded(String province, String date) {
    return 'Added $province on $date';
  }

  @override
  String get regionNorth => 'North';

  @override
  String get regionNortheast => 'Northeast';

  @override
  String get regionCentral => 'Central';

  @override
  String get regionEast => 'East';

  @override
  String get regionWest => 'West';

  @override
  String get regionSouth => 'South';
}
