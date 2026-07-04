abstract class LocationEvent {}

class ChangeStateSelection extends LocationEvent {
  final String? state;
  ChangeStateSelection(this.state);
}

class ChangeDistrictSelection extends LocationEvent {
  final String? district;
  ChangeDistrictSelection(this.district);
}

class ChangeConstituencySelection extends LocationEvent {
  final String? constituency;
  ChangeConstituencySelection(this.constituency);
}

class ChangePanchayatSelection extends LocationEvent {
  final String? panchayat;
  ChangePanchayatSelection(this.panchayat);
}

class ToggleCustomState extends LocationEvent {}

class ToggleCustomDistrict extends LocationEvent {}

class ToggleCustomConstituency extends LocationEvent {}

class ToggleCustomPanchayat extends LocationEvent {}

class SaveLocationEntry extends LocationEvent {
  final String state;
  final String district;
  final String constituency;
  final String panchayat;

  SaveLocationEntry({
    required this.state,
    required this.district,
    required this.constituency,
    required this.panchayat,
  });
}

class DeleteLocationHierarchyEvent extends LocationEvent {
  final String state;
  final String? district;
  final String? constituency;
  final String? panchayat;

  DeleteLocationHierarchyEvent({
    required this.state,
    this.district,
    this.constituency,
    this.panchayat,
  });
}

class ClearStatusMessages extends LocationEvent {}

class UpdateSearchQuery extends LocationEvent {
  final String query;
  UpdateSearchQuery(this.query);
}

class ResetCustomToggles extends LocationEvent {}

class FetchLocations extends LocationEvent {}
