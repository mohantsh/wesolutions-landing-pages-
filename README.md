# wesolutions landing pages

The static landing pages, each served by its own nginx container on the VPS behind Traefik.

| Folder | Address | On the VPS |
|---|---|---|
| `wesolutions/` | https://wesolutions.tech | container `wesolutions-site`, `/root/wesolutions-site` |
| `wesales/` | https://wesales.wesolutions.tech | container `wesales-landing`, `/root/wesales-landing` |

Each folder has:

- `site/`: the page's files, copied as they are (no build step)
- `deploy/`: `deploy.sh` (runs on the VPS), `docker-compose.yml` and `nginx.conf`

The weClinicAI landing page (clinic.wesolutions.tech) is not here: the clinic app renders it, in `Clinic_WP_AI/public/index.html`.

## Deploying

A push to `main` deploys every page whose folder changed (`.github/workflows/deploy.yml`). To deploy both, run the **Deploy** workflow by hand from the Actions tab.

`deploy.sh` swaps the new files in with one move, keeps the old ones as `site.prev`, and checks the page answers. If it doesn't, the previous site goes back and the run fails.

The repository needs one secret, `VPS_SSH_KEY`: the same deploy key as `elkhalil-bot` uses.

**Edit the pages here, not on the server.** Every deploy replaces the whole folder on the VPS, so a change made there by hand is lost at the next push.
