class KnownIssue {
  final String id;
  final String make;
  final String model;
  final List<int> years;
  final String title;
  final String description;
  final String symptom;
  final String cause;
  final String solution;
  final String severity;
  final int frequency;
  final int avgRepairCost;

  const KnownIssue({
    required this.id,
    required this.make,
    required this.model,
    required this.years,
    required this.title,
    required this.description,
    required this.symptom,
    required this.cause,
    required this.solution,
    required this.severity,
    required this.frequency,
    required this.avgRepairCost,
  });

  bool get isCritical => severity == 'r';
  bool get isWarning => severity == 'o';
}

class CommunityService {
  static final List<KnownIssue> _issues = [
    // Toyota
    KnownIssue(id: 't1', make: 'Toyota', model: 'Corolla', years: [2009, 2010, 2011, 2012, 2013, 2014],
      title: 'Faisceau électrique direction assistée',
      description: 'Défaillance du connecteur électrique de la direction assistée.',
      symptom: 'Voyant direction assistée allumé, direction dure par moments',
      cause: 'Corrosion des connecteurs électriques sous le volant',
      solution: 'Nettoyage et remplacement du connecteur électrique',
      severity: 'o', frequency: 65, avgRepairCost: 180),
    KnownIssue(id: 't2', make: 'Toyota', model: 'Corolla', years: [2010, 2011, 2012, 2013],
      title: 'Consommation d\'huile excessive',
      description: 'Moteur 1.8L consomme de l\'huile de manière anormale.',
      symptom: 'Niveau d\'huile bas entre les vidanges, fumée bleue à l\'accélération',
      cause: 'Segments de piston usés ou joints de queue de soupape défectueux',
      solution: 'Remplacement des segments et joints, ou changement moteur si avancé',
      severity: 'r', frequency: 45, avgRepairCost: 1200),
    KnownIssue(id: 't3', make: 'Toyota', model: 'Corolla', years: [2007, 2008, 2009, 2010],
      title: 'Capteur d\'oxygène défaillant',
      description: 'Le capteur O2 amont tombe en panne prématurément.',
      symptom: 'Voyant moteur allumé (P0420), consommation en hausse',
      cause: 'Encrassement par combustion riche ou additifs carburant',
      solution: 'Remplacement du capteur O2 amont',
      severity: 'o', frequency: 55, avgRepairCost: 250),
    KnownIssue(id: 't4', make: 'Toyota', model: 'Yaris', years: [2012, 2013, 2014, 2015, 2016],
      title: 'Embrayage prématuré',
      description: 'Usure anormale de l\'embrayage sur boîte manuelle.',
      symptom: 'Patinage en montée, odeur de brûlé, difficulté à passer les vitesses',
      cause: 'Butée d\'embrayage défectueuse et kit de qualité insuffisante',
      solution: 'Remplacement complet du kit d\'embrayage',
      severity: 'o', frequency: 40, avgRepairCost: 800),
    KnownIssue(id: 't5', make: 'Toyota', model: 'Rav4', years: [2013, 2014, 2015, 2016, 2017],
      title: 'Bruit de transmission arrière',
      description: 'Bruit de bourdonnement provenant du différentiel arrière.',
      symptom: 'Bruit de roulement en accélération, plus fort dans les virages',
      cause: 'Usure des roulements du différentiel arrière',
      solution: 'Remplacement des roulements et vidange du différentiel',
      severity: 'o', frequency: 35, avgRepairCost: 650),
    // Peugeot
    KnownIssue(id: 'p1', make: 'Peugeot', model: '308', years: [2013, 2014, 2015, 2016, 2017],
      title: 'AdBlue et SCR défaillants',
      description: 'Problème récurrent du système AdBlue et vanne SCR.',
      symptom: 'Voyant antipollution, message "Défaut antipollution", perte de puissance',
      cause: 'Cristallisation de l\'AdBlue dans le circuit ou vanne SCR défectueuse',
      solution: 'Nettoyage du circuit AdBlue ou remplacement vanne SCR',
      severity: 'r', frequency: 70, avgRepairCost: 900),
    KnownIssue(id: 'p2', make: 'Peugeot', model: '308', years: [2010, 2011, 2012, 2013],
      title: 'Courroie de distribution prématurée',
      description: 'Dégradation anormale de la courroie de distribution sur moteurs THP.',
      symptom: 'Bruit anormal moteur, risque de casse moteur',
      cause: 'Mauvaise qualité de la courroie d\'origine, bain d\'huile agressif',
      solution: 'Remplacement de la courroie avec kit renforcé',
      severity: 'r', frequency: 60, avgRepairCost: 1100),
    KnownIssue(id: 'p3', make: 'Peugeot', model: '3008', years: [2016, 2017, 2018, 2019],
      title: 'Batterie 48V hybride',
      description: 'Défaillance de la batterie 48V du système hybride léger.',
      symptom: 'Message "Défaut hybride", arrêt du stop/start',
      cause: 'Cellules défectueuses dans le pack batterie',
      solution: 'Remplacement du module batterie 48V sous garantie',
      severity: 'r', frequency: 40, avgRepairCost: 2500),
    // Renault
    KnownIssue(id: 'r1', make: 'Renault', model: 'Clio', years: [2012, 2013, 2014, 2015],
      title: 'Faisceau électrique hayon',
      description: 'Casse des fils électriques dans le soufflet du hayon.',
      symptom: 'Essuie-glace arrière ne fonctionne plus, éclairage de plaque défaillant',
      cause: 'Fatigue des conducteurs dans la gaine du hayon',
      solution: 'Réparation ou remplacement du faisceau hayon',
      severity: 'o', frequency: 75, avgRepairCost: 200),
    KnownIssue(id: 'r2', make: 'Renault', model: 'Clio', years: [2016, 2017, 2018, 2019],
      title: 'Boîte EDC (double embrayage)',
      description: 'À-coups et vibrations de la boîte de vitesses robotisée.',
      symptom: 'À-coups au démarrage et aux changements de rapports',
      cause: 'Usure prématurée des disques d\'embrayage ou huile de boîte dégradée',
      solution: 'Réinitialisation calculateur boîte, vidange, ou remplacement embrayage',
      severity: 'r', frequency: 50, avgRepairCost: 1500),
    KnownIssue(id: 'r3', make: 'Renault', model: 'Duster', years: [2015, 2016, 2017, 2018],
      title: 'Amortisseurs avant bruyants',
      description: 'Bruit de claquement à l\'avant sur les Duster.',
      symptom: 'Claquement en franchissement de dos d\'âne ou trous',
      cause: 'Coupelles d\'amortisseur défectueuses',
      solution: 'Remplacement des coupelles et butées d\'amortisseur',
      severity: 'b', frequency: 55, avgRepairCost: 300),
    // Honda
    KnownIssue(id: 'h1', make: 'Honda', model: 'Civic', years: [2012, 2013, 2014, 2015],
      title: 'Airbag conducteur défectueux',
      description: 'Rappel constructeur pour airbag Takata défectueux.',
      symptom: 'Voyant airbag allumé',
      cause: 'Gaz propulseur instable pouvant projeter des fragments',
      solution: 'Remplacement de l\'airbag conducteur sous rappel gratuit',
      severity: 'r', frequency: 80, avgRepairCost: 0),
    KnownIssue(id: 'h2', make: 'Honda', model: 'HR-V', years: [2015, 2016, 2017, 2018],
      title: 'Système d\'infodivertissement',
      description: 'L\'écran tactile se fige ou redémarre aléatoirement.',
      symptom: 'Écran tactile lent, freeze, redémarrage intempestif',
      cause: 'Surmémorisation du buffer ou défaillance carte mère',
      solution: 'Mise à jour logicielle ou remplacement de l\'unité',
      severity: 'b', frequency: 45, avgRepairCost: 400),
    KnownIssue(id: 'h3', make: 'Honda', model: 'Civic', years: [2016, 2017, 2018, 2019],
      title: 'Fuite d\'huile turbo',
      description: 'Fuite d\'huile au niveau du turbocompresseur.',
      symptom: 'Fumée bleue, baisse de puissance, voyant moteur',
      cause: 'Défaut d\'étanchéité des joints du turbo',
      solution: 'Remplacement des joints ou du turbo si nécessaire',
      severity: 'o', frequency: 35, avgRepairCost: 1200),
    // Volkswagen
    KnownIssue(id: 'v1', make: 'Volkswagen', model: 'Golf', years: [2012, 2013, 2014, 2015, 2016],
      title: 'DSG 7 rapports à problème',
      description: 'La boîte DSG7 présente des à-coups et des hésitations.',
      symptom: 'Hésitation au démarrage, à-coups, voyant boîte',
      cause: 'Huile de boîte contaminée ou méchatronique défectueuse',
      solution: 'Vidange boîte DSG + recalibration ou remplacement méchatronique',
      severity: 'r', frequency: 55, avgRepairCost: 1800),
    KnownIssue(id: 'v2', make: 'Volkswagen', model: 'Passat', years: [2013, 2014, 2015, 2016],
      title: 'Vanne EGR encrassée',
      description: 'Encrassement massif de la vanne EGR sur moteurs TDI.',
      symptom: 'Perte de puissance, voyant antipollution, mode dégradé',
      cause: 'Conduite urbaine et courtes distances, FAP bouché',
      solution: 'Nettoyage vanne EGR et FAP, reprogrammation',
      severity: 'o', frequency: 70, avgRepairCost: 450),
    // BMW
    KnownIssue(id: 'b1', make: 'BMW', model: 'Serie 3', years: [2010, 2011, 2012, 2013, 2014, 2015],
      title: 'Casse du tendeur de chaîne',
      description: 'Le tendeur de chaîne de distribution casse sur moteurs N47.',
      symptom: 'Bruit de chaîne au démarrage, voyant moteur',
      cause: 'Tendeur plastique fragile se fragilise avec le temps',
      solution: 'Remplacement préventif du kit de distribution complet',
      severity: 'r', frequency: 50, avgRepairCost: 2000),
    KnownIssue(id: 'b2', make: 'BMW', model: 'X5', years: [2013, 2014, 2015, 2016, 2017],
      title: 'Suspension pneumatique',
      description: 'Défaillance du compresseur de suspension arrière.',
      symptom: 'Arrière affaissé, message "Suspension défaillante"',
      cause: 'Compresseur fatigué ou fuite dans les soufflets',
      solution: 'Remplacement compresseur ou soufflets',
      severity: 'o', frequency: 40, avgRepairCost: 1500),
    // Mercedes
    KnownIssue(id: 'm1', make: 'Mercedes', model: 'Classe C', years: [2014, 2015, 2016, 2017, 2018],
      title: 'Injecteurs diesel',
      description: 'Injecteurs haute pression défaillants sur moteurs OM651.',
      symptom: 'Fumées noires, bruit moteur anormal, voyant moteur',
      cause: 'Usure des injecteurs ou qualité carburant',
      solution: 'Remplacement des injecteurs et reprogrammation',
      severity: 'r', frequency: 45, avgRepairCost: 2400),
    KnownIssue(id: 'm2', make: 'Mercedes', model: 'Classe E', years: [2016, 2017, 2018, 2019],
      title: 'Capteur de pluie',
      description: 'Le capteur de pluie cesse de fonctionner.',
      symptom: 'Essuie-glaces automatiques ne fonctionnent plus',
      cause: 'Décollement du gel optique du capteur',
      solution: 'Remplacement du capteur et collage du pare-brise',
      severity: 'b', frequency: 30, avgRepairCost: 250),
    // Ford
    KnownIssue(id: 'f1', make: 'Ford', model: 'Focus', years: [2011, 2012, 2013, 2014, 2015],
      title: 'Boîte PowerShift',
      description: 'La boîte robotisée PowerShift provoque des à-coups violents.',
      symptom: 'À-coups en 1ère et 2nde, vibrations au ralenti',
      cause: 'Module TCM défectueux ou embrayage usé',
      solution: 'Mise à jour TCM puis remplacement embrayage si nécessaire',
      severity: 'r', frequency: 65, avgRepairCost: 1600),
  ];

  List<KnownIssue> getForVehicle(String make, String model, int year) {
    final ml = model.toLowerCase();
    return _issues.where((i) =>
      i.make.toLowerCase() == make.toLowerCase() &&
      (i.model.toLowerCase() == ml || model.toLowerCase().contains(ml) || ml.contains(i.model.toLowerCase())) &&
      (i.years.contains(year) || (i.years.first <= year && i.years.last >= year))
    ).toList();
  }

  List<KnownIssue> search(String query) {
    final q = query.toLowerCase();
    if (q.isEmpty) return [];
    return _issues.where((i) =>
      i.title.toLowerCase().contains(q) ||
      i.make.toLowerCase().contains(q) ||
      i.model.toLowerCase().contains(q) ||
      i.symptom.toLowerCase().contains(q) ||
      i.cause.toLowerCase().contains(q)
    ).toList();
  }

  List<KnownIssue> getByMake(String make) {
    return _issues.where((i) => i.make.toLowerCase() == make.toLowerCase()).toList();
  }

  List<String> get availableMakes =>
    _issues.map((i) => i.make).toSet().toList()..sort();

  List<String> getModelsForMake(String make) {
    return _issues
      .where((i) => i.make.toLowerCase() == make.toLowerCase())
      .map((i) => i.model)
      .toSet()
      .toList()
      ..sort();
  }

  int get totalIssues => _issues.length;
}
