import 'dart:io';
import 'package:archive/archive_io.dart';
import 'package:dio/dio.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:path_provider/path_provider.dart';
import 'package:permission_handler/permission_handler.dart';
import 'package:url_launcher/url_launcher.dart';
import 'register_page.dart';

void main() async {

  WidgetsFlutterBinding.ensureInitialized();

  await SystemChrome.setPreferredOrientations([
    DeviceOrientation.landscapeLeft,
    DeviceOrientation.landscapeRight,
  ]);

  runApp(const CidadePerfeitaApp());
}

class CidadePerfeitaApp extends StatelessWidget {

  const CidadePerfeitaApp({super.key});

  @override
  Widget build(BuildContext context) {

    return MaterialApp(
      debugShowCheckedModeBanner: false,
      theme: ThemeData.dark(),
      home: const LauncherPage(),
    );
  }
}

class LauncherPage extends StatefulWidget {

  const LauncherPage({super.key});

  @override
  State<LauncherPage> createState() =>
      _LauncherPageState();
}

class _LauncherPageState
    extends State<LauncherPage> {

  final usuarioController =
      TextEditingController();

  final senhaController =
      TextEditingController();

  bool lembrar = false;

  bool baixando = false;

  double progresso = 0;

  bool jogoBaixado = false;

  final MethodChannel platform =
      const MethodChannel(
    'samp_launcher',
  );

  final String mediafireLink =
      'https://www.mediafire.com/file/hn2k38whyiqe2d0/files.zip/file';

  @override
  void initState() {

    super.initState();

    verificarArquivos();
  }

  Future<void> verificarArquivos() async {

    final dir =
        await getApplicationDocumentsDirectory();

    final pasta =
        Directory(
      '${dir.path}/BRP',
    );

    jogoBaixado =
        await pasta.exists();

    setState(() {});
  }

  Future<void> abrirDiscord() async {

    final Uri url = Uri.parse(
      'https://discord.gg/CnG9zcjT',
    );

    await launchUrl(
      url,
      mode: LaunchMode.externalApplication,
    );
  }

  Future<void> abrirInstagram() async {

    final Uri url = Uri.parse(
      'https://instagram.com',
    );

    await launchUrl(
      url,
      mode: LaunchMode.externalApplication,
    );
  }

  void noticias() {

    ScaffoldMessenger.of(context)
        .showSnackBar(
      const SnackBar(
        content: Text(
          'Abrindo notícias',
        ),
      ),
    );
  }

  void configuracoes() {

    ScaffoldMessenger.of(context)
        .showSnackBar(
      const SnackBar(
        content: Text(
          'Abrindo configurações',
        ),
      ),
    );
  }

  Future<void> baixarJogo(
    StateSetter setStateDialog,
  ) async {

    await Permission.storage.request();

    final dir =
        await getApplicationDocumentsDirectory();

    final zipPath =
        '${dir.path}/brp.zip';

    final extractPath =
        '${dir.path}/BRP';

    await Dio().download(

      mediafireLink,

      zipPath,

      onReceiveProgress:
          (
        received,
        total,
      ) {

        if (total != -1) {

          progresso =
              received / total;

          setStateDialog(() {});
        }
      },
    );

    final input =
        InputFileStream(zipPath);

    final archive =
        ZipDecoder().decodeBuffer(
      input,
    );

    for (final file in archive) {

      final filename =
          '$extractPath/${file.name}';

      if (file.isFile) {

        final data =
            file.content as List<int>;

        File(filename)
          ..createSync(
            recursive: true,
          )
          ..writeAsBytesSync(
            data,
          );
      } else {

        Directory(filename)
            .createSync(
          recursive: true,
        );
      }
    }

    jogoBaixado = true;

    setState(() {});
  }

  Future<void> login() async {

    if (!jogoBaixado) {

      bool? baixar =
          await showDialog<bool>(

        context: context,

        builder: (context) {

          return AlertDialog(

            backgroundColor:
                Colors.black87,

            title: const Text(
              'BAIXAR ARQUIVOS?',
              style: TextStyle(
                color: Colors.white,
              ),
            ),

            content: const Text(
              'Deseja baixar os arquivos do jogo?',
              style: TextStyle(
                color: Colors.white70,
              ),
            ),

            actions: [

              TextButton(

                onPressed: () {

                  Navigator.pop(
                    context,
                    false,
                  );
                },

                child: const Text(
                  'NÃO',
                ),
              ),

              ElevatedButton(

                onPressed: () {

                  Navigator.pop(
                    context,
                    true,
                  );
                },

                child: const Text(
                  'SIM',
                ),
              ),
            ],
          );
        },
      );

      if (baixar != true) {
        return;
      }

      progresso = 0;

      showDialog(

        context: context,

        barrierDismissible: false,

        builder: (context) {

          return StatefulBuilder(

            builder: (
              context,
              setStateDialog,
            ) {

              if (!baixando) {

                baixando = true;

                baixarJogo(
                  setStateDialog,
                ).then((_) async {

                  Navigator.pop(context);

                  baixando = false;

                  await platform.invokeMethod(
                    'startGame',
                  );
                });
              }

              return AlertDialog(

                backgroundColor:
                    Colors.black87,

                shape:
                    RoundedRectangleBorder(
                  borderRadius:
                      BorderRadius.circular(
                    18,
                  ),
                ),

                title: const Text(
                  'BAIXANDO...',
                  style: TextStyle(
                    color: Colors.white,
                  ),
                ),

                content: SizedBox(

                  width: 260,

                  child: Column(
                    mainAxisSize:
                        MainAxisSize.min,

                    children: [

                      ClipRRect(

                        borderRadius:
                            BorderRadius.circular(
                          12,
                        ),

                        child:
                            LinearProgressIndicator(

                          value: progresso,

                          minHeight: 14,

                          backgroundColor:
                              Colors.white12,

                          valueColor:
                              const AlwaysStoppedAnimation(
                            Colors.blue,
                          ),
                        ),
                      ),

                      const SizedBox(
                        height: 16,
                      ),

                      Text(
                        '${(progresso * 100).toInt()}%',

                        style:
                            const TextStyle(
                          color:
                              Colors.white,

                          fontSize: 20,

                          fontWeight:
                              FontWeight.bold,
                        ),
                      ),
                    ],
                  ),
                ),
              );
            },
          );
        },
      );

      return;
    }

    await platform.invokeMethod(
      'startGame',
    );
  }

  void registrar() {

    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) =>
            const RegisterPage(),
      ),
    );
  }

  Widget botaoLateral({
    required IconData icon,
    required String titulo,
    required String subtitulo,
    required VoidCallback onTap,
  }) {

    return InkWell(
      onTap: onTap,

      borderRadius:
          BorderRadius.circular(16),

      child: Container(
        height: 72,

        padding:
            const EdgeInsets.symmetric(
          horizontal: 14,
        ),

        decoration: BoxDecoration(
          color:
              Colors.black.withOpacity(
            0.60,
          ),

          borderRadius:
              BorderRadius.circular(
            16,
          ),

          border: Border.all(
            color: Colors.purpleAccent
                .withOpacity(0.4),
          ),
        ),

        child: Row(
          children: [

            Icon(
              icon,
              size: 26,
              color:
                  Colors.purpleAccent,
            ),

            const SizedBox(width: 14),

            Expanded(
              child: Column(
                mainAxisAlignment:
                    MainAxisAlignment.center,

                crossAxisAlignment:
                    CrossAxisAlignment
                        .start,

                children: [

                  Text(
                    titulo,

                    style:
                        const TextStyle(
                      fontSize: 18,
                      fontWeight:
                          FontWeight.bold,
                      color:
                          Colors.white,
                    ),
                  ),

                  const SizedBox(
                    height: 2,
                  ),

                  Text(
                    subtitulo,

                    style:
                        const TextStyle(
                      color:
                          Colors.white70,
                      fontSize: 11,
                    ),
                  ),
                ],
              ),
            ),

            const Icon(
              Icons.arrow_forward_ios,
              color:
                  Colors.purpleAccent,
              size: 16,
            ),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {

    return Scaffold(

      body: Stack(
        children: [

          Positioned.fill(
            child: Image.asset(
              'assets/images/login_bg.jpg',
              fit: BoxFit.cover,
            ),
          ),

          Positioned.fill(
            child: Container(
              color:
                  Colors.black.withOpacity(
                0.55,
              ),
            ),
          ),

          SafeArea(
            child: Padding(
              padding:
                  const EdgeInsets.all(
                22,
              ),

              child: Row(
                children: [

                  Expanded(
                    child: Align(
                      alignment:
                          Alignment.topLeft,

                      child: Container(
                        constraints:
                            const BoxConstraints(
                          maxWidth: 360,
                        ),

                        padding:
                            const EdgeInsets.all(
                          16,
                        ),

                        decoration:
                            BoxDecoration(
                          color: Colors.black
                              .withOpacity(
                            0.60,
                          ),

                          borderRadius:
                              BorderRadius
                                  .circular(
                            22,
                          ),

                          border:
                              Border.all(
                            color:
                                Colors
                                    .purpleAccent
                                    .withOpacity(
                              0.5,
                            ),
                          ),
                        ),

                        child:
                            SingleChildScrollView(
                          child: Column(
                            mainAxisSize:
                                MainAxisSize.min,

                            crossAxisAlignment:
                                CrossAxisAlignment
                                    .start,

                            children: [

                              Center(
                                child:
                                    Image.asset(
                                  'assets/images/logo.png',
                                  height: 80,
                                ),
                              ),

                              const SizedBox(
                                height: 6,
                              ),

                              const Text(
                                'LOGIN',

                                style:
                                    TextStyle(
                                  fontSize:
                                      26,
                                  fontWeight:
                                      FontWeight.bold,
                                  color:
                                      Colors.white,
                                ),
                              ),

                              const SizedBox(
                                height: 10,
                              ),

                              TextField(
                                controller:
                                    usuarioController,

                                style:
                                    const TextStyle(
                                  color:
                                      Colors.white,
                                ),

                                decoration:
                                    InputDecoration(
                                  hintText:
                                      'USUÁRIO',

                                  hintStyle:
                                      const TextStyle(
                                    color:
                                        Colors.white54,
                                  ),

                                  prefixIcon:
                                      const Icon(
                                    Icons.person,
                                    color:
                                        Colors.purpleAccent,
                                  ),

                                  filled: true,

                                  fillColor:
                                      Colors.black54,

                                  contentPadding:
                                      const EdgeInsets.symmetric(
                                    vertical: 12,
                                  ),

                                  border:
                                      OutlineInputBorder(
                                    borderRadius:
                                        BorderRadius.circular(
                                      14,
                                    ),
                                  ),
                                ),
                              ),

                              const SizedBox(
                                height: 10,
                              ),

                              TextField(
                                controller:
                                    senhaController,

                                obscureText: true,

                                style:
                                    const TextStyle(
                                  color:
                                      Colors.white,
                                ),

                                decoration:
                                    InputDecoration(
                                  hintText:
                                      'SENHA',

                                  hintStyle:
                                      const TextStyle(
                                    color:
                                        Colors.white54,
                                  ),

                                  prefixIcon:
                                      const Icon(
                                    Icons.lock,
                                    color:
                                        Colors.purpleAccent,
                                  ),

                                  suffixIcon:
                                      const Icon(
                                    Icons.remove_red_eye,
                                    color:
                                        Colors.white54,
                                  ),

                                  filled: true,

                                  fillColor:
                                      Colors.black54,

                                  contentPadding:
                                      const EdgeInsets.symmetric(
                                    vertical: 12,
                                  ),

                                  border:
                                      OutlineInputBorder(
                                    borderRadius:
                                        BorderRadius.circular(
                                      14,
                                    ),
                                  ),
                                ),
                              ),

                              const SizedBox(
                                height: 4,
                              ),

                              Row(
                                children: [

                                  Checkbox(
                                    value:
                                        lembrar,

                                    activeColor:
                                        Colors.purpleAccent,

                                    onChanged:
                                        (v) {

                                      setState(() {
                                        lembrar = v!;
                                      });
                                    },
                                  ),

                                  const Text(
                                    'LEMBRAR-ME',
                                  ),
                                ],
                              ),

                              const SizedBox(
                                height: 8,
                              ),

                              SizedBox(
                                width:
                                    double.infinity,

                                height: 50,

                                child:
                                    ElevatedButton(
                                  onPressed:
                                      login,

                                  style:
                                      ElevatedButton
                                          .styleFrom(
                                    backgroundColor:
                                        Colors.purpleAccent,

                                    shape:
                                        RoundedRectangleBorder(
                                      borderRadius:
                                          BorderRadius.circular(
                                        14,
                                      ),
                                    ),
                                  ),

                                  child: Text(

                                    jogoBaixado
                                        ? 'ENTRAR'
                                        : 'BAIXAR / ENTRAR',

                                    style:
                                        const TextStyle(
                                      fontSize: 22,
                                      fontWeight:
                                          FontWeight.bold,
                                      color:
                                          Colors.white,
                                    ),
                                  ),
                                ),
                              ),

const SizedBox(
                                height: 4,
                              ),

                              Center(
                                child:
                                    TextButton(
                                  onPressed:
                                      registrar,

                                  child:
                                      const Text(
                                    'REGISTRAR-SE',

                                    style:
                                        TextStyle(
                                      fontSize: 14,
                                      color:
                                          Colors.purpleAccent,
                                    ),
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ),
                  ),

                  const SizedBox(
                    width: 22,
                  ),

                  Expanded(
                    child: Column(
                      mainAxisAlignment:
                          MainAxisAlignment.start,

                      children: [

                        botaoLateral(
                          icon:
                              Icons.forum,

                          titulo:
                              'DISCORD',

                          subtitulo:
                              'ENTRE NA COMUNIDADE',

                          onTap:
                              abrirDiscord,
                        ),

                        const SizedBox(
                          height: 12,
                        ),

                        botaoLateral(
                          icon:
                              Icons.newspaper,

                          titulo:
                              'NOTÍCIAS',

                          subtitulo:
                              'FIQUE POR DENTRO',

                          onTap:
                              noticias,
                        ),

                        const SizedBox(
                          height: 12,
                        ),

                        botaoLateral(
                          icon:
                              Icons.settings,

                          titulo:
                              'CONFIGURAÇÕES',

                          subtitulo:
                              'AJUSTES DO LAUNCHER',

                          onTap:
                              configuracoes,
                        ),

                        const SizedBox(
                          height: 18,
                        ),

                        Row(
                          mainAxisAlignment:
                              MainAxisAlignment.center,

                          children: [

                            IconButton(
                              onPressed:
                                  abrirInstagram,

                              icon:
                                  const Icon(
                                Icons.camera_alt,
                                color:
                                    Colors.white,
                                size: 32,
                              ),
                            ),

                            const SizedBox(
                              width: 14,
                            ),

                            IconButton(
                              onPressed:
                                  abrirDiscord,

                              icon:
                                  const Icon(
                                Icons.forum,
                                color:
                                    Colors.white,
                                size: 32,
                              ),
                            ),

                            const SizedBox(
                              width: 14,
                            ),

                            IconButton(
                              onPressed:
                                  noticias,

                              icon:
                                  const Icon(
                                Icons.newspaper,
                                color:
                                    Colors.white,
                                size: 32,
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}
