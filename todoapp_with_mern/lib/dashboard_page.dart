import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'package:jwt_decoder/jwt_decoder.dart';
import 'package:todoapp_with_mern/config.dart';

class DashboardPage extends StatefulWidget {
  final token;
  const DashboardPage({@required this.token, super.key});

  @override
  State<DashboardPage> createState() => _DashboardPageState();
}

class _DashboardPageState extends State<DashboardPage> {
  late String userId;
  final TextEditingController _todoTitle = TextEditingController();
  final TextEditingController _tododescription = TextEditingController();
  List? items;
  @override
  void initState() {
    super.initState();
    Map<String, dynamic> jwtDecodedToken = JwtDecoder.decode(widget.token);
    userId = jwtDecodedToken['_id'];
    getToDoList(userId);
  }

  @override
  void dispose() {
    _todoTitle.dispose();
    _tododescription.dispose();
    super.dispose();
  }

  void addTodo() async {
    if (_todoTitle.text.isNotEmpty && _tododescription.text.isNotEmpty) {
      var regbody = {
        'userId': userId,
        'title': _todoTitle.text,
        'description': _tododescription.text,
      };
      var response = await http.post(
        Uri.parse(storeTodo),
        headers: {'Content-Type': 'application/json'},
        body: jsonEncode(regbody),
      );
      if (response.statusCode == 200) {
        try {
          var res = jsonDecode(response.body);
          if (res['status']) {
            // var myToken=res['token'];
            _todoTitle.clear();
            _tododescription.clear();
            if (mounted) {
              Navigator.pop(context);
              getToDoList(userId);
            }
          } else {
            print('error');
          }
        } catch (e) {
          print(e);
        }
      }
    } else {
      print('error in the backend');
    }
  }

  Future<void> _displayTextInputDialog(BuildContext context) async {
    return showDialog(
      context: context,
      builder: (context) {
        return AlertDialog(
          backgroundColor: Color(0xFF222222),
          title: Text(
            'ADD TO DO',
            textAlign: TextAlign.center,
            style: TextStyle(color: Colors.white),
          ),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              TextField(
                style: TextStyle(color: Colors.white),
                controller: _todoTitle,
                keyboardType: TextInputType.text,
                decoration: InputDecoration(
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                  labelText: 'Title',
                  labelStyle: TextStyle(color: Colors.white),
                ),
              ),
              SizedBox(height: 15),
              TextField(
                style: TextStyle(color: Colors.white),
                controller: _tododescription,
                keyboardType: TextInputType.text,
                decoration: InputDecoration(
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                  labelText: 'Description',
                  labelStyle: TextStyle(color: Colors.white),
                ),
              ),
              SizedBox(height: 20),
              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  ElevatedButton(
                    onPressed: () {
                      _todoTitle.clear();
                      _tododescription.clear();
                      if (Navigator.canPop(context)) {
                        Navigator.pop(context);
                      }
                    },
                    child: Text('CANCEL', style: TextStyle(color: Colors.red)),
                  ),
                  SizedBox(width: 20),
                  ElevatedButton(
                    onPressed: () {
                      addTodo();
                    },
                    child: Text('ADD'),
                  ),
                ],
              ),
            ],
          ),
        );
      },
    );
  }

  void getToDoList(userId) async {
    var regbody = {'userId': userId};
    var response = await http.post(
      Uri.parse(getUserToDoList),
      headers: {"Content-Type": "application/json"},
      body: jsonEncode(regbody),
    );
    if (response.statusCode == 200) {
      var jsonResponse = jsonDecode(response.body);
      if (jsonResponse['status']) {
        items = jsonResponse['success'];
        setState(() {
          items = jsonResponse['success'];
        });
      }
    }
  }

  void deleteToDO(String todoId) async {
    var regparams = {'id': todoId};
    try {
      var response = await http.delete(
        Uri.parse('$deleteUserTodoList/$todoId'),
        headers: {'Content-Type': 'application/json'},
        body: jsonEncode(regparams),
      );
      if (response.statusCode == 200) {
        print('Todo deleted successfully');
      } else {
        print('failed to delete: ${response.statusCode}');
      }
    } catch (e) {
      print('Error $e');
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Color(0xFF222222),
      appBar: AppBar(title: Center(child: Text('T O D O  L I S T'))),
      body: Column(
        children: [
          SizedBox(height: 30),

          Expanded(
            child: items == null || items!.isEmpty
                ? Center(child: Text('No data present'))
                : ListView.builder(
                    itemCount: items!.length,
                    itemBuilder: (context, index) {
                      return Padding(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 25.0,
                          vertical: 7,
                        ),
                        child: Dismissible(
                          key: Key(items![index]['_id']),
                          background: Container(
                            color: Colors.red,
                            alignment: Alignment.centerRight,
                            padding: const EdgeInsets.symmetric(
                              horizontal: 20.0,
                            ),
                            child: const Icon(
                              Icons.delete,
                              color: Colors.white,
                            ),
                          ),
                          direction: DismissDirection.endToStart,
                          onDismissed: (direction) {
                            String todoId = items![index]['_id'];
                            setState(() {
                              items!.removeAt(index);
                            });
                            deleteToDO(todoId);
                            ScaffoldMessenger.of(context).showSnackBar(
                              SnackBar(
                                content: Text('ToDO deleted successfully'),
                              ),
                            );
                          },
                          child: ExpansionTile(
                            tilePadding: const EdgeInsets.symmetric(
                              horizontal: 15.0,
                              vertical: 10.0,
                            ),
                            // Increase padding for the children
                            childrenPadding: const EdgeInsets.symmetric(
                              horizontal: 15.0,
                              vertical: 5.0,
                            ),
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(12),
                            ),
                            collapsedShape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(12),
                            ),
                            collapsedBackgroundColor: Color.fromARGB(
                              255,
                              203,
                              195,
                              227,
                            ),
                            backgroundColor: const Color.fromARGB(
                              255,
                              203,
                              195,
                              227,
                            ),
                            title: Text(
                              '${items![index]['title']}',
                              style: TextStyle(fontSize: 18),
                            ),
                            children: [
                              ListTile(
                                title: Text(
                                  '${items![index]['description']}',
                                  style: TextStyle(fontSize: 16),
                                ),
                              ),
                            ],
                          ),
                        ),
                      );
                    },
                  ),
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: () {
          _displayTextInputDialog(context);
        },
        tooltip: 'Add ToDo',
        child: Icon(Icons.add),
      ),
    );
  }
}
