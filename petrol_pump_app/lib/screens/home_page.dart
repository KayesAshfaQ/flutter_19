import 'package:material_ui/material_ui.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart';
import 'package:provider/provider.dart';

import '../providers/home_provider.dart';

class HomePage extends StatelessWidget {
  const new({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        backgroundColor: Theme.of(context).colorScheme.inversePrimary,
        title: Text('Home'),
        actions: [
          IconButton(
            icon: Icon(Icons.location_on),
            onPressed: () async {
              await context.read<HomeProvider>().findMyLocation();
            },
          ),
        ],
      ),
      body: Consumer<HomeProvider>(
        builder: (BuildContext context, provider, _) {
          Set<Marker> markers = {};
          for (var place in provider.places) {
            markers.add(
              Marker(
                markerId: MarkerId(place.placeId),
                position: LatLng(place.lat, place.lng),
                infoWindow: InfoWindow(title: place.name),
              ),
            );
          }

          return GoogleMap(
            mapType: MapType.normal,
            initialCameraPosition: CameraPosition(
              target: provider.center,
              zoom: 16,
            ),
            onMapCreated: provider.setMapController,
            myLocationEnabled: true,
            myLocationButtonEnabled: false,
            markers: markers,
          );
        },
      ),
    );
  }
}
