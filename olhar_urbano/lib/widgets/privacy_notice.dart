import 'package:flutter/material.dart';

Future<void> showPrivacyNotice(BuildContext context) {
  return showDialog<void>(
    context: context,
    builder: (context) => AlertDialog(
      title: const Text('Uso e privacidade'),
      content: const SingleChildScrollView(
        child: Text(
          'O Olhar Urbano coleta nome e e-mail para autenticação, além das '
          'informações que você envia nos relatos, como descrição, categoria, '
          'impacto, bairro, localização e foto opcional. Seus dados de conta e '
          'notificações são privados. Relatos visíveis e pontos positivos '
          'podem ser consultados publicamente, sem exibir seu nome, e-mail ou '
          'identificador. O conteúdo é colaborativo, pode ser moderado e não '
          'representa verificação oficial. Consulte doc/privacidade.md para '
          'detalhes sobre visibilidade e retenção.',
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context),
          child: const Text('Entendi'),
        ),
      ],
    ),
  );
}
