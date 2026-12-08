# dc-host-monitoring

Host monitoring stack: Prometheus + Grafana + Loki + Promtail + Node Exporter + cAdvisor + Alertmanager.

## Quick start

```bash
cp .env.sample .env
vim .env
make up
```

> **Note:** `make up` pre-creates the `.docker_volumes/` data directories (prometheus, grafana, loki) with `chmod 777` so each container's own user can write to them.

## Commands

### Lifecycle

```
make d          # deploy (git pull + recreate)
make r          # recreate (build + stop + up)
make up         # start (creates volumes with permissions)
make stop       # stop
make down       # stop and remove
make ps         # status
make l          # follow logs
```

### Formatting

```
make format     # prettier --write .
make f          # alias for format
```

## Web UIs

- Grafana: http://localhost:3000 (default: admin/admin)
- Prometheus: http://localhost:9090
- Loki API: http://localhost:3100 (no UI of its own — query logs via Grafana → Explore)

## Grafana provisioning

Datasources (Prometheus, Loki) and the three dashboards (node-exporter full, docker/cAdvisor, Loki logs) are provisioned automatically from `grafana/provisioning/` and `grafana/dashboards/` on start — nothing to add or import by hand. To change a dashboard, edit its JSON there and restart Grafana.

## Alerts to Telegram

Rules (`prometheus/rules.yml`): disk `/` over 80 % and 90 %, memory over 90 %, CPU over 90 %, a scrape target down.
Alertmanager sends them to Telegram when both are set, otherwise it runs without a receiver as before:

1. Bot token in `alertmanager/secrets/telegram_bot_token` (gitignored, one line). Alertmanager runs as `nobody`,
   so give the file to that uid: `sudo chown 65534:65534 alertmanager/secrets/telegram_bot_token && sudo chmod 400 alertmanager/secrets/telegram_bot_token`.
2. `ALERT_TELEGRAM_CHAT_ID` in `.env` — the user or group that pressed Start in the bot; `ALERT_HOST_NAME` names the host in messages.

Then `make r`. The container log says `Telegram receiver on`; an unreadable token file is logged as `ERROR … cannot read it`.
