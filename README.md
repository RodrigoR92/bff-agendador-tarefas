# BFF Agendador de Tarefas

O **BFF Agendador de Tarefas** é o Backend for Frontend (BFF) responsável por centralizar as operações de usuários e agendamento de tarefas. Ele utiliza Spring Cloud OpenFeign para integrar os microserviços de cadastro de usuários, agendamento e notificação por e-mail.

## Funcionalidades

- Cadastro, autenticação e gerenciamento de usuários
- Cadastro e consulta de endereços e telefones
- Consulta de endereço por CEP através da API ViaCEP
- Criação, consulta, atualização e exclusão de tarefas
- Consulta de tarefas por período ou por usuário autenticado
- Atualização do status de notificação das tarefas
- Busca periódica de tarefas próximas e envio de e-mails
- Documentação interativa da API com OpenAPI/Swagger

## Arquitetura

```text
Cliente
  └── Wora (porta 8083)
       ├── Serviço de usuários (porta 8080)
       ├── Agendador de tarefas (porta 8081)
       └── Serviço de notificação (porta 8082)
```

O Wora não persiste diretamente os dados. Ele encaminha as requisições aos serviços externos por meio de clientes OpenFeign.

## Tecnologias

- Java 21
- Spring Boot 4.1.2
- Spring Cloud OpenFeign
- Spring Scheduling
- OpenAPI / SpringDoc
- Lombok
- Maven
- Docker e Docker Compose

## Pré-requisitos

- JDK 21
- Maven 3 (opcional: use o Maven Wrapper)
- Docker e Docker Compose
- Serviços de usuários, tarefas e notificação em execução

## Configuração

As integrações são configuradas no arquivo `src/main/resources/application.properties`:

| Propriedade | Valor padrão | Descrição |
|---|---|---|
| `server.port` | `8083` | Porta do BFF |
| `usuario_url` | `http://localhost:8080/usuario` | Base da API de usuários |
| `tarefa_url` | `http://localhost:8081/tarefas` | Base da API de tarefas |
| `notificacao_url` | `http://localhost:8082/email` | Base da API de notificação |
| `cron.horario` | `0 0/5 * * * ?` | Cron de busca e notificação |
| `usuario.email` | `admin@admin.com` | Usuário usado pelo agendamento automático |
| `usuario.senha` | `1234` | Senha usada pelo agendamento automático |

Os valores podem ser sobrescritos por variáveis de ambiente seguindo a conversão do Spring, por exemplo:

```properties
usuario_url=http://usuario-cadastro:8080/usuario
tarefa_url=http://agendador-tarefas:8081/tarefas
notificacao_url=http://notificacao:8082/email
```

## Executando localmente

Inicie os serviços externos nas portas configuradas e execute:

```bash
./mvnw spring-boot:run
```

No Windows:

```powershell
.\mvnw.cmd spring-boot:run
```

A aplicação ficará disponível em `http://localhost:8083`.

Swagger UI: `http://localhost:8083/swagger-ui/index.html`

## Build e testes

```bash
./mvnw clean package
```

Ou no Windows:

```powershell
.\mvnw.cmd clean package
```

O JAR gerado ficará em `target/bff-agendador-0.0.1-SNAPSHOT.jar`.

```bash
java -jar target/bff-agendador-0.0.1-SNAPSHOT.jar
```

## Docker

O projeto inclui `Dockerfile` e `docker-compose.yml`. O Compose presume que os diretórios dos serviços relacionados estejam disponíveis como diretórios irmãos a este projeto:

```text
Repositorios/
├── agendador-tarefas/
├── usuarioCadastro/
├── notificacao/
└── wora/
```

Construa e execute a aplicação:

```bash
docker compose up --build
```

Serviços disponibilizados pelo Compose:

| Serviço | Porta local |
|---|---|
| Wora/BFF | `8083` |
| Usuários | `8080` |
| Agendador | `8081` |
| Notificação | `8082` |
| PostgreSQL | `5433` |
| MongoDB | `27017` |

## Principais endpoints

Todas as rotas protegidas exigem o cabeçalho:

```http
Authorization: Bearer <token>
```

### Usuários

| Método | Rota | Descrição |
|---|---|---|
| `POST` | `/usuario` | Cadastra um usuário |
| `POST` | `/usuario/login` | Realiza login e retorna o token |
| `GET` | `/usuario?email={email}` | Busca usuário por e-mail |
| `PUT` | `/usuario` | Atualiza dados do usuário |
| `DELETE` | `/usuario/{email}` | Remove um usuário |
| `POST` | `/usuario/endereco` | Cadastra endereço |
| `PUT` | `/usuario/endereco?id={id}` | Atualiza endereço |
| `POST` | `/usuario/telefone` | Cadastra telefone |
| `PUT` | `/usuario/telefone?id={id}` | Atualiza telefone |
| `GET` | `/usuario/endereco/{cep}` | Consulta endereço pelo CEP |

Exemplo de login:

```json
{
  "email": "usuario@email.com",
  "senha": "senha123"
}
```

Exemplo de cadastro de usuário:

```json
{
  "nome": "Maria Silva",
  "email": "usuario@email.com",
  "senha": "senha123",
  "enderecos": [],
  "telefones": []
}
```

### Tarefas

| Método | Rota | Descrição |
|---|---|---|
| `POST` | `/tarefas` | Cria uma tarefa |
| `GET` | `/tarefas` | Lista tarefas do usuário autenticado |
| `GET` | `/tarefas/eventos?dataInicial={inicio}&dataFinal={fim}` | Lista tarefas por período |
| `PUT` | `/tarefas?id={id}` | Atualiza uma tarefa |
| `PATCH` | `/tarefas?id={id}&status={status}` | Atualiza o status da notificação |
| `DELETE` | `/tarefas?id={id}` | Remove uma tarefa |

Exemplo de tarefa:

```json
{
  "nomeDaTarefa": "Reunião com o cliente",
  "descricao": "Apresentar resultados da sprint",
  "dataEvento": "01-12-2026 15:30:00"
}
```

Datas de entrada e saída são esperadas no formato `dd-MM-yyyy HH:mm:ss`.

## Agendamento automático

O job configurado em `CronService` executa periodicamente a busca de tarefas agendadas para a próxima hora. Para cada tarefa encontrada:

1. envia a tarefa ao serviço de notificação;
2. altera o status para `NOTIFICADO`.

A frequência padrão é a cada cinco minutos:

```properties
cron.horario=0 0/5 * * * ?
```

## Estrutura do projeto

```text
src/main/java/com/wora/bffagendador/
├── business/              # Regras de aplicação e serviços
├── controller/            # Endpoints REST
└── infrastructure/
    ├── client/            # Clientes OpenFeign
    ├── exception/         # Exceções da aplicação
    └── security/          # Configuração do esquema JWT/Swagger
