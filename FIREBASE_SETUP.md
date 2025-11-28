# 🔥 Configuração do Firebase para Android

## ⚠️ IMPORTANTE: Arquivo google-services.json

O arquivo `google-services.json` é **OBRIGATÓRIO** para o app funcionar no Android.

### Como Obter o Arquivo

1. **Acesse o Firebase Console**
   - Vá para: https://console.firebase.google.com
   - Selecione seu projeto: `beneficios-4cf10`

2. **Adicione o App Android** (se ainda não foi feito)
   - Clique no ícone do Android
   - Package name: `com.example.flexbot`
   - Clique em "Registrar app"

3. **Baixe o google-services.json**
   - Na próxima tela, clique em "Baixar google-services.json"
   - OU vá em: Configurações do Projeto > Seus apps > Android app
   - Clique em "google-services.json"

4. **Coloque o Arquivo no Projeto**
   ```
   android/app/google-services.json
   ```

### Estrutura Esperada do Arquivo

```json
{
  "project_info": {
    "project_number": "261928786386",
    "project_id": "beneficios-4cf10",
    ...
  },
  "client": [
    {
      "client_info": {
        "mobilesdk_app_id": "1:261928786386:android:XXXXX",
        "android_client_info": {
          "package_name": "com.example.flexbot"
        }
      },
      ...
    }
  ]
}
```

## 🔧 Resolver Erro de Build

### Erro: "requires symlink support"

**Solução no Windows:**

1. Abra as Configurações do Windows
2. Vá em: **Atualização e Segurança** > **Para Desenvolvedores**
3. Ative o **Modo de Desenvolvedor**
4. Reinicie o terminal/IDE

**OU execute este comando como Administrador:**

```powershell
start ms-settings:developers
```

### Erro: "checkDebugAarMetadata failed"

Já foi corrigido! Os arquivos Gradle foram atualizados com:
- ✅ Google Services plugin
- ✅ minSdk = 21
- ✅ multiDexEnabled = true

### Limpar e Reconstruir

Após adicionar o `google-services.json`:

```bash
flutter clean
flutter pub get
flutter run
```

## 📱 Testando no Dispositivo

### Android (USB)

1. Ative a Depuração USB no celular
2. Conecte via USB
3. Execute: `flutter devices`
4. Execute: `flutter run`

### Android (Emulador)

1. Abra o Android Studio
2. AVD Manager > Create Virtual Device
3. Escolha um dispositivo com API 21+
4. Execute: `flutter run`

## ✅ Checklist Final

- [ ] Arquivo `google-services.json` baixado do Firebase
- [ ] Arquivo colocado em `android/app/google-services.json`
- [ ] Modo Desenvolvedor ativado no Windows
- [ ] `flutter clean` executado
- [ ] `flutter pub get` executado
- [ ] Build rodando sem erros

## 🆘 Problemas Comuns

### "google-services.json not found"

```bash
# Verifique se o arquivo existe:
ls android/app/google-services.json
```

### "Duplicate class found"

```bash
# Limpe o cache do Gradle:
cd android
./gradlew clean
cd ..
flutter clean
flutter pub get
```

### "Execution failed for task ':app:processDebugGoogleServices'"

- Verifique se o `package_name` no `google-services.json` é `com.example.flexbot`
- Verifique se o `applicationId` no `build.gradle.kts` é `com.example.flexbot`

## 📞 Suporte

Se ainda tiver problemas, verifique:
1. Versão do Flutter: `flutter --version`
2. Versão do Java: `java -version` (deve ser 17)
3. Logs completos: `flutter run -v`
