
import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';

class ToDoListPage extends StatefulWidget {
  final DateTime selectedDate;

  ToDoListPage({Key? key, required this.selectedDate}) : super(key: key);

  @override
  _ToDoListPageState createState() => _ToDoListPageState();
}

class _ToDoListPageState extends State<ToDoListPage> {

  // Identifica o usuário autenticado
  final User? usuario = FirebaseAuth.instance.currentUser;

  // Referência à coleção de tarefas do usuário
  CollectionReference<Map<String, dynamic>> get tarefasBanco {
    return FirebaseFirestore.instance
        .collection('usuarios')
        .doc(usuario!.uid)
        .collection('tarefas');
  }

  // Converte a data para um formato padronizado
  String get dataSelecionada {
    return '${widget.selectedDate.year}-'
        '${widget.selectedDate.month.toString().padLeft(2, '0')}-'
        '${widget.selectedDate.day.toString().padLeft(2, '0')}';
  }

  @override
  Widget build(BuildContext context) {

    if (usuario == null) {
      return Scaffold(
        body: Center(
          child: Text('Usuário não autenticado'),
        ),
      );
    }

    return Scaffold(
      appBar: AppBar(
        title: Text(
          'To-Do List - ${widget.selectedDate.day}/${widget.selectedDate.month}/${widget.selectedDate.year}'
        ),
      ),

      body: Column(
        children: [

          Expanded(
            child: StreamBuilder<QuerySnapshot<Map<String, dynamic>>>(
              
              // PESQUISAR tarefas pela data selecionada
              stream: tarefasBanco
                  .where('data', isEqualTo: dataSelecionada)
                  .snapshots(),

              builder: (context, snapshot) {

                if (snapshot.connectionState == ConnectionState.waiting) {
                  return Center(child: CircularProgressIndicator());
                }

                if (snapshot.hasError) {
                  return Center(child: Text('Erro ao carregar tarefas'));
                }

                final tarefas = snapshot.data!.docs;

                if (tarefas.isEmpty) {
                  return Center(
                    child: Text('Nenhuma tarefa para esta data'),
                  );
                }

                return ListView.builder(
                  itemCount: tarefas.length,

                  itemBuilder: (context, index) {

                    final documento = tarefas[index];
                    final dados = documento.data();

                    final tarefa = Task(
                      name: dados['nome'],
                      isCompleted: dados['concluida'] ?? false,
                    );

                    return ListTile(

                      title: Text(
                        tarefa.name,
                        style: TextStyle(
                          decoration: tarefa.isCompleted
                              ? TextDecoration.lineThrough
                              : TextDecoration.none,
                        ),
                      ),

                      leading: Icon(
                        tarefa.isCompleted
                            ? Icons.check_circle
                            : Icons.radio_button_unchecked,
                        color: tarefa.isCompleted
                            ? Colors.green
                            : Colors.red,
                      ),

                      trailing: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [

                          // ATUALIZAR conclusão
                          IconButton(
                            icon: Icon(Icons.check),
                            onPressed: () {
                              _toggleTaskCompletion(
                                documento.id,
                                tarefa.isCompleted,
                              );
                            },
                          ),

                          // EXCLUIR tarefa
                          IconButton(
                            icon: Icon(Icons.delete),
                            onPressed: () {
                              _removeTask(documento.id);
                            },
                          ),

                        ],
                      ),
                    );
                  },
                );
              },
            ),
          ),

          Padding(
            padding: const EdgeInsets.all(8.0),

            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceEvenly,

              children: [

                ElevatedButton(
                  onPressed: () {
                    _showAddTaskDialog(context);
                  },
                  child: Text('adicionar Tarefa'),
                ),

                ElevatedButton(
                  onPressed: () {
                    _showRemoveAllTasksDialog(context);
                  },
                  child: Text('remover Todas'),
                ),

              ],
            ),
          ),

        ],
      ),
    );
  }


  // ADICIONAR tarefa ao Firestore
  Future<void> _addTask(String nome) async {

    await tarefasBanco.add({
      'nome': nome,
      'concluida': false,
      'data': dataSelecionada,
      'criadaEm': FieldValue.serverTimestamp(),
    });

  }


  void _showAddTaskDialog(BuildContext context) {

    String newTaskName = '';

    showDialog(
      context: context,

      builder: (BuildContext context) {

        return AlertDialog(

          title: Text('adicionar tarefa'),

          content: TextField(
            onChanged: (value) {
              newTaskName = value;
            },
            decoration: InputDecoration(
              hintText: 'Nome da tarefa',
            ),
          ),

          actions: [

            TextButton(
              onPressed: () {
                Navigator.pop(context);
              },
              child: Text('cancelar'),
            ),

            TextButton(
              onPressed: () async {

                if (newTaskName.trim().isNotEmpty) {

                  try {
                    await _addTask(newTaskName.trim());

                    if (!context.mounted) return;
                    Navigator.pop(context);

                  } catch (e) {
                    if (!context.mounted) return;

                    ScaffoldMessenger.of(context).showSnackBar(
                      SnackBar(content: Text('Erro ao adicionar tarefa')),
                    );
                  }
                }

              },
              child: Text('adicionar'),
            ),

          ],
        );
      },
    );
  }


  // EXCLUIR todas as tarefas da data selecionada
  void _showRemoveAllTasksDialog(BuildContext context) {

    showDialog(
      context: context,

      builder: (BuildContext context) {

        return AlertDialog(

          title: Text('Remover todas as tarefas'),

          content: Text(
            'Tem certeza de que deseja remover todas as tarefas?'
          ),

          actions: [

            TextButton(
              onPressed: () {
                Navigator.pop(context);
              },
              child: Text('cancelar'),
            ),

            TextButton(
              onPressed: () async {

                try {

                  final resultado = await tarefasBanco
                      .where('data', isEqualTo: dataSelecionada)
                      .get();

                  final batch = FirebaseFirestore.instance.batch();

                  for (var documento in resultado.docs) {
                    batch.delete(documento.reference);
                  }

                  await batch.commit();

                  if (!context.mounted) return;
                  Navigator.pop(context);

                } catch (e) {
                  if (!context.mounted) return;

                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(content: Text('Erro ao remover tarefas')),
                  );
                }

              },
              child: Text('Remover todas'),
            ),

          ],
        );
      },
    );
  }


  // ATUALIZAR situação da tarefa
  Future<void> _toggleTaskCompletion(
    String id,
    bool estadoAtual,
  ) async {

    await tarefasBanco.doc(id).update({
      'concluida': !estadoAtual,
    });

  }


  // EXCLUIR uma tarefa específica
  Future<void> _removeTask(String id) async {

    await tarefasBanco.doc(id).delete();

  }

}


class Task {

  String name;
  bool isCompleted;

  Task({
    required this.name,
    this.isCompleted = false,
  });

}
