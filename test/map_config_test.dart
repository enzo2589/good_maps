import 'package:flutter_test/flutter_test.dart';
import 'package:good_maps/core/config/map_config.dart';

void main() {
  test('le style cartographique est configuré avec une URL HTTPS', () {
    final uri = Uri.parse(MapConfig.styleUrl);

    expect(uri.scheme, 'https');
    expect(uri.host, isNotEmpty);
  });

  test('les coordonnées initiales correspondent à des coordonnées valides', () {
    expect(MapConfig.lilleLatitude, inInclusiveRange(-90.0, 90.0));

    expect(MapConfig.lilleLongitude, inInclusiveRange(-180.0, 180.0));
  });
}
