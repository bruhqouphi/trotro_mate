import '../models/trotro_route.dart';

/// PLACEHOLDER DATA for building the map screen.
///
/// The stop names are real Kumasi places, but the coordinates are approximate
/// and the lines join stops in straight segments rather than following roads.
/// Replace this with surveyed routes (e.g. from Supabase) before relying on it.
const sampleRoutes = <TrotroRoute>[
  TrotroRoute(
    id: 'kejetia-knust',
    name: 'Kejetia – KNUST',
    colorHex: '#E65100',
    stops: [
      Stop(name: 'Kejetia', lat: 6.6970, lng: -1.6235),
      Stop(name: 'Asafo', lat: 6.6855, lng: -1.6150),
      Stop(name: 'Amakom', lat: 6.6870, lng: -1.6075),
      Stop(name: 'Anloga Junction', lat: 6.6880, lng: -1.5930),
      Stop(name: 'Tech Junction', lat: 6.6840, lng: -1.5760),
      Stop(name: 'KNUST', lat: 6.6745, lng: -1.5716),
    ],
  ),
  TrotroRoute(
    id: 'adum-santasi',
    name: 'Adum – Santasi',
    colorHex: '#1565C0',
    stops: [
      Stop(name: 'Adum', lat: 6.6905, lng: -1.6255),
      Stop(name: 'Bantama', lat: 6.6990, lng: -1.6370),
      Stop(name: 'Santasi', lat: 6.6630, lng: -1.6480),
    ],
  ),
  TrotroRoute(
    id: 'kejetia-tafo',
    name: 'Kejetia – Tafo',
    colorHex: '#2E7D32',
    stops: [
      Stop(name: 'Kejetia', lat: 6.6970, lng: -1.6235),
      Stop(name: 'Suame', lat: 6.7230, lng: -1.6250),
      Stop(name: 'Tafo', lat: 6.7350, lng: -1.6060),
    ],
  ),
];
