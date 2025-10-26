class Award {
  final int? id;
  final String title;
  final String organization;
  final String date;
  final String description;
  final String category;
  final String? imagePath; 

  Award({
    this.id,
    required this.title,
    required this.organization,
    required this.date,
    required this.description,
    required this.category,
    this.imagePath,
  });

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'title': title,
      'organization': organization,
      'date': date,
      'description': description,
      'category': category,
      'imagePath': imagePath, 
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
      imagePath: map['imagePath'], 
    );
  }
}
