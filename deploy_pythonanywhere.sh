#!/bin/bash
# Quick setup script for PythonAnywhere (run from a Bash console on PythonAnywhere)
# Usage: upload this script into your project folder on PythonAnywhere and run: bash deploy_pythonanywhere.sh

set -e
REPO_DIR="$PWD"
VENV_DIR="$REPO_DIR/venv"
PYTHON=python3.11

echo "Using repository directory: $REPO_DIR"

# Create venv if missing
if [ ! -d "$VENV_DIR" ]; then
  echo "Creating virtualenv..."
  $PYTHON -m venv "$VENV_DIR"
fi

echo "Activating virtualenv..."
source "$VENV_DIR/bin/activate"

echo "Upgrading pip and installing requirements..."
pip install --upgrade pip
pip install -r requirements.txt

echo "Running migrations..."
export DJANGO_SETTINGS_MODULE=expensetrackerproject.settings
python manage.py migrate

echo "Collecting static files..."
python manage.py collectstatic --noinput

echo "Done. You may now create a superuser: python manage.py createsuperuser"

echo "Now configure the Web tab in PythonAnywhere:
 - Source code: $REPO_DIR
 - Virtualenv: $VENV_DIR
 - WSGI file: edit to set DJANGO_SETTINGS_MODULE=expensetrackerproject.settings
 - Static mappings: /static/ -> $REPO_DIR/staticfiles ; /media/ -> $REPO_DIR/media
Then Reload the web app."