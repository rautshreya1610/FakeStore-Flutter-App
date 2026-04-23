import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'package:fakestore/configurations.dart';
import 'package:fakestore/models/ToDo.dart';
import 'package:fakestore/Product_View.dart';

class ToDoView extends StatefulWidget {
  @override
  State<StatefulWidget> createState() => ToDoViewState();
}

class ToDoViewState extends State<ToDoView> {

  List<ToDo> todoList = [];
  bool isLoading = true;

  @override
  void initState() {
    super.initState();
    fetchTodos();
  }

  // ✅ FETCH DATA AND STORE LOCALLY
  Future<void> fetchTodos() async {
    final response = await http.get(
      Uri.parse("https://json-placeholder.mock.beeceptor.com/todos"),
    );

    if (response.statusCode == 200) {
      setState(() {
        todoList = toDoFromMap(response.body);
        isLoading = false;
      });
    } else {
      setState(() {
        isLoading = false;
      });
    }
  }

  // ✅ TOGGLE CHECKBOX
  void toggleStatus(int index, bool? value) {
    setState(() {
      todoList[index].completed = value ?? false;
    });
  }

  @override
  Widget build(BuildContext context) {

    return Scaffold(
      appBar: AppBar(
        leading: Navigator.of(context).canPop() ? BackButton() : null,
        title: Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text("ToDos"),

            if (Configurations.globalpref.containsKey("isLogedin"))
              IconButton(
                icon: Icon(Icons.logout, color: Colors.red),
                onPressed: () {
                  Configurations.globalpref.clear();
                  Navigator.pushReplacement(
                    context,
                    MaterialPageRoute(
                      builder: (context) => ProductView(),
                    ),
                  );
                },
              ),
          ],
        ),
      ),

      body: isLoading
          ? Center(child: CircularProgressIndicator())
          : ListView.builder(
        itemCount: todoList.length,
        itemBuilder: (context, index) {

          var todo = todoList[index];

          return Container(
            margin: EdgeInsets.all(10),
            color: todo.completed == true ? Colors.green[200] : null,
            child: ListTile(

              // ✅ CHECKBOX ADDED
              leading: Checkbox(
                value: todo.completed ?? false,
                onChanged: (value) {
                  toggleStatus(index, value);
                },
              ),

              // ✅ TASK TITLE
              title: Text(
                todo.title ?? "No Title",
                style: TextStyle(
                  decoration: todo.completed == true
                      ? TextDecoration.lineThrough
                      : TextDecoration.none,
                ),
              ),
            ),
          );
        },
      ),
    );
  }
}