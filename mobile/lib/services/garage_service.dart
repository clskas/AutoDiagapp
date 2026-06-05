class Garage {
  final String id;
  final String name;
  final String address;
  final String city;
  final String postalCode;
  final String phone;
  final double rating;
  final int reviews;
  final List<String> specialties;
  final List<String> brands;
  final bool certified;
  final double lat;
  final double lng;
  final String hours;

  const Garage({
    required this.id,
    required this.name,
    required this.address,
    required this.city,
    required this.postalCode,
    required this.phone,
    required this.rating,
    required this.reviews,
    required this.specialties,
    required this.brands,
    required this.hours,
    this.certified = false,
    this.lat = 0,
    this.lng = 0,
  });
}

class GarageService {
  static final List<Garage> _garages = [
    Garage(id: 'g1', name: 'Garage du Centre', address: '12 Rue de la République',
      city: 'Paris', postalCode: '75011', phone: '01 42 00 11 22',
      rating: 4.5, reviews: 128,
      specialties: ['Moteur', 'Électronique', 'Diagnostic OBD'],
      brands: ['Toutes marques'], hours: 'Lun-Ven 8h-18h, Sam 9h-12h', certified: true),
    Garage(id: 'g2', name: 'AutoExpert 75', address: '45 Avenue de la Grande Armée',
      city: 'Paris', postalCode: '75016', phone: '01 45 00 33 44',
      rating: 4.7, reviews: 203,
      specialties: ['Boîte automatique', 'Diagnostic', 'Climatisation'],
      brands: ['Toyota', 'Honda', 'Mercedes', 'BMW'], hours: 'Lun-Ven 7h-19h', certified: true),
    Garage(id: 'g3', name: 'Mécanique Moderne', address: '78 Boulevard Voltaire',
      city: 'Lyon', postalCode: '69003', phone: '04 72 00 55 66',
      rating: 4.3, reviews: 87,
      specialties: ['Distribution', 'Freinage', 'Suspension'],
      brands: ['Peugeot', 'Citroën', 'Renault'], hours: 'Lun-Ven 8h-18h30'),
    Garage(id: 'g4', name: 'Garage Stéphane', address: '3 Rue des Artisans',
      city: 'Marseille', postalCode: '13008', phone: '04 91 00 77 88',
      rating: 4.6, reviews: 156,
      specialties: ['Diesel', 'Turbo', 'AdBlue', 'FAP'],
      brands: ['Toutes marques'], hours: 'Lun-Sam 8h-19h', certified: true),
    Garage(id: 'g5', name: 'Électro Auto Diagnostic', address: '28 Rue du Faubourg',
      city: 'Bordeaux', postalCode: '33000', phone: '05 56 00 99 00',
      rating: 4.8, reviews: 94,
      specialties: ['Électronique', 'Diagnostic OBD', 'Hybride', 'Électrique'],
      brands: ['Toyota', 'Renault', 'Tesla', 'Nissan'], hours: 'Lun-Ven 9h-18h', certified: true),
    Garage(id: 'g6', name: 'Garage du Pont', address: '15 Avenue Jean Jaurès',
      city: 'Lille', postalCode: '59000', phone: '03 20 00 11 33',
      rating: 4.2, reviews: 71,
      specialties: ['Vidange', 'Pneus', 'Freinage'],
      brands: ['Toutes marques'], hours: 'Lun-Ven 8h-17h30'),
    Garage(id: 'g7', name: 'ProMeca 31', address: '56 Route de Toulouse',
      city: 'Toulouse', postalCode: '31000', phone: '05 61 00 44 55',
      rating: 4.4, reviews: 112,
      specialties: ['Moteur', 'Transmission', 'Diagnostic'],
      brands: ['Peugeot', 'Renault', 'Volkswagen'], hours: 'Lun-Ven 7h30-18h', certified: true),
    Garage(id: 'g8', name: 'Garage Vert et Bleu', address: '9 Rue de la Libération',
      city: 'Nantes', postalCode: '44000', phone: '02 40 00 66 77',
      rating: 4.1, reviews: 63,
      specialties: ['Électrique', 'Hybride', 'Diagnostic OBD'],
      brands: ['Renault', 'Tesla', 'BMW'], hours: 'Lun-Ven 8h-18h'),
    Garage(id: 'g9', name: 'Rapid\'Auto Strasbourg', address: '22 Route de l\'Hôpital',
      city: 'Strasbourg', postalCode: '67000', phone: '03 88 00 88 99',
      rating: 4.0, reviews: 48,
      specialties: ['Vidange rapide', 'Pneus', 'Freinage'],
      brands: ['Toutes marques'], hours: 'Lun-Sam 8h-20h'),
    Garage(id: 'g10', name: 'Garage Belle-Alliance', address: '33 Rue de la Paix',
      city: 'Nice', postalCode: '06000', phone: '04 93 00 11 22',
      rating: 4.9, reviews: 42,
      specialties: ['Haute précision', 'Moteur sport', 'Préparation'],
      brands: ['BMW', 'Mercedes', 'Porsche', 'Audi'], hours: 'Lun-Ven 9h-18h', certified: true),
    Garage(id: 'g11', name: 'Auto Diagnostic Center', address: '17 Rue des Docks',
      city: 'Le Havre', postalCode: '76600', phone: '02 35 00 33 44',
      rating: 4.3, reviews: 55,
      specialties: ['Diagnostic OBD', 'Électronique', 'AdBlue'],
      brands: ['Toutes marques'], hours: 'Lun-Ven 8h-18h', certified: true),
    Garage(id: 'g12', name: 'Garage Notre-Dame', address: '5 Place du Marché',
      city: 'Rennes', postalCode: '35000', phone: '02 99 00 55 66',
      rating: 4.2, reviews: 38,
      specialties: ['Moteur diesel', 'Distribution', 'Freinage'],
      brands: ['Peugeot', 'Citroën', 'Ford'], hours: 'Lun-Ven 8h-17h30'),
  ];

  List<Garage> get all => _garages;

  List<Garage> search(String query) {
    final q = query.toLowerCase();
    if (q.isEmpty) return _garages;
    return _garages.where((g) =>
      g.name.toLowerCase().contains(q) ||
      g.city.toLowerCase().contains(q) ||
      g.postalCode.contains(q) ||
      g.specialties.any((s) => s.toLowerCase().contains(q)) ||
      g.brands.any((b) => b.toLowerCase().contains(q))
    ).toList();
  }

  List<Garage> filterByCity(String city) {
    return _garages.where((g) => g.city.toLowerCase() == city.toLowerCase()).toList();
  }

  List<Garage> get certifiedGarages => _garages.where((g) => g.certified).toList();

  List<String> get availableCities =>
    _garages.map((g) => g.city).toSet().toList()..sort();
}
