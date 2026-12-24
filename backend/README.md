# LUMEN local backend

A small, **local-only** backend for the LUMEN game. It is written in plain Dart using only `dart:io` — **no third-party packages** are required, and it is not intended for production or public hosting.

## Run it

bash
dart backend/server.dart [port]


The port argument is optional. If omitted, the server listens on **8787**.

Example:

bash
dart backend/server.dart 8787


## Endpoints

| Method | Path | Purpose |
| --- | --- | --- |
| GET | `/health` | Liveness check — confirms the server is running. |
| GET | `/profile` | Returns the stored player profile. |
| GET | `/leaderboard` | Returns the leaderboard entries. |
| GET | `/shop` | Returns the shop catalogue. |
| POST | `/profile` | Creates or updates the player profile. |
| POST | `/results` | Submits a game result. |
| POST | `/shop/buy` | Purchases a shop item. |
| POST | `/daily/claim` | Claims the daily reward. |

## Persistence

Data is saved locally in **`backend/data.json`**. The file is read on startup and rewritten as state changes, so the server keeps its state across restarts without needing a database.

## CORS

Responses include permissive CORS headers so a browser-based client (for example the Flutter web build) can call the server from another origin during local development.

## App connection and offline behaviour

The app is configured to talk to the backend at **`http://localhost:8787`**. If the backend is not running or a request fails, the app falls back to its built-in offline mode. The game itself runs standalone — the backend is optional and only adds persistence for profile, results, leaderboard, shop and daily rewards.
