# Deploy KDX CRM on Vercel

This project is a Django application. Vercel's native Django/Python runtime detects
`manage.py` and loads `config.wsgi:application`; do not configure it as a static
React site and do not add a catch-all rewrite to `/api`.

## 1. Vercel project settings

Import the GitHub repository `lazarjava/KDX-CRM`. Set the Root Directory to the
directory containing `manage.py` (the repository root if `manage.py` is at root).
Use the Python framework/runtime. Leave Build Command and Output Directory empty
so Vercel can run Django's `collectstatic` integration.

The included `vercel.json` sets the Django function maximum duration to 60 seconds.

## 2. Required environment variables

Add these under Vercel > Project > Settings > Environment Variables for Production
(and Preview if you deploy previews):

- `DEBUG` = `False`
- `SECRET_KEY` = a new, long, random Django secret key
- `FIELD_ENCRYPTION_KEY` = a Fernet key (generate once and keep it permanently)
- `DATABASE_URL` = a PostgreSQL connection URL from a managed PostgreSQL provider
- `ALLOWED_HOSTS` = `kdx-crm-bice.vercel.app` (plus any custom domain, comma-separated)
- `CSRF_TRUSTED_ORIGINS` = `https://kdx-crm-bice.vercel.app` (plus any custom domain, comma-separated)
- `USE_HTTPS` = `True`

Vercel automatically adds its deployment hostnames to Django's allowed hosts and
CSRF origins when `VERCEL=1`; the explicit values above also cover the production
domain and custom domains.

Generate the Django secret key locally:

    python -c "from django.core.management.utils import get_random_secret_key; print(get_random_secret_key())"

Generate the field encryption key once:

    python -c "from cryptography.fernet import Fernet; print(Fernet.generate_key().decode())"

Do not regenerate `FIELD_ENCRYPTION_KEY` after real bank/account data has been
encrypted. Losing it makes previously encrypted bank account numbers unreadable.
Never commit either key or `DATABASE_URL` to GitHub.

## 3. Persistent private document storage (important)

The CRM stores employee documents, project drawings, bill scans and receipts.
Vercel's function filesystem is ephemeral, so local file storage is only a
temporary fallback and files can disappear between function instances/deployments.

For real use, configure an S3-compatible private bucket, such as AWS S3 or
Cloudflare R2, and add:

- `AWS_STORAGE_BUCKET_NAME` = bucket name
- `AWS_ACCESS_KEY_ID` = bucket access key
- `AWS_SECRET_ACCESS_KEY` = bucket secret
- `AWS_S3_ENDPOINT_URL` = provider endpoint (for Cloudflare R2:
  `https://<account-id>.r2.cloudflarestorage.com`)
- `AWS_S3_REGION_NAME` = `auto` for R2, or the bucket's region for S3

Keep the bucket private. The app generates short-lived signed URLs internally
through Django storage when serving permission-checked downloads. Do not make
the bucket public. If these variables are absent, uploads go to `/tmp` and are
not durable; that mode is for smoke-testing only.

## 4. Database migrations and first admin

After adding the environment variables, deploy once. Then run migrations against
the same production database from a trusted local machine:

1. Install the requirements: `python -m pip install -r requirements.txt`.
2. Copy the Vercel production environment variables into a local `.env` file
   (do not commit it), including `DATABASE_URL`, `SECRET_KEY`,
   `FIELD_ENCRYPTION_KEY`, `DEBUG=False`, and `USE_HTTPS=True`.
3. Run:

       python manage.py migrate
       python manage.py check --deploy
       python manage.py create_admin --help

4. Use the project's `create_admin` command to create the first Super Admin.
   Check its required arguments with the help command before running it.

If Vercel's managed database provider supplies a pooled URL, use its direct
connection URL for migrations if the provider recommends that.

## 5. Redeploy and verify

Redeploy from Vercel after setting environment variables. Test:

- `https://kdx-crm-bice.vercel.app/healthz/` returns `ok` (database connected).
- `https://kdx-crm-bice.vercel.app/login/` displays the sign-in page.
- Sign in with the Super Admin created above.

If `/healthz/` returns 503, check `DATABASE_URL`, network access and database SSL.
If Vercel shows HTTP 400, check the request host and ensure `ALLOWED_HOSTS` includes
the production/custom domain. If login POST returns 403, check
`CSRF_TRUSTED_ORIGINS` and HTTPS proxy settings.

## Platform note

Vercel functions are request-driven/serverless. The CRM's Ubuntu deployment script
installs a persistent service, PostgreSQL, daily backup/reminder timers and Caddy;
those systemd timers do not run on Vercel. Configure external scheduled jobs for
reminders/backups, and keep database backups at the provider. For an always-on
office CRM with persistent local media and scheduled jobs, the documented Ubuntu
server deployment remains the more complete production setup.
