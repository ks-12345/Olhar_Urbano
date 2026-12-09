import 'package:flutter_test/flutter_test.dart';
import 'package:olhar_urbano/services/address_search_service.dart';

void main() {
  AddressSuggestion item(String name, String city, double lat, {double relevance = 0}) =>
      AddressSuggestion(name: name, city: city, latitude: lat, longitude: -47.4,
          countryCode: 'BR', state: 'São Paulo', relevance: relevance);

  test('ordena Limeira, cidades próximas por prioridade e restante por distância', () {
    final results = PhotonAddressSearchService.reorder([
      item('Campinas', 'Campinas', -22.9), item('Mais longe', 'Indaiatuba', -23.1),
      item('Americana', 'Americana', -22.7), item('Centro', 'Limeira', -22.56),
      item('Cordeirópolis', 'Cordeirópolis', -22.48),
    ]);
    expect(results.map((x) => x.city), ['Limeira', 'Cordeirópolis', 'Americana', 'Campinas', 'Indaiatuba']);
  });

  test('remove duplicados aproximados e desempata Limeira por distância', () {
    final results = PhotonAddressSearchService.reorder([
      item('Mesmo local', 'Limeira', -22.50, relevance: 0.8),
      item('Mesmo local', 'Limeira', -22.50001, relevance: 0.8),
      item('Mais relevante longe', 'Limeira', -22.60, relevance: 0.9),
      item('Mais perto', 'Limeira', -22.565, relevance: 0.8),
    ]);
    expect(results, hasLength(3));
    expect(results.first.name, 'Mais relevante longe');
    expect(results[1].name, 'Mais perto');
  });

  test('filtra fora do Brasil e normaliza/limita consulta', () {
    expect(PhotonAddressSearchService.normalize('  shopping   Limeira  '), 'shopping Limeira');
    expect(PhotonAddressSearchService.normalize('Rua Dom Pedro, 123 - Centro, Limeira - SP'), 'Rua Dom Pedro');
    expect(PhotonAddressSearchService.normalize(List.filled(140, 'x').join()), hasLength(100));
    expect(PhotonAddressSearchService.reorder([
      const AddressSuggestion(name: 'Buenos Aires', city: 'Buenos Aires', latitude: -34, longitude: -58, countryCode: 'AR'),
    ]), isEmpty);
  });
}
