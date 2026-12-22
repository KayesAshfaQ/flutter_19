import 'package:geolocator/geolocator.dart';
import 'package:material_ui/material_ui.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart';
import 'package:petrol_pump_app/models/place.dart';
import 'package:provider/provider.dart';

import '../providers/home_provider.dart';

class HomePage extends StatelessWidget {
  const HomePage({super.key});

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
                icon: BitmapDescriptor.defaultMarkerWithHue(
                  BitmapDescriptor.hueMagenta,
                ),
                onTap: () {
                  _showPumpDetails(context, place, provider);
                },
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
            polylines: provider.polylines,
          );
        },
      ),
    );
  }

  void _showPumpDetails(
    BuildContext context,
    Place place,
    HomeProvider provider,
  ) {
    provider.fetchPetrolPumpDetails(place.placeId);

    final distanceMeters = Geolocator.distanceBetween(
      provider.center.latitude,
      provider.center.longitude,
      place.lat,
      place.lng,
    );

    final distanceKm = distanceMeters / 1000;

    showModalBottomSheet(
      context: context,
      builder: (context) {
        return Container(
          height: 200,
          color: Colors.white,
          child: Consumer<HomeProvider>(
            builder: (context, provider, _) {
              return Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Column(
                        children: [
                          Text(place.name),
                          Text('Distance: $distanceKm km'),
                        ],
                      ),
                      Spacer(),
                      ElevatedButton(
                        onPressed: () {
                          provider.fetchRoute(LatLng(place.lat, place.lng));
                        },
                        child: Text('Directions'),
                      ),
                    ],
                  ),
                  Divider(),
                  if (provider.isLoadingDetails) ...[
                    Center(child: const CircularProgressIndicator()),
                  ] else if (provider.placeDetails != null) ...[
                    Text('Address: ${provider.placeDetails!.formattedAddress}'),
                    Text(
                      'Phone: ${provider.placeDetails!.formattedPhoneNumber}',
                    ),
                    Text(
                      'Rating: ${provider.placeDetails!.rating} (${provider.placeDetails!.userRatingsTotal})',
                    ),

                    Text('Open Now: ${provider.placeDetails!.openNow}'),
                  ],
                ],
              );
            },
          ),
        );
      },
    );
  }
}
