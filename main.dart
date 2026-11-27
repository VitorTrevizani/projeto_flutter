
import 'package:flutter/material.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:projeto1/login.dart';
import 'firebase_options.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();

  await Firebase.initializeApp(
    options: DefaultFirebaseOptions.currentPlatform,
  );

  runApp(const MyApp());
}


//my app é um widget sem estado(que nao muda). é a raiz da aplicação
class MyApp extends StatelessWidget {
  const MyApp({super.key});


  // a função buid faz um widget dentro do widget raiz. a aplicação pode ser formada por uma árvore de widgets
  @override
  Widget build(BuildContext context) {

    // devolve um ou mais widgets. nesse caso, MaterialApp É o widget que configura as regras gerais do aplicativo (como título, tema de cores e a página inicial).
    return MaterialApp(
      title: 'Flutter Demo',
      theme: ThemeData(
        colorScheme: .fromSeed(seedColor: Colors.green),
      ),

      //home é outro widget, mas com estado: Define qual é a primeira tela que o usuário vai ver ao abrir o app (neste caso, a MyHomePage).
      home: LoginPage(),
    );
  }
}

//stateful significa que É um widget com estado. Isso significa que a tela pode mudar de aparência em tempo real quando alguma informação (como um número de contador) é alterada.
class MyHomePage extends StatefulWidget {
  const MyHomePage({super.key, required this.title});

 // Este widget é a página inicial da sua aplicação. Ele é do tipo "stateful", o que significa
  // que possui um objeto State (definido abaixo) contendo campos que influenciam
  // a sua aparência.

  // Esta classe representa a configuração do estado. Ela armazena os valores (neste
  // caso, o título) fornecidos pelo widget pai (neste caso, o widget App) e
  // utilizados pelo método build do State. Campos em uma subclasse de Widget
  // são sempre definidos como "final".

  final String title;

  //• createState(): Conecta este widget à sua classe de estado (_MyHomePageState), onde a lógica e a interface dinâmica ficam guardadas.
  @override
  State<MyHomePage> createState() => _MyHomePageState();
}



class _MyHomePageState extends State<MyHomePage> {
  int _counter = 0;

  void _incrementCounter() {
    setState(() {
       // Esta chamada a setState informa ao framework Flutter que algo foi
      // alterado neste State, o que faz com que o método build abaixo seja executado novamente,
      // permitindo que a interface reflita os valores atualizados. Se alterássemos
      // _counter sem chamar setState(), o método build não seria
      // invocado novamente e, portanto, nada pareceria acontecer.
      _counter++;
    });
  }

  @override
  Widget build(BuildContext context) {
    // Este método é executado novamente toda vez que setState é chamado, por exemplo,
    // como ocorre no método _incrementCounter acima.
    //
    // O framework Flutter foi otimizado para tornar a reexecução dos métodos build
    // rápida; assim, você pode simplesmente reconstruir qualquer elemento que precise
    // ser atualizado, em vez de ter que alterar individualmente as instâncias dos widgets.
    return Scaffold(
      appBar: AppBar(
        // EXPERIMENTE ISTO: Tente alterar a cor aqui para uma cor específica (talvez
        // Colors.amber?) e acione um "hot reload" para ver a AppBar
        // mudar de cor, enquanto as outras cores permanecem as mesmas.
        backgroundColor: Theme.of(context).colorScheme.inversePrimary,
        // Aqui, pegamos o valor do objeto MyHomePage, que foi criado pelo
        // método App.build, e o utilizamos para definir o título da nossa barra de aplicativos (app bar).
        title: Text(widget.title),
      ),
      body: Center(
        // Center is a layout widget. It takes a single child and positions it
        // in the middle of the parent.
        child: Column(
          // Column is also a layout widget. It takes a list of children and
          // arranges them vertically. By default, it sizes itself to fit its
          // children horizontally, and tries to be as tall as its parent.
          //
          // Column has various properties to control how it sizes itself and
          // how it positions its children. Here we use mainAxisAlignment to
          // center the children vertically; the main axis here is the vertical
          // axis because Columns are vertical (the cross axis would be
          // horizontal).
          //
          // TRY THIS: Invoke "debug painting" (choose the "Toggle Debug Paint"
          // action in the IDE, or press "p" in the console), to see the
          // wireframe for each widget.
          mainAxisAlignment: .center,
          children: [
            const Text('You have pushed the button this many times:'),
            Text(
              '$_counter',
              style: Theme.of(context).textTheme.headlineMedium,
            ),
          ],
        ),
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: _incrementCounter,
        tooltip: 'Increment',
        child: const Icon(Icons.add),
      ),
    );
  }
}
