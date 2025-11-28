# Debug: Mensagens não carregando

## Problema
As mensagens não estão sendo carregadas na tela de chat.

## Verificações Realizadas

### 1. Logs Adicionados
Adicionei logs detalhados em:
- `MessagesProvider.loadMessages()` - mostra quando inicia o carregamento
- `FirestoreService.getMessagesStream()` - mostra a query e resultados

### 2. Tratamento de Erro
Adicionei uma tela de erro na interface que mostra:
- Ícone de erro
- Mensagem de erro detalhada
- Botão "Tentar novamente"

## Possíveis Causas

### 1. Não há mensagens no Firestore
**Solução**: Adicione mensagens de teste no Firestore Console:
```
Coleção: messages
Documento ID: (auto-gerado)
Campos:
- conversationId: (ID da conversa)
- content: "Mensagem de teste"
- type: "text"
- isFromBot: false
- senderId: (ID do usuário)
- senderName: "Teste"
- status: "sent"
- timestamp: (timestamp atual)
```

### 2. Erro de Permissão no Firestore
**Solução**: Verifique as regras do Firestore:
```javascript
rules_version = '2';
service cloud.firestore {
  match /databases/{database}/documents {
    match /messages/{messageId} {
      allow read, write: if request.auth != null;
    }
  }
}
```

### 3. Índice não criado no Firestore
A query usa `where` + `orderBy` que pode precisar de um índice composto.

**Solução**: 
1. Execute o app
2. Veja o erro no console
3. Clique no link do erro para criar o índice automaticamente
4. Aguarde alguns minutos para o índice ser criado

O índice necessário é:
- Coleção: `messages`
- Campos indexados:
  - `conversationId` (Ascending)
  - `timestamp` (Descending)

### 4. Campo timestamp com formato incorreto
**Solução**: Certifique-se que o campo `timestamp` é do tipo `Timestamp` no Firestore, não `String`.

## Como Testar

1. Execute o app com `flutter run`
2. Abra o Debug Console
3. Navegue até uma conversa
4. Procure pelos logs:
   - `📨 Loading messages for conversation: [ID]`
   - `📦 Messages snapshot received: [N] documents`
   - `❌ Error loading messages: [erro]` (se houver erro)

## Como Adicionar Mensagens de Teste

Criei um helper em `lib/utils/seed_data.dart` para facilitar a adição de mensagens de teste.

### Opção 1: Via código (temporário)
Adicione este código temporariamente no `initState` do `chat_screen.dart`:

```dart
// APENAS PARA TESTE - REMOVER DEPOIS!
import '../utils/seed_data.dart';

@override
void initState() {
  super.initState();
  
  // Adicionar mensagens de teste (executar apenas uma vez)
  // SeedData.addTestMessages(widget.conversation.id);
  
  WidgetsBinding.instance.addPostFrameCallback((_) {
    context.read<MessagesProvider>().loadMessages(widget.conversation.id);
    context.read<ConversationsProvider>().markAsRead(widget.conversation.id);
  });
}
```

Descomente a linha do `SeedData.addTestMessages`, execute o app uma vez, depois comente novamente.

### Opção 2: Via Firestore Console
Vá para o Firebase Console > Firestore Database e adicione documentos manualmente na coleção `messages`.

## Próximos Passos

1. Verifique o console do Flutter para ver os logs
2. Se houver erro, copie a mensagem de erro completa
3. Se não houver mensagens, use o `SeedData.addTestMessages()` para adicionar mensagens de teste
4. Se houver erro de índice, crie o índice conforme instruções acima
5. Verifique se o `conversationId` está correto nos logs
