class CreatureEntry {
  CreatureEntry.fromJson(Map<String, dynamic> json) {
    if (json['name'] is String) name = json['name'] as String;
    if (json['text'] is String) text = json['text'] as String;
    if (json['image'] is String) image = json['image'] as String;
    if (json['category'] is String) category = json['category'] as String;
  }

  String? name;
  String? text;
  String? image;
  String? category;
}
