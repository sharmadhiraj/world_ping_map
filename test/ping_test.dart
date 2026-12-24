import "package:flutter_test/flutter_test.dart";
import "package:world_ping_map/world_ping_map.dart";

void main() {
  test("finds countries in any case", () {
    expect(countryLocation("np"), (28.3, 83.6));
    expect(countryLocation("ZZ"), isNull);
  });

  test("country ping lands on the country and keeps its options", () {
    final ping = Ping.country("NP", label: "Order", data: 7);
    expect((ping.lat, ping.lng), countryLocation("NP"));
    expect(ping.label, "Order");
    expect(ping.data, 7);
  });

  test("unknown codes throw in Ping.country and are skipped when live", () {
    expect(() => Ping.country("ZZ"), throwsArgumentError);
    expect(PingController().pingCountry("ZZ"), isFalse);
    expect(PingController().pingCountry("NP"), isTrue);
  });
}
