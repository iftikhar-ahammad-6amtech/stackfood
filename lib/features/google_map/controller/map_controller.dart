import 'package:geolocator/geolocator.dart';
import 'package:get/get.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart';

class MapController extends GetxController implements GetxService {
  LatLng initialCameraPosition = LatLng(23.825906, 90.377854);
  Set<Marker> markers = {};
  bool isLineDrawable = true;

  List<LatLng> polyPoints = [];
  List<LatLng> polygonPoints = [];

  void addNewMarker(LatLng latLng) {
    print("-------------is line drawable = $isLineDrawable");
    print("Polypoints are- $polyPoints");
    if (isLineDrawable) {
      addPolyPoints(latLng);
    }
  }

  void addPolyPoints(LatLng latLng) {
    if (polyPoints.isEmpty) {
      polyPoints.add(latLng);
      initialCameraPosition = latLng;
      update();
      // markers.add(Marker(
      //     markerId: MarkerId('marker_${markers.length}'),
      //     position: latLng,
      //     onTap: () {
      //       if (polyPoints.length > 2 && isLineDrawable) {
      //         polyPoints.add(polyPoints[0]);
      //         isLineDrawable = false;
      //         update();
      //       }
      //     }));
    } else {
      if (!measureTolareableDistance(latLng) && polyPoints.length == 1) {
        polyPoints.add(latLng);
        markers.add(Marker(markerId: MarkerId('marker_${markers.length}'), position: latLng));
      } else if (!measureTolareableDistance(latLng) && polyPoints.length >= 2) {
        polyPoints.add(latLng);
        markers.add(Marker(markerId: MarkerId('marker_${markers.length}'), position: latLng));
      } else if (measureTolareableDistance(latLng) && polyPoints.length > 2) {
        polyPoints.add(polyPoints[0]);
        markers.add(Marker(markerId: MarkerId('marker_${markers.length}'), position: latLng));
        isLineDrawable = false;
        polygonPoints = List.from(polyPoints);
        polyPoints = [];
      }
      update();
    }
  }

  measureTolareableDistance(LatLng latLng) {
    double distance = Geolocator.distanceBetween(initialCameraPosition.latitude, initialCameraPosition.longitude, latLng.latitude, latLng.longitude);
    if (distance <= 29.975067397502492) {
      return true;
    } else {
      return false;
    }
  }

  void resetMap() {
    initialCameraPosition = LatLng(23.825906, 90.377854);
    markers = {};
    isLineDrawable = true;
    polygonPoints = [];
    polyPoints = [];
    update();
  }
}
