import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'dart:convert';

void main() {
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Buscar Usuário',
      theme: ThemeData(
        primarySwatch: Colors.blue,
      ),
      home: const BuscarUsuarioPage(),
    );
  }
}

class Usuario {
  final int id;
  final String email;
  final String primeiroNome;
  final String ultimoNome;
  final String avatar;

  Usuario({
    required this.id,
    required this.email,
    required this.primeiroNome,
    required this.ultimoNome,
    required this.avatar,
  });

  factory Usuario.fromJson(Map<String, dynamic> json) {
    return Usuario(
      id: json['id'],
      email: json['email'],
      primeiroNome: json['first_name'],
      ultimoNome: json['last_name'],
      avatar: json['avatar'],
    );
  }

  String get nomeCompleto => '$primeiroNome $ultimoNome';
}

class BuscarUsuarioPage extends StatefulWidget {
  const BuscarUsuarioPage({super.key});

  @override
  State<BuscarUsuarioPage> createState() => _BuscarUsuarioPageState();
}

class _BuscarUsuarioPageState extends State<BuscarUsuarioPage> {
  var TextEditingController _controladorId = TextEditingController();
  Usuario? _usuario;
  bool _carregando = false;
  String? _mensagemErro;

  Future<void> _buscarUsuario() async {
    var idTexto = _controladorId.text.trim();
    
    if (idTexto.isEmpty) {
      setState(() {
        _mensagemErro = 'Digite um ID';
        _usuario = null;
      });
      return;
    }

    var id = int.tryParse(idTexto);
    if (id == null || id < 1 || id > 12) {
      setState(() {
        _mensagemErro = 'ID deve ser entre 1 e 12';
        _usuario = null;
      });
      return;
    }

    setState(() {
      _carregando = true;
      _mensagemErro = null;
      _usuario = null;
    });

    try {
      var url = Uri.parse('https://reqres.in/api/users/$id');
      var resposta = await http.get(
        url,
        headers: {
          "x-api-key": "reqres-free-v1",
        },
      );

      if (resposta.statusCode == 200) {
        var dados = json.decode(resposta.body);
        setState(() {
          _usuario = Usuario.fromJson(dados['data']);
        });
      } else if (resposta.statusCode == 404) {
        setState(() {
          _mensagemErro = 'Usuário não encontrado!';
        });
      } else {
        setState(() {
          _mensagemErro = 'Erro na requisição: ${resposta.statusCode}';
        });
      }
    } catch (e) {
      setState(() {
        _mensagemErro = 'Erro de conexão: ${e.toString()}';
      });
    } finally {
      setState(() {
        _carregando = false;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Buscar Usuário'),
      ),
      body: Padding(
        padding: const EdgeInsets.all(20.0),
        child: Column(
          children: [
            Row(
              children: [
                Expanded(
                  child: TextField(
                    controller: _controladorId,
                    decoration: const InputDecoration(
                      labelText: 'ID do Usuário (1-12)',
                      border: OutlineInputBorder(),
                    ),
                    keyboardType: TextInputType.number,
                  ),
                ),
                const SizedBox(width: 10),
                ElevatedButton(
                  onPressed: _carregando ? null : _buscarUsuario,
                  child: _carregando
                      ? const CircularProgressIndicator()
                      : const Text('Buscar'),
                ),
              ],
            ),
            const SizedBox(height: 30),
            if (_mensagemErro != null)
              Container(
                padding: const EdgeInsets.all(15),
                decoration: BoxDecoration(
                  color: Colors.red.shade100,
                  borderRadius: BorderRadius.circular(8),
                  border: Border.all(color: Colors.red),
                ),
                child: Text(
                  _mensagemErro!,
                  style: const TextStyle(
                    color: Colors.red,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
            if (_usuario != null)
              Container(
                padding: const EdgeInsets.all(20),
                decoration: BoxDecoration(
                  color: Colors.green.shade50,
                  borderRadius: BorderRadius.circular(8),
                  border: Border.all(color: Colors.green),
                ),
                child: Column(
                  children: [
                    CircleAvatar(
                      radius: 50,
                      backgroundImage: NetworkImage(_usuario!.avatar),
                    ),
                    const SizedBox(height: 15),
                    Text(
                      _usuario!.nomeCompleto,
                      style: const TextStyle(
                        fontSize: 24,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const SizedBox(height: 10),
                    Text(
                      _usuario!.email,
                      style: const TextStyle(
                        fontSize: 18,
                        color: Colors.grey,
                      ),
                    ),
                  ],
                ),
              ),
          ],
        ),
      ),
    );
  }
}