"""Starts KDX CRM on this PC and opens the browser. Started by "2 Start KDX CRM.bat"."""
import os
import threading
import webbrowser

from waitress import serve

os.environ.setdefault("DJANGO_SETTINGS_MODULE", "config.settings")
from django.conf import settings  # noqa: E402

from config.wsgi import application  # noqa: E402

HOST, PORT = os.environ.get("HOST", "127.0.0.1"), int(os.environ.get("PORT", "8000"))

if __name__ == "__main__":
    url = f"http://localhost:{PORT}/"
    print(f"KDX CRM version {settings.VERSION} is running at {url}\nKeep this window open. Close it to stop the CRM.")
    if os.environ.get("NO_BROWSER") != "1":
        threading.Timer(1.5, webbrowser.open, args=[url]).start()
    serve(application, host=HOST, port=PORT, threads=16, ident=None)
