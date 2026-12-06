# 🏙️ Olhar Urbano

### Conectando cidadãos à transformação das cidades.

O **Olhar Urbano** é uma aplicação desenvolvida para aproximar a população da gestão urbana, permitindo que cidadãos registrem problemas encontrados na cidade, acompanhem ocorrências e visualizem obras e melhorias em andamento.

A proposta é promover uma cidade mais participativa, transparente e acessível, utilizando a tecnologia como ferramenta para conectar cidadãos e administração pública.

---

## 🎯 Objetivo do Projeto

O projeto tem como objetivo facilitar a comunicação entre a população e a gestão pública, oferecendo um ambiente digital onde os cidadãos podem contribuir para a identificação de problemas urbanos, acompanhar suas resoluções e consultar melhorias realizadas na cidade.

## ✨ Funcionalidades

### 👤 Autenticação e perfil
- Cadastro e login de usuários.
- Recuperação de senha.
- Edição de informações do perfil.
- Visualização das próprias ocorrências.
- Gerenciamento da conta.

### 📍 Registro de ocorrências
- Cadastro de problemas urbanos.
- Seleção de categorias.
- Descrição detalhada da ocorrência.
- Identificação da localização.
- Busca de endereços e estabelecimentos.
- Identificação de bairro e endereço.
- Associação de coordenadas geográficas.

### 🗺️ Mapa interativo
- Visualização de ocorrências cadastradas.
- Localização de problemas urbanos.
- Exibição de obras e melhorias.
- Consulta de detalhes ao selecionar os marcadores.
- Integração com OpenStreetMap.

### 🚧 Obras e melhorias
- Cadastro e gerenciamento de obras.
- Acompanhamento de obras planejadas.
- Visualização de obras em andamento.
- Consulta de obras concluídas.
- Exibição das informações no mapa.

### 📊 Indicadores
- Visualização de informações sobre as ocorrências.
- Acompanhamento dos dados registrados na plataforma.

### 🔔 Notificações
- Área de notificações do aplicativo.
- Acompanhamento de informações relacionadas à plataforma.

### 🛠️ Painel administrativo
- Gerenciamento de ocorrências.
- Administração de obras e melhorias.
- Gerenciamento de relatórios.
- Acompanhamento das informações cadastradas.

---

## 🧰 Tecnologias utilizadas

| Tecnologia | Utilização |
|---|---|
| Flutter | Desenvolvimento da aplicação |
| Dart | Linguagem de programação |
| Firebase Authentication | Autenticação de usuários |
| Cloud Firestore | Armazenamento de dados |
| OpenStreetMap | Mapas e localização |
| Geolocator | Localização geográfica |
| Geocoding | Conversão de coordenadas e endereços |
| Git e GitHub | Versionamento e colaboração |

---

## 📂 Estrutura do projeto

```text
olhar_urbano/
│
├── lib/
│   ├── admin/
│   │   ├── admin_app.dart
│   │   ├── admin_dashboard_page.dart
│   │   ├── occurrence_management_page.dart
│   │   └── reports_management_page.dart
│   │
│   ├── screens/
│   │   ├── indicators/
│   │   ├── map/
│   │   ├── notifications/
│   │   ├── profile/
│   │   └── works/
│   │
│   ├── theme/
│   ├── main.dart
│   └── firebase_options.dart
│
├── test/
├── android/
├── ios/
├── web/
├── windows/
│
├── pubspec.yaml
└── README.md
```

---

## ⚙️ Como executar o projeto

### Pré-requisitos

- Flutter SDK instalado.
- Dart SDK.
- Visual Studio Code ou outra IDE compatível.
- Conta e projeto configurados no Firebase.
- Google Chrome para executar a versão Web.

### 1. Clone o repositório

```bash
git clone https://github.com/ks-12345/Olhar_Urbano.git
```

### 2. Acesse a pasta do projeto

```bash
cd Olhar_Urbano
```

Caso o projeto Flutter esteja dentro de uma subpasta:

```bash
cd olhar_urbano
```

### 3. Instale as dependências

```bash
flutter pub get
```

### 4. Configure o Firebase

Configure o projeto Firebase e gere o arquivo `firebase_options.dart` utilizando o FlutterFire CLI.

```bash
dart pub global activate flutterfire_cli
```

Em seguida:

```bash
flutterfire configure
```

Selecione o projeto Firebase correspondente ao Olhar Urbano e as plataformas desejadas.

### 5. Execute a aplicação

Para executar no navegador:

```bash
flutter run -d chrome
```

---

## 🎨 Identidade visual

O Olhar Urbano utiliza uma identidade visual baseada em tons de verde, transmitindo uma proposta de sustentabilidade, confiança e participação cidadã.

A interface busca oferecer uma experiência intuitiva, organizada e acessível.

---

## 🚀 Impacto social

O Olhar Urbano busca contribuir para:

- Maior participação da população nas decisões urbanas.
- Identificação mais eficiente de problemas nas cidades.
- Transparência no acompanhamento de obras públicas.
- Aproximação entre cidadãos e administração pública.
- Incentivo à construção de cidades mais acessíveis e organizadas.

---

## 👨‍💻 Desenvolvimento

Projeto desenvolvido com foco em tecnologia, inovação e cidadania urbana.

**Desenvolvedor:** ks

**Repositório:** [Olhar Urbano – GitHub](https://github.com/ks-12345/Olhar_Urbano)

---

## 📄 Licença

Este projeto está em desenvolvimento. Informações sobre licenciamento poderão ser adicionadas futuramente.

---

<p align="center">
  🏙️ <strong>Olhar Urbano</strong><br>
  <i>Uma cidade melhor começa com o olhar de quem vive nela.</i>
</p>
