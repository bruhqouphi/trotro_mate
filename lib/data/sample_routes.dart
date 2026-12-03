import '../models/trotro_route.dart';

/// PLACEHOLDER DATA, used when Supabase isn't configured.
///
/// The stop names are real Kumasi places, but the coordinates are approximate
/// and the lines join stops in straight segments rather than following roads.
/// The fares are made up: they only exist so the fare screen has something
/// to show, and some pairs are left without one on purpose.

const _kejetia = Stop(
  id: 'kejetia',
  name: 'Kejetia',
  lat: 6.6970,
  lng: -1.6235,
);

const sampleRoutes = <TrotroRoute>[
  TrotroRoute(
    id: 'kejetia-knust',
    name: 'Kejetia – KNUST',
    colorHex: '#E65100',
    stops: [
      _kejetia,
      Stop(id: 'asafo', name: 'Asafo', lat: 6.6855, lng: -1.6150),
      Stop(id: 'amakom', name: 'Amakom', lat: 6.6870, lng: -1.6075),
      Stop(
        id: 'anloga-junction',
        name: 'Anloga Junction',
        lat: 6.6880,
        lng: -1.5930,
      ),
      Stop(
        id: 'tech-junction',
        name: 'Tech Junction',
        lat: 6.6840,
        lng: -1.5760,
      ),
      Stop(id: 'knust', name: 'KNUST', lat: 6.6745, lng: -1.5716),
    ],
    fares: [
      Fare(fromIndex: 0, toIndex: 5, pesewas: 700),
      Fare(fromIndex: 0, toIndex: 3, pesewas: 500),
      Fare(fromIndex: 3, toIndex: 5, pesewas: 400),
    ],
  ),
  TrotroRoute(
    id: 'adum-santasi',
    name: 'Adum – Santasi',
    colorHex: '#1565C0',
    stops: [
      Stop(id: 'adum', name: 'Adum', lat: 6.6905, lng: -1.6255),
      Stop(id: 'bantama', name: 'Bantama', lat: 6.6990, lng: -1.6370),
      Stop(id: 'santasi', name: 'Santasi', lat: 6.6630, lng: -1.6480),
    ],
    fares: [Fare(fromIndex: 0, toIndex: 2, pesewas: 600)],
  ),
  TrotroRoute(
    id: 'kejetia-tafo',
    name: 'Kejetia – Tafo',
    colorHex: '#2E7D32',
    stops: [
      _kejetia,
      Stop(id: 'suame', name: 'Suame', lat: 6.7230, lng: -1.6250),
      Stop(id: 'tafo', name: 'Tafo', lat: 6.7350, lng: -1.6060),
    ],
    fares: [
      Fare(fromIndex: 0, toIndex: 2, pesewas: 650),
      Fare(fromIndex: 0, toIndex: 1, pesewas: 450),
    ],
  ),
];
