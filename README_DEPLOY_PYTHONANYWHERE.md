Quick deploy to PythonAnywhere (SQLite - free tier)

This guide automates a simple, quick deployment of the project to PythonAnywhere using the built-in SQLite database. This is recommended for testing and small personal projects. For production you should use a managed DB and set DEBUG=False.

Prerequisites on PythonAnywhere
- A PythonAnywhere account (free account is fine for SQLite).
- A Bash console on PythonAnywhere.

What the included script does
- clones/pulls the repo (you can also upload files manually)
- creates a virtualenv (Python 3.11 recommended)
- installs packages from `requirements.txt`
- runs `migrate` and `collectstatic`
- creates a Django superuser interactively (optional)

How to use
1. Push your code to GitHub (or upload the project files via the PythonAnywhere Files UI). If using GitHub, note the repo URL.

2. On PythonAnywhere, open a Bash console and run the script. If you uploaded files manually, run the commands from step 4 instead.

If you have a GitHub repo, run these commands (replace <your-github-repo-url> and <your-username> accordingly):

```bash
# Clone repository (or pull if it already exists)
git clone <your-github-repo-url> expensetracker || (cd expensetracker && git pull)
cd expensetracker

# Create virtualenv (adjust python version if needed)
python3.11 -m venv venv
source venv/bin/activate

# Upgrade pip and install requirements
pip install --upgrade pip
pip install -r requirements.txt

# Ensure environment variables (set in Web tab is preferred)
# For quick testing you can export them in the console (not persistent):
export DJANGO_SETTINGS_MODULE=expensetrackerproject.settings
export SECRET_KEY='replace-this-with-a-long-random-string'
export DEBUG=False

# Apply migrations and collect static files
python manage.py migrate
python manage.py collectstatic --noinput

# Create a superuser (optional)
python manage.py createsuperuser

# Now go to the Web tab in PythonAnywhere and configure the web app
# - Set the source code directory to: /home/<your-username>/expensetracker
# - Set the working directory to the same
# - Set the virtualenv to: /home/<your-username>/expensetracker/venv
# - In the WSGI configuration file, set:
#     import os, sys
#     path = '/home/<your-username>/expensetracker'
#     if path not in sys.path:
#         sys.path.append(path)
#     os.environ['DJANGO_SETTINGS_MODULE'] = 'expensetrackerproject.settings'
#     from django.core.wsgi import get_wsgi_application
#     application = get_wsgi_application()

# Static files mapping (in Web tab):
# URL: /static/  -> Directory: /home/<your-username>/expensetracker/staticfiles
# URL: /media/   -> Directory: /home/<your-username>/expensetracker/media

# After configuring the Web tab, hit Reload. Your site will be at <your-username>.pythonanywhere.com
```

Notes & next steps
- This quick flow uses SQLite which stores data in a file inside your home directory. For collaborative or production use, pick a managed DB.
- For persistent environment variables, set them in the Web -> Environment Variables section on PythonAnywhere. Do not store secrets in the repo.
- To enable HTTPS-only security flags (HSTS, secure cookies), create a separate production settings file and set `DJANGO_SETTINGS_MODULE` accordingly. I can help add that if you'd like.

If you want, I can also:
- Add a `settings_prod.py` that enables secure flags and expects env-only secrets.
- Prepare GitHub Actions to auto-deploy to PythonAnywhere via their API (requires token).

Tell me if you'd like me to create a `settings_prod.py` now.