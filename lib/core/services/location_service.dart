import 'package:cloud_firestore/cloud_firestore.dart';

class LocationService {
  LocationService._();

  static Map<String, Map<String, Map<String, List<String>>>> _mergedLocations = {};

  /// Get the locations map loaded from Firestore.
  static Map<String, Map<String, Map<String, List<String>>>> get locations => _mergedLocations;

  static Future<void> init() async {
    try {
      final Map<String, Map<String, Map<String, List<String>>>> newLocations = {};

      final collections = ['location', 'locations', 'custom_locations'];
      for (final collectionName in collections) {
        try {
          final QuerySnapshot<Map<String, dynamic>> snapshot = await FirebaseFirestore.instance
              .collection(collectionName)
              .get();

          for (final doc in snapshot.docs) {
            final data = doc.data();
            final String? state = data['state'] as String?;
            final String? district = data['district'] as String?;
            final String? constituency = data['constituency'] as String?;
            final String? panchayat = data['panchayat'] as String?;

            if (state != null &&
                state.trim().isNotEmpty &&
                district != null &&
                district.trim().isNotEmpty &&
                constituency != null &&
                constituency.trim().isNotEmpty &&
                panchayat != null &&
                panchayat.trim().isNotEmpty) {
              
              final String cleanState = state.trim();
              final String cleanDistrict = district.trim();
              final String cleanConstituency = constituency.trim();
              final String cleanPanchayat = panchayat.trim();

              newLocations.putIfAbsent(cleanState, () => {});
              newLocations[cleanState]!.putIfAbsent(cleanDistrict, () => {});
              newLocations[cleanState]![cleanDistrict]!.putIfAbsent(cleanConstituency, () => []);
              
              final list = newLocations[cleanState]![cleanDistrict]![cleanConstituency]!;
              if (!list.contains(cleanPanchayat)) {
                list.add(cleanPanchayat);
              }
            }
          }
        } catch (_) {}
      }
      
      _mergedLocations = newLocations;
    } catch (e) {
      print('LocationService init error: $e');
    }
  }
}
