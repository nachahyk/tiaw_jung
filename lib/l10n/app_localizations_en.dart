// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for English (`en`).
class AppLocalizationsEn extends AppLocalizations {
  AppLocalizationsEn([String locale = 'en']) : super(locale);

  @override
  String get locationOpenInGoogleMaps => 'Open in Google Maps';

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
  String get createTripTitle => 'New trip';

  @override
  String get createTripNameLabel => 'Trip name';

  @override
  String get createTripNameRequired => 'Name is required';

  @override
  String get createTripDestinationLabel => 'Destination (optional)';

  @override
  String get createTripStartDateLabel => 'Start';

  @override
  String get createTripEndDateLabel => 'End';

  @override
  String get createTripSubmitButton => 'Create trip & pick regions';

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
  String get tripDetailInviteHint => 'Invite friends with code';

  @override
  String get tripDetailCopyCode => 'Copy';

  @override
  String tripDetailCodeCopied(String code) {
    return 'Copied $code — send it to friends so they can join';
  }

  @override
  String tripDetailDayNumber(int number) {
    return 'Day $number';
  }

  @override
  String get tripDetailAddShort => 'Add';

  @override
  String tripDetailAddToDay(int number) {
    return 'Add a stop to Day $number';
  }

  @override
  String get homePickTripTitle => 'Plan in which trip?';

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
  String get stopFormAddTime => 'Add time';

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
  String get locationSearchHint => 'Search, or paste a Google Maps link';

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
  String get locationLinkUnreadable =>
      'Couldn\'t read this short link here. In Google Maps, copy the pin\'s coordinates (like 13.7563, 100.5018) and paste them instead.';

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
  String get provincePlannerTitle => 'Plan on the map';

  @override
  String get provincePlannerMapLabel => 'Map of Thailand\'s provinces';

  @override
  String get provincePlannerStepRegion => 'Choose a region';

  @override
  String provincePlannerStepProvince(String region) {
    return 'Pick provinces · $region';
  }

  @override
  String get provincePlannerAllRegions => 'All regions';

  @override
  String provincePlannerProvinceCount(int count) {
    return '$count provinces';
  }

  @override
  String get provincePlannerTapHint =>
      'Tap a province on the map or in the list';

  @override
  String provincePlannerPopularSpot(String place) {
    return 'Must-see: $place';
  }

  @override
  String get provincePlannerAddButton => 'Add';

  @override
  String get provincePlannerInTrip => 'In your trip';

  @override
  String provincePlannerPickDay(String province) {
    return 'Which day for $province?';
  }

  @override
  String provincePlannerAdded(String province, int day) {
    return 'Added $province on Day $day';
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

  @override
  String get createTripNameHint => 'Slow north loop';

  @override
  String get createTripDestinationHint => 'Chiang Mai, Nan…';

  @override
  String get createTripPickDate => 'Pick a date';

  @override
  String get createTripEndBeforeStart => 'The end date is before the start';

  @override
  String get createTripWhoGoing => 'Who\'s going';

  @override
  String get createTripWhoGoingBody =>
      'After creating, share the trip\'s join code with friends';

  @override
  String get homeGreeting => 'สวัสดี, traveller';

  @override
  String homeGreetingName(String name) {
    return 'สวัสดี, $name';
  }

  @override
  String get homeTitle => 'Where to next?';

  @override
  String get homeSearchHint => 'Search trips or provinces';

  @override
  String get homeOpenMap => 'Map';

  @override
  String get homeNavHome => 'Home';

  @override
  String get homeNextTrip => 'Your next trip';

  @override
  String homeNextTripIn(int days) {
    return 'Next trip · in $days days';
  }

  @override
  String get homeTripNow => 'Happening now';

  @override
  String get homeExploreByRegion => 'Explore by region';

  @override
  String homeExploreRegion(String region) {
    return 'Explore $region';
  }

  @override
  String get homeSeeMap => 'See map';

  @override
  String get homePickedForYou => 'Picked for you';

  @override
  String get homePlacesMatching => 'Provinces';

  @override
  String get homeNoTripsMatch => 'No trips match your search';

  @override
  String get homeCreateTripFirst =>
      'Create a trip first, then plan it on the map';

  @override
  String provincePlannerStepOf(int step, int total) {
    return 'Step $step of $total';
  }

  @override
  String provincePlannerChooseIn(String region) {
    return 'Choose provinces in $region';
  }

  @override
  String get provincePlannerListView => 'Cards';

  @override
  String get provincePlannerMapView => 'Map';

  @override
  String provincePlannerAddedCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count provinces added',
      one: '1 province added',
      zero: 'No provinces added yet',
    );
    return '$_temp0';
  }

  @override
  String provincePlannerAboutDays(int days, String region) {
    return 'About $days days in $region';
  }

  @override
  String get provincePlannerViewTrip => 'View trip';

  @override
  String placeAddToTrip(String place) {
    return 'Add $place to the trip';
  }

  @override
  String placeRemoveFromTrip(String place) {
    return 'Remove $place from the trip';
  }

  @override
  String placeDays(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count days',
      one: '1 day',
    );
    return '$_temp0';
  }

  @override
  String placeDaysUnit(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'days',
      one: 'day',
    );
    return '$_temp0';
  }

  @override
  String get placeSeeDetails => 'See details';

  @override
  String get placeRemoveButton => 'Remove';

  @override
  String get placeAbout => 'About';

  @override
  String get placeGoodToKnow => 'Good to know';

  @override
  String get placeBestTime => 'Best time';

  @override
  String get placeStay => 'Stay';

  @override
  String get placeThingsToDo => 'Things to do';

  @override
  String get placeAddToATrip => 'Add to a trip';

  @override
  String get placeChooseTrip => 'Add to which trip?';

  @override
  String get placeNoTrips => 'You don\'t have a trip yet.';

  @override
  String placeAddToDay(int day) {
    return 'Add to Day $day';
  }

  @override
  String get placePickAnotherDay => 'Pick another day';

  @override
  String placeInTripOnDay(int day) {
    return 'In your trip · Day $day';
  }

  @override
  String tripDetailTravellers(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count travellers',
      one: '1 traveller',
    );
    return '$_temp0';
  }

  @override
  String get journeyDone => 'Done';

  @override
  String get journeyEmptyTitle => 'Your journey starts here';

  @override
  String get journeyEmptyBody =>
      'Pick a region on the map and tap the provinces you want to visit, or add a stop by hand.';
}
