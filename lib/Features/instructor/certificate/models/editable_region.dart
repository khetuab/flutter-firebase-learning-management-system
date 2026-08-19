import 'dart:ui';

class EditableRegion {
  final String id;
  final String type; // 'text', 'date', 'signature'
  final Rect bounds; // Position and size
  final String defaultText;

  EditableRegion({
    required this.id,
    required this.type,
    required this.bounds,
    this.defaultText = '',
  });

  factory EditableRegion.fromJson(Map<String, dynamic> json) {
    return EditableRegion(
      id: json['id'],
      type: json['type'],
      bounds: Rect.fromLTWH(
        json['x'],
        json['y'],
        json['width'],
        json['height'],
      ),
      defaultText: json['defaultText'] ?? '',
    );
  }

  Map<String, dynamic> toJson() =>
      {
        'id': id,
        'type': type,
        'x': bounds.left,
        'y': bounds.top,
        'width': bounds.width,
        'height': bounds.height,
        'defaultText': defaultText,
      };
}