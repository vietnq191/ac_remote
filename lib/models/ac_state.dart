enum AcMode { cool, heat, fan, dry, auto }

enum FanSpeed { auto, low, medium, high }

enum SwingMode { off, vertical, horizontal, both }

class AcState {
  bool power;
  AcMode mode;
  int temperature;
  FanSpeed fanSpeed;
  SwingMode swing;
  bool turbo;
  bool sleep;
  bool light;
  double offTimerHours; /* 0 = off, or 0.5, 1, 2, 4, 8 hours */

  AcState({
    this.power = false,
    this.mode = AcMode.cool,
    this.temperature = 25,
    this.fanSpeed = FanSpeed.auto,
    this.swing = SwingMode.off,
    this.turbo = false,
    this.sleep = false,
    this.light = true,
    this.offTimerHours = 0.0,
  });

  AcState copyWith({
    bool? power,
    AcMode? mode,
    int? temperature,
    FanSpeed? fanSpeed,
    SwingMode? swing,
    bool? turbo,
    bool? sleep,
    bool? light,
    double? offTimerHours,
  }) {
    return AcState(
      power: power ?? this.power,
      mode: mode ?? this.mode,
      temperature: temperature ?? this.temperature,
      fanSpeed: fanSpeed ?? this.fanSpeed,
      swing: swing ?? this.swing,
      turbo: turbo ?? this.turbo,
      sleep: sleep ?? this.sleep,
      light: light ?? this.light,
      offTimerHours: offTimerHours ?? this.offTimerHours,
    );
  }

  Map<String, dynamic> toJson() => {
    'power': power,
    'mode': mode.index,
    'temperature': temperature,
    'fanSpeed': fanSpeed.index,
    'swing': swing.index,
    'turbo': turbo,
    'sleep': sleep,
    'light': light,
    'offTimerHours': offTimerHours,
  };

  factory AcState.fromJson(Map<String, dynamic> json) => AcState(
    power: json['power'] as bool? ?? false,
    mode: AcMode.values[json['mode'] as int? ?? AcMode.cool.index],
    temperature: json['temperature'] as int? ?? 25,
    fanSpeed: FanSpeed.values[json['fanSpeed'] as int? ?? FanSpeed.auto.index],
    swing: SwingMode.values[json['swing'] as int? ?? SwingMode.off.index],
    turbo: json['turbo'] as bool? ?? false,
    sleep: json['sleep'] as bool? ?? false,
    light: json['light'] as bool? ?? true,
    offTimerHours: (json['offTimerHours'] as num?)?.toDouble() ?? 0.0,
  );
}
