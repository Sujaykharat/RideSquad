import 'package:flutter/material.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart';

class TestMapScreen extends StatelessWidget {
  const TestMapScreen({super.key});

  @override
  Widget build(BuildContext context) {
    // Initial camera position pointing at New Delhi
    const CameraPosition _initialPosition = CameraPosition(
      target: LatLng(28.6139, 77.2090),
      zoom: 12,
    );

    return Scaffold(
      appBar: AppBar(
        title: const Text('RideSquad Map Test'),
        elevation: 2,
      ),
      body: const GoogleMap(
        initialCameraPosition: _initialPosition,
        mapType: MapType.normal,
        myLocationEnabled: false,
        zoomControlsEnabled: true,
        compassEnabled: true,
      ),
    );
  }
}
