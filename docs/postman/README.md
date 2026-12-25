# Postman collection

Try the API of the connector by hand, without the platform: create `Notification` instances, send notifications to a local endpoint as raw JSON and with templates, and delete the instances again.

| File | Content |
|---|---|
| `webhook-notification-provider.postman_collection.json` | The requests, in four folders |
| `webhook-notification-provider.postman_environment.json` | The variables, with test values only |

## 1. Start a database, a receiver and the connector

```sh
docker network create webhooknp
```

```sh
docker run -d --rm --name webhooknp-db --network webhooknp \
  -e POSTGRES_DB=webhooknp -e POSTGRES_USER=webhooknp -e POSTGRES_PASSWORD=local-test \
  postgres:18-alpine
```

The receiver is a small web server that prints every request it gets:

```sh
docker run -d --rm --name webhook-receiver --network webhooknp python:3-alpine python -u -c '
from http.server import BaseHTTPRequestHandler, HTTPServer
class Receiver(BaseHTTPRequestHandler):
    def do_POST(self):
        body = self.rfile.read(int(self.headers["Content-Length"])).decode()
        print(self.headers, body, sep="", end="\n\n")
        self.send_response(204)
        self.end_headers()
HTTPServer(("", 9000), Receiver).serve_forever()'
```

```sh
docker run -d --name webhooknp-connector --network webhooknp --restart on-failure \
  -p 127.0.0.1:8080:8080 \
  -e JDBC_URL=jdbc:postgresql://webhooknp-db:5432/webhooknp \
  -e JDBC_USERNAME=webhooknp -e JDBC_PASSWORD=local-test \
  hub.omnitrustregistry.com/ilm/webhook-notification-provider:1.1.0
```

The connector listens on `http://localhost:8080` after a few seconds. The database is lost when its container stops. To try your own build, use the tag of your image.

## 2. Set the variables

Import both files into Postman and select the environment. The defaults work for the containers above.

| Variable | Purpose |
|---|---|
| `connectorUrl` | Address of the connector |
| `webhookUrl` | Endpoint that receives the notifications, as the connector sees it |
| `jsonTemplate`, `xmlTemplate` | Templates of the request body. The requests encode them as the connector expects |

The requests set the other variables.

## 3. Run the requests

Run the folders in order:

1. **Connector:** functions, health and attributes, and a URL that the connector refuses.
2. **Send raw JSON:** creates an instance and sends a notification.
3. **Send with a template:** the same with a JSON and an XML template, and a template that the connector refuses.
4. **Clean up:** deletes the instances.

To run everything from the command line, use [newman](https://github.com/postmanlabs/newman):

```sh
npx newman run docs/postman/webhook-notification-provider.postman_collection.json \
  -e docs/postman/webhook-notification-provider.postman_environment.json
```

See what the endpoint received, and what the connector logged about it:

```sh
docker logs webhook-receiver
```

```sh
docker logs webhooknp-connector
```

## 4. Stop the containers

```sh
docker rm -f webhooknp-connector webhook-receiver webhooknp-db
```

```sh
docker network rm webhooknp
```
