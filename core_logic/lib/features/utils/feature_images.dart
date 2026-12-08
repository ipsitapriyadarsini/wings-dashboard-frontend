class FeatureImages {
  static const String imagesDirLocation = 'packages/core_logic/lib/res/images/';

  static final String wingsLogo = _getLocation('wings_logo.svg');
  static final String userIcon = _getLocation('user-icon.svg');

  static final String dashboard = _getLocation('dashboard.svg');
  static final String dashboardActive = _getLocation('dashboard-active.svg');

  static final String scorecard = _getLocation('scorecard.svg');
  static final String scorecardActive = _getLocation('scorecard-active.svg');

  static final String attendance = _getLocation('attedance.svg');
  static final String attendanceActive = _getLocation('attedance-active.svg');

  static final String checklist = _getLocation('checklist-not-active.svg');
  static final String checklistActive = _getLocation('checklist-active.svg');

  static final String rating = _getLocation('rating.svg');
  static final String ratingActive = _getLocation('rating-active.svg');

  static final String documents = _getLocation('documents.svg');
  static final String documentsActive = _getLocation('documents-active.svg');
  static final String documentsUnselected = documents;
  static final String downloadIcon = _getLocation('download_icon.svg');
  static final String chipCompany = _getLocation('chip_company.svg');

  static final String leaderboard = _getLocation('leaderboard.svg');
  static final String leaderboardActive =
      _getLocation('leaderboard-active.svg');

  static final String location = _getLocation('location.svg');
  static final String company = _getLocation('company.svg');
  static final String cafeteria = _getLocation('cafeteria.svg');
  static final String siteManager = _getLocation('sm.svg');
  static final String areaManager = _getLocation('am.svg');
  static final String vendor = _getLocation('vender.svg');

  static final String bar = _getLocation('bar.svg');
  static final String disclaimer = _getLocation('disclaimer.svg');
  static final String info = _getLocation('info.svg');
  static final String errorRetryIcon = _getLocation('error_retry_icon.svg');
  static final String scoreNotAvailable =
      _getLocation('score_not_available.svg');

  static String _getLocation(String name) {
    return imagesDirLocation + name;
  }
}
