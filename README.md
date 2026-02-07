# Local Rabbit

Local development infrastructure that mirrors remote RabbitMQ queue definitions into a local Docker environment. Fetches exchange and queue configurations from a remote RabbitMQ instance, transforms them for local compatibility, and spins up RabbitMQ + MongoDB containers ready for development.

## What It Does

1. **Fetches** RabbitMQ definitions (exchanges, queues, bindings) from a remote server via the Management API
2. **Transforms** incompatible exchange types -- `x-delayed-message` exchanges are converted to their underlying type (`direct`, `topic`, `fanout`) so they work without the delay plugin locally
3. **Runs** local RabbitMQ and MongoDB containers with the fetched definitions auto-loaded on startup

## Prerequisites

- [Docker](https://docs.docker.com/get-docker/) & Docker Compose
- [Node.js](https://nodejs.org/)
- [`jq`](https://jqlang.github.io/jq/) -- JSON processor
- `curl`

## Setup

1. Clone the repository:

   ```bash
   git clone https://github.com/Nil9711/Local-Rabbit.git
   cd Local-Rabbit
   ```

2. Edit `fetch-queues-and-databases.sh` and replace the placeholder credentials with your remote RabbitMQ connection details:

   ```bash
   RABBIT_USER="your-username"
   RABBIT_PASS="your-password"
   RABBIT_HOST="your-rabbit-host"
   ```

## Usage

### Fetch queue definitions from remote

```bash
npm run fetch
```

This connects to the remote RabbitMQ Management API, downloads the full definitions export, and produces a `definitions.dev.json` file with locally-compatible exchange types.

### Start infrastructure

```bash
npm run infra:up
```

Starts RabbitMQ and MongoDB in detached Docker containers. RabbitMQ automatically loads the fetched queue definitions on startup.

### Stop infrastructure

```bash
npm run infra:down
```

### Reset (remove all data)

```bash
npm run infra:reset
```

Stops containers and deletes all persisted data (`rabbitmq-data/` and `mongo-data/` directories).

## Services

| Service              | Port  | Credentials   |
| -------------------- | ----- | ------------- |
| RabbitMQ (AMQP)      | 5672  | admin / admin |
| RabbitMQ Management   | 15672 | admin / admin |
| MongoDB              | 27017 | admin / admin |

### Connection Strings

- **RabbitMQ**: `amqp://admin:admin@localhost:5672`
- **RabbitMQ Management UI**: [http://localhost:15672](http://localhost:15672)
- **MongoDB**: `mongodb://admin:admin@localhost:27017`

## Project Structure

```
.
├── docker-compose.yml              # RabbitMQ + MongoDB service definitions
├── fetch-queues-and-databases.sh   # Script to fetch & transform remote definitions
├── rabbit/
│   └── rabbitmq.conf               # RabbitMQ config (loads definitions on boot)
├── package.json                    # npm scripts for common commands
├── definitions.json                # Raw definitions fetched from remote (generated)
└── definitions.dev.json            # Transformed definitions for local use (generated)
```

## How the Fetch Script Works

The `fetch-queues-and-databases.sh` script:

1. Pulls the full RabbitMQ definitions export via `curl` from the remote Management API (`/api/definitions`)
2. Pipes the JSON through `jq` to find exchanges with type `x-delayed-message`
3. Replaces their type with the value from `arguments["x-delayed-type"]` (defaults to `direct`) and clears the arguments
4. Writes the result to `definitions.dev.json`, which is mounted into the RabbitMQ container

This means your local RabbitMQ starts with the same queues, exchanges, and bindings as the remote environment -- without needing the `rabbitmq-delayed-message-exchange` plugin.

## License

ISC
