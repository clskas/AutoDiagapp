class DtcCode {
  final String code;
  final String severity;
  final String title;
  final String description;
  final String probableCause;
  final String recommendation;
  final bool isPending;
  final DateTime detectedAt;

  const DtcCode({
    required this.code,
    required this.severity,
    required this.title,
    required this.description,
    required this.probableCause,
    this.recommendation = 'Consultez un mécanicien',
    this.isPending = false,
    required this.detectedAt,
  });

  Map<String, dynamic> toJson() => {
    'code': code,
    'severity': severity,
    'title': title,
    'description': description,
    'probableCause': probableCause,
    'recommendation': recommendation,
    'isPending': isPending,
    'detectedAt': detectedAt.toIso8601String(),
  };

  factory DtcCode.fromJson(Map<String, dynamic> json) => DtcCode(
    code: json['code'] as String,
    severity: json['severity'] as String,
    title: json['title'] as String,
    description: json['description'] as String,
    probableCause: json['probableCause'] as String,
    recommendation: json['recommendation'] as String? ?? 'Consultez un mécanicien',
    isPending: json['isPending'] as bool? ?? false,
    detectedAt: DateTime.parse(json['detectedAt'] as String),
  );

  static List<DtcCode> commonCodes(DateTime now) => [
    DtcCode(
      code: 'P0420',
      severity: 'r',
      title: 'Catalyseur — efficacité insuffisante',
      description: 'Le pot catalytique ne filtre plus correctement. Consommation accrue. À réparer sous 2 semaines.',
      probableCause: 'Catalyseur usé ou empoisonné',
      recommendation: 'Remplacer le catalyseur',
      detectedAt: now.subtract(const Duration(hours: 2)),
    ),
    DtcCode(
      code: 'P0135',
      severity: 'o',
      title: 'Capteur O2 amont — chauffe lente',
      description: 'Le capteur lambda met trop de temps à monter en température. Affecte le mélange air/carburant.',
      probableCause: 'Sonde λ défectueuse ou câblage',
      recommendation: 'Vérifier le capteur O2 (sonde lambda)',
      detectedAt: now.subtract(const Duration(days: 1)),
    ),
    DtcCode(
      code: 'P0171',
      severity: 'o',
      title: 'Mélange trop pauvre — banc 1',
      description: "Trop d'air, pas assez de carburant. Affecte performances et consommation.",
      probableCause: 'Fuite admission ou injecteurs encrassés',
      recommendation: "Inspecter le système d'admission",
      isPending: true,
      detectedAt: now.subtract(const Duration(days: 3)),
    ),
  ];
}
