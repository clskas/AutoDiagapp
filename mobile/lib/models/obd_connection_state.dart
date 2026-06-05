enum ObdConnectionState {
  disconnected,
  scanning,
  connecting,
  connected,
  error,
}

enum ObdProtocol {
  unknown,
  canBus,
  iso9141,
  kwp2000,
  j1850Pwm,
  j1850Vpw,
}

extension ObdProtocolExt on ObdProtocol {
  String get label {
    switch (this) {
      case ObdProtocol.canBus: return 'CAN Bus (ISO 15765)';
      case ObdProtocol.iso9141: return 'ISO 9141-2';
      case ObdProtocol.kwp2000: return 'KWP2000 (ISO 14230)';
      case ObdProtocol.j1850Pwm: return 'SAE J1850 PWM';
      case ObdProtocol.j1850Vpw: return 'SAE J1850 VPW';
      default: return 'Inconnu';
    }
  }
}
