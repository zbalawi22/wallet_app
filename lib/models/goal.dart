/// A savings goal and the amount saved towards it so far.
class Goal {
  const Goal({
    required this.id,
    required this.name,
    required this.target,
    this.saved = 0,
  });

  factory Goal.fromJson(Map<String, dynamic> json) => Goal(
    id: json['id'] as String,
    name: json['name'] as String,
    target: (json['target'] as num).toDouble(),
    saved: (json['saved'] as num).toDouble(),
  );

  final String id;
  final String name;
  final double target;
  final double saved;

  double get progress => (saved / target).clamp(0.0, 1.0);

  /// Returns a copy with [amount] added, never going above [target].
  Goal fund(double amount) => Goal(
    id: id,
    name: name,
    target: target,
    saved: (saved + amount).clamp(0.0, target),
  );

  Map<String, dynamic> toJson() => {
    'id': id,
    'name': name,
    'target': target,
    'saved': saved,
  };
}
