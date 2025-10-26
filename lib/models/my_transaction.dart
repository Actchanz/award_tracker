class Award {
  final int? id;
  final String title;
  final String organization;
  final String date;
  final String description;
  final String category;

  Award({
    this.id,
    required this.title,
    required this.organization,
    required this.date,
    required this.description,
    required this.category,
  });

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'title': title,
      'organization': organization,
      'date': date,
      'description': description,
      'category': category,
    };
  }

  factory Award.fromMap(Map<String, dynamic> map) {
    return Award(
      id: map['id'],
      title: map['title'],
      organization: map['organization'],
      date: map['date'],
      description: map['description'],
      category: map['category'],
    );
  }
}
