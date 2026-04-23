import 'dart:convert';

List<ToDo> toDoFromMap(String str) =>
    List<ToDo>.from(json.decode(str).map((x) => ToDo.fromMap(x)));

class ToDo {
  int? id;
  String? title;
  bool? completed;

  ToDo({this.id, this.title, this.completed});

  factory ToDo.fromMap(Map<String, dynamic> json) => ToDo(
    id: json["id"],
    title: json["title"],
    completed: json["completed"],
  );
}