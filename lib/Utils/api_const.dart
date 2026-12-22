class ApiConst {
  ApiConst._();
  static ApiConst apiConst = ApiConst._();

  static const String basUrl = "https://makcautomations.com/crmapi/public/api/";

  static const String login = "${basUrl}login";
  static const String signup = "${basUrl}signup";
  static const String checkMobile = "${basUrl}check-mobile";
  static const String fetchServiceBanner = "${basUrl}fetch-service-banner";
  static const String fetchProfile = "${basUrl}fetch-profile";
  static const String addComplaint = "${basUrl}addComplaint";
  static const String fetchComplaint = "${basUrl}fetchComplaint";
  static const String fetchFamilyMember = "${basUrl}fetch-family-member-list";
  static const String removeMember = "${basUrl}removeFamilyMember/";
  static const String addFamilyMember = "${basUrl}addFamilyMember";
  static const String fetchService = "${basUrl}fetch-service-logo";
  static const String activeServicesForRequest =
      "${basUrl}activeServicesforRequest";
  static const String addServiceRequest = "${basUrl}addServiceRequest";
  static const String fetchServiceRequestList =
      "${basUrl}fetch-service-request-list";

  // New Dashboard Project Endpoints (user_type == 5)
  static const String fetchOnGoingProject = "${basUrl}fetchOnGoingProject";
  static const String fetchCompleteProject = "${basUrl}fetchCompleteProject";
  static String revProject(int id) => "${basUrl}rev-project/$id";
  static String updateOnGoingProjectCredentials(int id) =>
      "${basUrl}updateOnGoingProjectCredentials/$id";
  static String updateOnGoingProjectInstalled(int id) =>
      "${basUrl}updateOnGoingProjectInstalled/$id";

  // Delivery Challan (DC) Endpoints
  static String fetchDC(String status) => "${basUrl}fetchDC/$status";
  static String dcDetail(int id) => "${basUrl}dc/$id";
  static String updateDcStatus(int id) => "${basUrl}dcs/$id/status";
}
