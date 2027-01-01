# tiernow

A modern tier list creator with real-time collaboration and no ads.

## Developing

With Docker Compose v2 installed and Docker running, run this from the repository root:

```sh
docker compose up --build
```

Open [Tiernow](http://localhost) once the services are ready. The backend is also available at [localhost:5452](http://localhost:5452).

On first startup, `garage-init` configures a 1 GB local Garage node, creates the `tiernow` bucket and grants `tiernow-app-key` access. It exits successfully before the backend starts. Later runs reuse the existing layout, bucket and key.

Compose passes the credentials to the backend through a read-only Docker volume. If you followed the old setup instructions, your existing Garage data stays in place. Compose no longer uses the Garage credentials in `.env`.

To stop the stack, press Ctrl+C. Use `docker compose up` to start it again, adding `--build` after changes to the images or setup script.

## Building

To create a production version:

```bash
bun run build
```

You can preview the production build with `bun run preview`.
