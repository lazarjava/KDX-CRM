"""First-time setup for a trial copy on one PC. Started by "1 Install KDX CRM.bat". Safe to run again."""
import base64
import os
import secrets
import subprocess
import sys
import venv
from pathlib import Path

ROOT = Path(__file__).resolve().parent
os.chdir(ROOT)
ENV_DIR = ROOT / ".venv"
PYTHON = ENV_DIR / ("Scripts/python.exe" if os.name == "nt" else "bin/python")


def run(*args, quiet=False):
    return subprocess.run([str(PYTHON), *args], check=True, stdout=subprocess.DEVNULL if quiet else None)


def write_env():
    path = ROOT / ".env"
    if path.exists():
        return
    key = base64.urlsafe_b64encode(os.urandom(32)).decode()
    path.write_text(
        "# Trial copy on this PC. See .env.example for production settings.\n"
        f"SECRET_KEY={secrets.token_urlsafe(50)}\nFIELD_ENCRYPTION_KEY={key}\n"
        "DEBUG=False\nUSE_HTTPS=False\nALLOWED_HOSTS=localhost,127.0.0.1\n"
        "DB_ENGINE=sqlite\nALLOW_SQLITE=True\nALLOW_DEMO_DATA=True\n", encoding="utf-8")


def main():
    if sys.version_info < (3, 11):
        sys.exit("Python 3.11 or newer is needed. Install it from https://www.python.org/downloads/ and run this again.")
    print("1 of 4  Preparing a private Python folder...")
    if not PYTHON.exists():
        venv.create(ENV_DIR, with_pip=True)
    print("2 of 4  Installing components (needs internet, takes a few minutes)...")
    run("-m", "pip", "install", "--disable-pip-version-check", "-q", "-r", "requirements.txt")
    print("3 of 4  Creating the database...")
    write_env()
    run("manage.py", "migrate", "-v", "0")
    run("manage.py", "collectstatic", "--noinput", "-v", "0")
    print("4 of 4  Starting data")
    empty = subprocess.run([str(PYTHON), "manage.py", "shell", "-v", "0", "-c", "from apps.core.models import User; print(User.objects.count())"],
                           check=True, capture_output=True, text=True).stdout.split()[-1:] == ["0"]
    if empty:
        demo = input("\nLoad fictional demo staff and projects so you can look around? (Y/N): ").strip().lower()
        if demo.startswith("y"):
            run("manage.py", "seed_demo")
        else:
            email = ""
            while "@" not in email:
                email = input("Email address for the Super Admin login: ").strip()
            run("manage.py", "create_admin", "--email", email)
            input("Write the password down now, then press Enter to continue.")
    print("\nFinished. Now double-click \"2 Start KDX CRM\".")


if __name__ == "__main__":
    try:
        main()
    except subprocess.CalledProcessError as exc:
        sys.exit(f"\nSetup stopped. The step that failed: {' '.join(map(str, exc.cmd[1:]))}")
