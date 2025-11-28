# ChatBotFlex Mobile - Guia de Configuração

## 📋 Pré-requisitos

- Flutter SDK 3.10.1 ou superior
- Dart SDK 3.10.1 ou superior
- Android Studio (para desenvolvimento Android)
- Xcode (para desenvolvimento iOS - apenas macOS)
- Conta Firebase configurada
- Backend Node.js do ChatBotFlex rodando

## 🚀 Instalação

### 1. Clone o Repositório

```bash
git clone <repository-url>
cd flexbot
```

### 2. Configure as Variáveis de Ambiente

Copie o arquivo `.env.example` para `.env`:

```bash
cp .env.example .env
```

Edite o arquivo `.env` com suas credenciais:

```env
# Firebase Configuration
FIREBASE_API_KEY=AIzaSyCvOozfcLp_vMejedi6C8TdnPEgXQodT5E
FIREBASE_AUTH_DOMAIN=beneficios-4cf10.firebaseapp.com
FIREBASE_DATABASE_URL=https://beneficios-4cf10-default-rtdb.firebaseio.com
FIREBASE_PROJECT_ID=beneficios-4cf10
FIREBASE_STORAGE_BUCKET=beneficios-4cf10.firebasestorage.app
FIREBASE_MESSAGING_SENDER_ID=261928786386
FIREBASE_APP_ID=1:261928786386:web:776e33a263dbbde39a100b

# Backend API URL
BACKEND_URL=http://seu-backend-url:3000
```

### 3. Configure o Firebase

#### Android

1. Baixe o arquivo `google-services.json` do Firebase Console
2. Coloque em `android/app/google-services.json`
3. Verifique se o `android/build.gradle` tem:

```gradle
buildscript {
    dependencies {
        classpath 'com.google.gms:google-services:4.3.15'
    }
}
```

4. Verifique se o `android/app/build.gradle` tem:

```gradle
apply plugin: 'com.google.gms.google-services'

android {
    defaultConfig {
        minSdkVersion 21
        targetSdkVersion 33
    }
}
```

#### iOS

1. Baixe o arquivo `GoogleService-Info.plist` do Firebase Console
2. Abra o projeto no Xcode: `open ios/Runner.xcworkspace`
3. Arraste o arquivo `GoogleService-Info.plist` para o projeto Runner
4. Verifique se o arquivo está marcado como Target Membership: Runner

### 4. Instale as Dependências

```bash
flutter pub get
```

### 5. Execute o App

#### Android

```bash
flutter run -d android
```

#### iOS

```bash
flutter run -d ios
```

## 🔧 Configuração Adicional

### Notificações Push

#### Android

Adicione ao `android/app/src/main/AndroidManifest.xml`:

```xml
<manifest>
    <application>
        <!-- ... -->
        <meta-data
            android:name="com.google.firebase.messaging.default_notification_channel_id"
            android:value="chatbotflex_messages" />
    </application>
</manifest>
```

#### iOS

1. Abra o projeto no Xcode
2. Vá em Signing & Capabilities
3. Adicione "Push Notifications"
4. Adicione "Background Modes" e marque:
   - Remote notifications
   - Background fetch

### Permissões

#### Android (`android/app/src/main/AndroidManifest.xml`)

```xml
<uses-permission android:name="android.permission.INTERNET"/>
<uses-permission android:name="android.permission.CAMERA"/>
<uses-permission android:name="android.permission.READ_EXTERNAL_STORAGE"/>
<uses-permission android:name="android.permission.WRITE_EXTERNAL_STORAGE"/>
```

#### iOS (`ios/Runner/Info.plist`)

```xml
<key>NSCameraUsageDescription</key>
<string>Necessário para enviar fotos nas conversas</string>
<key>NSPhotoLibraryUsageDescription</key>
<string>Necessário para enviar imagens nas conversas</string>
<key>NSMicrophoneUsageDescription</key>
<string>Necessário para enviar áudios nas conversas</string>
```

## 🏗️ Build para Produção

### Android (APK)

```bash
flutter build apk --release
```

O APK estará em: `build/app/outputs/flutter-apk/app-release.apk`

### Android (App Bundle)

```bash
flutter build appbundle --release
```

O AAB estará em: `build/app/outputs/bundle/release/app-release.aab`

### iOS (IPA)

```bash
flutter build ios --release
```

Depois abra no Xcode e faça o archive para distribuição.

## 🔍 Troubleshooting

### Erro: "Unable to load asset: .env"

Certifique-se de que o arquivo `.env` existe e está listado em `pubspec.yaml`:

```yaml
flutter:
  assets:
    - .env
```

### Erro: Firebase não inicializado

Execute:

```bash
flutter clean
flutter pub get
```

### Erro: Gradle build failed (Android)

Verifique se o `google-services.json` está no lugar correto e se as versões do Gradle são compatíveis.

### Erro: CocoaPods (iOS)

```bash
cd ios
pod install
cd ..
```

## 📱 Testando

### Teste de Autenticação

1. Abra o app
2. Faça login com credenciais válidas do Firebase
3. Verifique se redireciona para lista de conversas

### Teste de Conversas

1. Verifique se as conversas aparecem na lista
2. Teste os filtros (Todas, Minhas, Não Atribuídas)
3. Teste a busca de conversas

### Teste de Chat

1. Abra uma conversa
2. Envie uma mensagem de texto
3. Verifique se aparece na lista
4. Teste assumir conversa (se não atribuída)

### Teste de Notificações

1. Coloque o app em background
2. Envie uma mensagem pelo backend
3. Verifique se a notificação aparece
4. Toque na notificação e veja se abre a conversa

## 🔐 Segurança

- **NUNCA** commite o arquivo `.env` com credenciais reais
- Use variáveis de ambiente diferentes para desenvolvimento e produção
- Configure regras de segurança adequadas no Firebase
- Implemente rate limiting no backend

## 📚 Recursos Adicionais

- [Documentação Flutter](https://docs.flutter.dev/)
- [Firebase para Flutter](https://firebase.flutter.dev/)
- [Provider Package](https://pub.dev/packages/provider)
