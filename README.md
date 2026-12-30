# KDX CRM

Company management for KDX Engineering: people, attendance, leave, timesheets, projects, payroll and accounts, with separate Super Admin, HR, Accounts, Project Manager and Employee views.

## Try it on a Windows PC

1. Unzip the folder somewhere simple, such as `C:\KDX-CRM`. Do not run it from inside the ZIP or from OneDrive.
2. Double-click **1 Install KDX CRM**. If Python is missing, the download page opens: install it, tick **Add python.exe to PATH**, and double-click the file again.
3. Answer **Y** to load 100 fictional demo staff, or **N** to start empty with your own Super Admin login.
4. Double-click **2 Start KDX CRM**. The browser opens at http://localhost:8000. Keep the black window open while you use it.

Demo logins, all with the password `KdxDemo#2026`:

| Login | View |
|---|---|
| admin@kdx.example | Super Admin |
| hr@kdx.example | HR |
| accounts@kdx.example | Accounts |
| pm@kdx.example | Project Manager |
| employee@kdx.example | Employee |

**3 Backup KDX CRM** saves the database and files into `backups`. **4 Run Tests** runs the automated checks.

To replace the demo with real data, close the CRM, delete the `data` folder and the `.env` file, then run the install file again and answer N.

The trial copy listens only on its own PC. For the whole team, use the production setup below.

## Installing an update

1. Double-click **3 Backup KDX CRM**, then close the CRM.
2. Extract the new ZIP over the same place and choose **Replace the files**.
3. Double-click **1 Install KDX CRM**, then **2 Start KDX CRM**. Your data stays. The version is shown on the sign-in page.

## First steps with real data

1. **Settings**: company details, GSTIN, start time, weekly offs, daily target, overtime and numbering. Set the next invoice number so it follows your last real invoice.
2. **Leave setup** and **Attendance, Holidays**: allowances, and the holiday list for the year.
3. **Employees**: add HR first, then everyone else. Add a salary and bank details to each.
4. **Users and roles**: give HR, Accounts and Project Managers their roles. Only the Super Admin can do this.
5. **Clients**, then **Projects**: assign the team, then add tasks.
6. **GST and categories**: confirm the rates with your accountant.

## Working days

- The attendance and payroll month runs from the 26th to the 25th. December is 26 November to 25 December. The start day is in **Settings**.
- Sundays and the 1st, 3rd and 5th Saturdays are off. This rule is also in Settings.
- To swap a day, open **Working days, Change a day**. Project managers decide for their own teams, and the Super Admin can also change a day for everyone. HR sees every change but cannot make one. The people affected are told, and their attendance, leave and timesheet targets follow.
- Work on a day off shows as **OT**: a full day or half a day. It is paid only through approved timesheet overtime.
- **Overtime pay** is monthly salary, divided by the working days in that month, divided by 8, for each approved hour.
- A swap is refused once payroll for that month has been submitted.
- Leave is 12 CL and 6 ML a year, reduced for people who join during the year. Use **Leave setup, Individual allowances** when someone's number differs.

## Rules worth knowing

- **Approve several** on the Timesheet review page approves many normal days at once. Days with extra time are left out.
- **Overtime** is never automatic. A reviewer sees the extra time and chooses how much to approve. Only approved overtime reaches payroll.
- **Payroll** goes Draft, Awaiting approval, Approved, Paid. The person who prepared it cannot approve it unless Settings allows it. There is one payroll per month. It can be submitted from the last day of the payroll month (the 25th), and that month is then locked.
- **Unmarked days** are paid, but listed as warnings that HR must confirm.
- **Unpaid days** cost one working day's pay (or one calendar day's, in Settings).
- **Salary** changes add a new row. Mid-month changes, joiners and leavers are paid by calendar day.
- **Payslips** appear to the employee once Accounts records the payment. Recording a payment does not move any money.
- **Invoices** get their number when issued. After that they can be voided, not edited.
- **Reminders** go out once a day, when the first person opens the dashboard.

## Statutory limits

Provident fund, professional tax, TDS and GST use the amounts and rates you enter. The system does not work out statutory liability, file returns, or claim compliance. Have an accountant confirm the setup before relying on it.

## Production

Production needs PostgreSQL and HTTPS. The app refuses to start on SQLite unless `ALLOW_SQLITE` is set.

### The simple way: one Ubuntu server

1. Create a server with **Ubuntu 24.04**, 4 GB memory and a password you choose. Note its IP address.
2. Point the web address (an **A record**) at that IP address.
3. Double-click **5 Put CRM online** and answer the questions. Choose demo first to test, then run it again and choose real.
4. Double-click **6 Download online backup** once a week. It also saves the encryption key, so keep the file private.

`deploy/server_setup.sh` installs PostgreSQL, the CRM, a daily backup, daily reminders, HTTPS through Caddy, a firewall and automatic security updates. Running it again installs a new version and keeps real data. The settings are in `/etc/kdx/env`.

### By hand, on another system

Install PostgreSQL 16 or newer. In psql or pgAdmin:

```sql
CREATE USER kdx_crm WITH PASSWORD 'choose-a-long-password';
CREATE DATABASE kdx_crm OWNER kdx_crm;
```

Fill in the `DB_` lines in `.env`, then:

```
python -m venv .venv
.venv/bin/pip install -r requirements.txt
.venv/bin/python manage.py migrate
.venv/bin/python manage.py collectstatic --noinput
.venv/bin/python manage.py create_admin
.venv/bin/gunicorn config.wsgi --bind 127.0.0.1:8000 --workers 3 --threads 4
```

On Windows use `.venv\Scripts\python.exe`, and `run_server.py` in place of gunicorn. Put a reverse proxy with HTTPS in front, set `BEHIND_PROXY=True`, and make sure port 8000 is not reachable from outside.

### Restore a backup

The ZIP holds `database.sqlite3` or `database.dump`, and `private_media`.

- SQLite: stop the CRM, put the file at `data/kdx_crm.sqlite3`, and delete any `-wal` and `-shm` files beside it.
- PostgreSQL: `pg_restore --clean --if-exists --no-owner -d kdx_crm database.dump`
- Copy `private_media` back into the project folder.

Restoring also needs the same `FIELD_ENCRYPTION_KEY`. The key is not in the CRM's own backup ZIP (only **6 Download online backup** adds it): **keep a copy of `.env` somewhere safe**, or bank account numbers cannot be read again.

### Before going live

- `python manage.py check --deploy` shows at most the two HSTS notes (subdomains and preload), which are your choice.
- `DEBUG=False`, no `ALLOW_SQLITE`, no `ALLOW_DEMO_DATA`.
- A test backup has been restored.
- Your accountant has checked one real payroll and one real invoice.

## For developers

```
python manage.py test tests                     # all tests
python manage.py test tests.test_money          # one area
python manage.py makemigrations --check         # models and migrations agree
python manage.py send_reminders                 # optional, for a scheduler
```

The race-condition tests run only when `DB_ENGINE=postgresql`. See `docs/ARCHITECTURE.md` for the design, permissions and database.
