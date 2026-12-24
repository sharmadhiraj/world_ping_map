import "dart:async";
import "dart:math";

typedef City = ({String name, double lat, double lng});

const store = (51.5, -0.1);

const cities = <City>[
  (name: "Kathmandu", lat: 27.7, lng: 85.3),
  (name: "New York", lat: 40.7, lng: -74),
  (name: "San Francisco", lat: 37.8, lng: -122.4),
  (name: "Mexico City", lat: 19.4, lng: -99.1),
  (name: "São Paulo", lat: -23.6, lng: -46.6),
  (name: "Buenos Aires", lat: -34.6, lng: -58.4),
  (name: "Bogotá", lat: 4.7, lng: -74.1),
  (name: "Lagos", lat: 6.5, lng: 3.4),
  (name: "Nairobi", lat: -1.3, lng: 36.8),
  (name: "Cape Town", lat: -33.9, lng: 18.4),
  (name: "Cairo", lat: 30, lng: 31.2),
  (name: "Madrid", lat: 40.4, lng: -3.7),
  (name: "Berlin", lat: 52.5, lng: 13.4),
  (name: "Stockholm", lat: 59.3, lng: 18.1),
  (name: "Istanbul", lat: 41, lng: 29),
  (name: "Dubai", lat: 25.2, lng: 55.3),
  (name: "Mumbai", lat: 19.1, lng: 72.9),
  (name: "Bangkok", lat: 13.8, lng: 100.5),
  (name: "Singapore", lat: 1.4, lng: 103.8),
  (name: "Jakarta", lat: -6.2, lng: 106.8),
  (name: "Tokyo", lat: 35.7, lng: 139.7),
  (name: "Seoul", lat: 37.6, lng: 127),
  (name: "Sydney", lat: -33.9, lng: 151.2),
  (name: "Auckland", lat: -36.8, lng: 174.8),
  (name: "Toronto", lat: 43.7, lng: -79.4),
];

/// Stands in for your own socket, push messages or database stream.
Stream<City> liveOrders() {
  final random = Random();
  return Stream.periodic(
    const Duration(milliseconds: 650),
    (_) => cities[random.nextInt(cities.length)],
  );
}
