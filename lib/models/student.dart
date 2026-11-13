enum StudentSort {
  surname,
  surnameDescending,
  id,
  idDescending,
  yearLevel,
  yearLevelDescending,
}

class Student {
  const Student({
    required this.id,
    required this.studentId,
    required this.name,
    required this.age,
    required this.address,
    required this.yearLevel,
    required this.email,
    required this.contactNumber,
  });

  final String id;
  final String studentId;
  final String name;
  final int age;
  final String address;
  final String yearLevel;
  final String email;
  final String contactNumber;

  factory Student.fromMap(Map<String, dynamic> map) => Student(
        id: map['id'] as String,
        studentId: map['student_id'] as String,
        name: map['name'] as String,
        age: map['age'] as int,
        address: map['address'] as String,
        yearLevel: map['year_level'] as String,
        email: map['email'] as String,
        contactNumber: map['contact_number'] as String,
      );
}
