# Local Rabbit

Quick setup for local RabbitMQ and MongoDB instances with queue definitions copied from remote environments.

## Prerequisites

- Docker & Docker Compose
- Node.js
- `jq` (for JSON processing)
- `curl`

## Usage

### 1. Fetch queue definitions from remote

```bash
npm run fetch
```

This fetches RabbitMQ definitions from the remote server and transforms them for local use (converts `x-delayed-message` exchanges to standard types).

### 2. Start infrastructure

```bash
npm run infra:up
```

### 3. Stop infrastructure

```bash
npm run infra:down
```

### 4. Reset (remove all data)

```bash
npm run infra:reset
```

## Services

| Service  | Port  | Credentials     |
|----------|-------|-----------------|
| RabbitMQ | 5672  | admin:admin     |
| RabbitMQ Management | 15672 | admin:admin |
| MongoDB  | 27017 | admin:admin     |

## Access

- RabbitMQ Management UI: http://localhost:15672
- MongoDB: `mongodb://admin:admin@localhost:27017`
