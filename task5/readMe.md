### Анализ Swagger контракта client-info

**Структура API:**
- Основной ресурс: /clients/{id} — возвращает базовую информацию о клиенте (id, name, age).
- Связанные ресурсы: 
  - /clients/{id}/documents — список документов клиента (каждый: id, type, number, issueDate, expiryDate).
  - /clients/{id}/relatives — список родственников клиента (каждый: id, relationType, name, age).
- Операции: Только GET, фокус на чтении данных по ID клиента.
- Проблемы: Разделение на отдельные эндпоинты приводит к множественным запросам (N+1 problem), что увеличивает RPS и задержки. Общий объём атрибутов ~500 — полный дамп был бы тяжёлым, но частичные запросы не поддерживаются.

**Ключевые сущности и операции:**
- Сущности: Client (основная), Document (зависимая от Client), Relative (зависимая от Client).
- Операции: Получение клиента и связанных данных — все покрываются одним ID-based запросом.

GraphQL решит это, позволив в одном запросе выбирать нужные поля и вложенные объекты, минимизируя трафик и запросы.

### Схема GraphQL

```
type Query {
  getClient(id: ID!): Client
  getClients(filter: ClientFilter): [Client!]!
}

type Client {
  id: ID!
  name: String
  age: Int
  documents: [Document]
  relatives: [Relative]
}

type Document {
  id: ID!
  type: String
  number: String
  issueDate: String
  expiryDate: String
}

type Relative {
  id: ID!
  relationType: String
  name: String
  age: Int
}
```

Это эквивалентно REST: Один query покрывает все GET, с гибкостью (e.g., запросить только документы без родственников).

Вот несколько примеров GraphQL-запросов для предложенной схемы. Они полностью покрывают все сценарии из REST API и показывают гибкость GraphQL.

```graphql
# 1. Только базовая информация о клиенте (эквивалент GET /clients/{id})
query GetClientBasic {
  getClient(id: "client-123") {
    id
    name
    age
  }
}
```

```graphql
# 2. Клиент + все документы (эквивалент GET /clients/{id} + GET /clients/{id}/documents)
query GetClientWithDocuments {
  getClient(id: "client-123") {
    id
    name
    age
    documents {
      id
      type
      number
      issueDate
      expiryDate
    }
  }
}
```

```graphql
# 3. Клиент + родственники (эквивалент GET /clients/{id} + GET /clients/{id}/relatives)
query GetClientWithRelatives {
  getClient(id: "client-123") {
    id
    name
    age
    relatives {
      id
      relationType
      name
      age
    }
  }
}
```

```graphql
# 4. Всё сразу: клиент + документы + родственники
query GetFullClientProfile {
  getClient(id: "client-123") {
    id
    name
    age
    documents {
      id
      type
      number
      issueDate
    }
    relatives {
      relationType
      name
    }
  }
}
```

```graphql
# 5. Минимальный запрос: только имена родственников (экономия трафика)
query GetRelativeNames {
  getClient(id: "client-123") {
    relatives {
      name
    }
  }
}
```

```graphql
# 6. Комбинированный: клиент + только паспорта из документов
query GetClientAndPassports {
  getClient(id: "client-123") {
    name
    age
    documents(filter: { type: "PASSPORT" }) {  
      number
      issueDate
    }
  }
}
```

Эти запросы позволяют:
- Получать ровно то, что нужно в каждом сценарии  
- Избежать лишних запросов и лишних данных  
- Сократить RPS и объём трафика в разы по сравнению с REST  
