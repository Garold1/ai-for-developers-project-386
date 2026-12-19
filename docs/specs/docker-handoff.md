# Docker image and runtime handoff

This document defines the implementation handoff for the call-booking application. It does not
require or add a Dockerfile. The application remains a FastAPI backend with a Vite-built React UI.

## Image and process

- Build one application image from the repository root with:

  ```bash
  docker build -t call-booking .
  ```

- Start the application with:

  ```bash
  docker run --rm -p 8000:8000 call-booking
  ```

- The image exposes container port `8000`. The application listens inside the container on
  `0.0.0.0:8000`.

- One container runs one application process. That process serves the built Vite UI and the FastAPI
  API from the same origin: the UI is at `/`, API routes are under `/api`, and `GET /health` stays
  at the root path.

- Do not require Docker Compose, a separate frontend container, or a separate frontend server.

## Health and data lifecycle

- `GET /health` returns HTTP `200` when the application is available and is the container's
  smoke/health check.

- Meeting types and bookings are held in memory. Stopping and starting a container starts with
  empty application data; no volume or durable database is required.

- Persistence and horizontal scaling are out of scope. Multiple application processes or replicas
  are not supported because they would not share in-memory state.

## README handoff

When the application is implemented, add a Docker section to `README.md`. It must include the exact
build and run commands listed under [Image and process](#image-and-process), in that order, along
with the following content (wording may be adjusted only if all facts and commands remain
equivalent):

````markdown
### Запуск в Docker

Соберите образ и запустите приложение командами из раздела Image and process выше.

Откройте веб-интерфейс: <http://localhost:8000>. Веб-интерфейс и API работают с одного адреса;
маршруты API находятся под `/api`. Приложение слушает порт `8000`.

Проверка доступности:

```bash
curl --fail http://localhost:8000/health
```

`GET /health` должен вернуть HTTP `200`.

Типы встреч и записи хранятся только в памяти. После остановки и повторного запуска контейнера
созданные типы встреч и записи будут потеряны. В контейнере работает один процесс приложения;
несколько процессов или реплик не поддерживаются. Постоянное хранение данных и горизонтальное
масштабирование не входят в область текущей версии.
````

## Observable acceptance

The implementation satisfies this handoff when all of the following can be observed:

1. The canonical build command under [Image and process](#image-and-process) completes
   successfully and creates the `call-booking` image.
2. The canonical run command under [Image and process](#image-and-process) starts the
   application, which is reachable on host port `8000`.
3. A browser can load the Vite-built UI at `http://localhost:8000/`, and a documented API operation
   from the call-booking contract is reachable at the same origin under `/api` and returns its
   documented response. Neither requires a second container or origin.
4. `GET http://localhost:8000/health` returns HTTP `200`.
5. After creating a meeting type and booking, stopping the container and running the image again
   leaves both collections empty.
6. `README.md` includes the exact build and run commands from
   [Image and process](#image-and-process), application URL, health-check command and expected
   status, same-origin/single-process limitation, in-memory data-loss behavior, and the out-of-scope
   status of persistence and horizontal scaling.
