import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart';
import 'package:stackfood_multivendor/common/widgets/custom_app_bar_widget.dart';
import 'package:stackfood_multivendor/features/google_map/controller/map_controller.dart';

class GoogleMapScreen extends StatefulWidget {
  GoogleMapScreen({super.key});

  @override
  State<GoogleMapScreen> createState() => _GoogleMapScreenState();
}

class _GoogleMapScreenState extends State<GoogleMapScreen> {
  @override
  Widget build(BuildContext context) {
    return GetBuilder<MapController>(builder: (controller) {
      return Scaffold(
        appBar: CustomAppBarWidget(
          title: "Google Map".tr,
          bgColor: Theme.of(context).primaryColor,
          actions: [
            IconButton(
              onPressed: () {
                controller.resetMap();
              },
              icon: Icon(Icons.refresh, color: Theme.of(context).cardColor),
            )
          ],
        ),
        body: GoogleMap(
          initialCameraPosition: CameraPosition(target: controller.initialCameraPosition, zoom: 15),
          markers: controller.markers,
          onTap: (LatLng latLng) {
            controller.addNewMarker(latLng);
          },
          polylines: controller.polyPoints.isNotEmpty
              ? {Polyline(polylineId: PolylineId("route_1"), points: controller.polyPoints, color: Colors.blue, width: 3)}
              : {},
          polygons: controller.polygonPoints.isNotEmpty
              ? {
                  Polygon(
                      polygonId: PolygonId("route_1"),
                      points: controller.polygonPoints,
                      fillColor: Colors.deepOrangeAccent.withValues(alpha: .3),
                      strokeColor: Colors.deepOrangeAccent.withValues(alpha: .5),
                      strokeWidth: 3)
                }
              : {},
        ),
      );
    });
  }
}
