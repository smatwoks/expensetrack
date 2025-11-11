Deploying to Render — quick guide

This project is prepared to deploy to Render.com. Render requires a proper WSGI server (we use Gunicorn) and a managed database for production.

What I added
- `gunicorn` to `requirements.txt` (so Render can run the app).
- `render.yaml` — an example Render manifest that defines a Web Service and a Postgres instance. Update `repo` and `region` as needed.

Quick manual steps (recommended)

1) Push your code to GitHub (branch `main` or change the `render.yaml` branch). Make sure `requirements.txt`, `manage.py`, and the `expensetrackerproject/` folder are in the repo.

2) Create a new Web Service on Render
- In Render dashboard, click "New" → "Web Service" → "Connect a repository" → choose this repo
- Build command: pip install -r requirements.txt
- Start command: gunicorn expensetrackerproject.wsgi:application --workers 3 --bind 0.0.0.0:$PORT
- Environment: Python 3

3) Add a managed Postgres database on Render (either from `render.yaml` or Create → Database)
- Use the same region as the web service.
- After creation, note the DATABASE_URL (Render provides this).

4) Set environment variables in the Web Service settings
- DJANGO_SETTINGS_MODULE=expensetrackerproject.settings
- SECRET_KEY=<a long, random string — do NOT commit this>
- DEBUG=False
- DATABASE_URL=<the value Render provides for the DB service> (you can also link the managed DB in the UI)
- ALLOWED_HOSTS=.onrender.com or explicit host(s)

5) Migrations & collectstatic
- Render supports running one-off jobs. You can run:
  - `render shell` (if using Render's CLI) or create a cron/one-off job in the UI to run:
    ```bash
    pip install -r requirements.txt
    python manage.py migrate
    python manage.py collectstatic --noinput
    ```
  - Alternatively, run migrations from your local machine against the Render Postgres if remote connections are permitted, but one-off jobs are easier.

6) Verify
- Open the web service URL in the browser. Check the service logs on Render for errors.

Notes
- Do NOT use SQLite on Render for production — Render's filesystem is ephemeral and SQLite won't persist between deploys. Use the managed Postgres.
- `settings.py` already supports reading `DATABASE_URL` via `dj-database-url`. Make sure `DATABASE_URL` env var is set to the provided connection string.
- If you want automatic deploys from the manifest, push `render.yaml` to the repo root and connect the repo from Render (Render will detect the manifest).

I added a `Procfile` and a Render job manifest to the repository so you can run migrations/collectstatic as a one-off job on Render.

How to use the Render job to run migrations after deploy
1. Deploy the web service as described above.
2. In Render's dashboard, go to the Jobs section (or use the manifest) and run the `migrate-and-collectstatic` job.
  - The job will run `python manage.py migrate` and `python manage.py collectstatic --noinput` in the same repo environment.
3. Check the job logs for success; then open the web service URL.

Notes:
- The Procfile allows Render (and other hosts that look for a Procfile) to run Gunicorn automatically.
- The job uses the same repo and branch and expects environment variables (DATABASE_URL, SECRET_KEY, etc.) set in the Render web service or project settings.

If you want, I can also add a `settings_prod.py` for stricter security flags and instructions to use it on Render (set `DJANGO_SETTINGS_MODULE` to `expensetrackerproject.settings_prod` in the Render env vars)."