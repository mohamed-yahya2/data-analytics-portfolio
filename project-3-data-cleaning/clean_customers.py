"""Clean the messy customer export.

Reads raw_customers.csv and writes clean_customers.csv.
Also prints a short report: how many rows each rule changed, how many rows
were removed, and how many cells were fixed.

Run it with:  python3 clean_customers.py
"""

import csv
import re
from datetime import datetime

RAW_FILE = "raw_customers.csv"
CLEAN_FILE = "clean_customers.csv"

# The 12 cities the company works in. Any other spelling is one of these.
CITIES = [
    "Cairo", "Giza", "Alexandria", "Tanta", "Mansoura", "Sohag",
    "Assiut", "Qena", "Luxor", "Aswan", "Minya", "Suez",
]

# Plan name -> the plan's proper name and its monthly price.
PLANS = {
    "basic": ("Basic", 150),
    "bas": ("Basic", 150),
    "premium": ("Premium", 250),
    "business": ("Business", 450),
    "bus": ("Business", 450),
}

# Status spelling -> the three statuses we use.
STATUSES = {
    "active": "Active",
    "actve": "Active",
    "cancelled": "Cancelled",
    "suspended": "Suspended",
}

# The date shapes found in the file. Dates with the year last are day/month/year.
DATE_FORMATS = ["%Y-%m-%d", "%d/%m/%Y", "%Y/%m/%d", "%d-%m-%Y", "%B %d, %Y"]

FIELDS = [
    "customer_id", "full_name", "email", "phone", "signup_date",
    "city", "plan", "monthly_fee", "status", "last_login",
]

# One counter per rule, so the report at the end can say what changed.
changes = {name: 0 for name in [
    "name", "email", "phone", "signup_date", "city",
    "plan", "fee", "status", "last_login",
]}


def read_date(text):
    """Read a date in any of the shapes in the file. Return None if it is not a date."""
    text = text.strip()
    for shape in DATE_FORMATS:
        try:
            return datetime.strptime(text, shape).date()
        except ValueError:
            pass
    return None


def clean_name(text):
    """Remove extra spaces and write the name in normal capitalisation."""
    return " ".join(text.split()).title()


def clean_email(text):
    """Lowercase the email and remove spaces."""
    return text.strip().lower().replace(" ", "")


def clean_phone(text):
    """Rewrite a phone number as +20 and the 10 digits that follow."""
    digits = re.sub(r"[^0-9]", "", text)
    if digits.startswith("00"):
        digits = digits[2:]
    if digits.startswith("20"):
        digits = digits[2:]
    return "+20" + digits


def clean_city(text):
    """Match a city spelling to the city list, ignoring case and spaces."""
    wanted = text.strip().lower()
    for city in CITIES:
        if city.lower() == wanted:
            return city
    return text.strip().title()


def clean_fee(text, plan):
    """Turn the fee into a number. Blank fees are filled from the plan price."""
    text = text.strip().replace("EGP", "").replace(",", "").replace("-", "")
    if text == "":
        return str(PLANS[plan.lower()][1])
    return str(int(float(text)))


def clean_row(row):
    """Apply every rule to one row and count what changed."""
    fixed = dict(row)

    name = clean_name(row["full_name"])
    if name != row["full_name"]:
        changes["name"] += 1
    fixed["full_name"] = name

    email = clean_email(row["email"])
    if email != row["email"]:
        changes["email"] += 1
    fixed["email"] = email

    phone = clean_phone(row["phone"])
    if phone != row["phone"]:
        changes["phone"] += 1
    fixed["phone"] = phone

    date = read_date(row["signup_date"])
    signup = date.isoformat()
    if signup != row["signup_date"]:
        changes["signup_date"] += 1
    fixed["signup_date"] = signup

    city = clean_city(row["city"])
    if city != row["city"]:
        changes["city"] += 1
    fixed["city"] = city

    plan, _price = PLANS[row["plan"].strip().lower()]
    if plan != row["plan"]:
        changes["plan"] += 1
    fixed["plan"] = plan

    fee = clean_fee(row["monthly_fee"], plan)
    if fee != row["monthly_fee"]:
        changes["fee"] += 1
    fixed["monthly_fee"] = fee

    status = STATUSES[row["status"].strip().lower()]
    if status != row["status"]:
        changes["status"] += 1
    fixed["status"] = status

    # A last login that cannot be real becomes empty: no date, or a date
    # before the customer signed up.
    login = row["last_login"].strip()
    if login == "":
        fixed["last_login"] = ""
    elif login.upper() == "N/A":
        fixed["last_login"] = ""
        changes["last_login"] += 1
    else:
        login_date = read_date(login)
        if login_date is None or login_date < date:
            fixed["last_login"] = ""
            changes["last_login"] += 1
        else:
            if login_date.isoformat() != login:
                changes["last_login"] += 1
            fixed["last_login"] = login_date.isoformat()

    return fixed


def main():
    with open(RAW_FILE, newline="", encoding="utf-8") as handle:
        raw_rows = list(csv.DictReader(handle))

    # Rule 1: drop rows with no email and no phone. Nobody can contact them.
    rows = [r for r in raw_rows if r["email"].strip() or r["phone"].strip()]
    no_contact = len(raw_rows) - len(rows)

    cleaned = [clean_row(row) for row in rows]

    # Rule 11: remove exact duplicate rows, keeping the first copy.
    seen = set()
    unique = []
    for row in cleaned:
        key = tuple(row[field] for field in FIELDS)
        if key not in seen:
            seen.add(key)
            unique.append(row)
    exact_copies = len(cleaned) - len(unique)

    # Rule 12: the same customer saved twice. Keep the earliest sign-up.
    first_signup = {}
    for row in unique:
        key = (row["email"], row["phone"])
        if key not in first_signup or row["signup_date"] < first_signup[key]:
            first_signup[key] = row["signup_date"]
    final = [row for row in unique if row["signup_date"] == first_signup[(row["email"], row["phone"])]]
    saved_twice = len(unique) - len(final)

    final.sort(key=lambda row: row["customer_id"])

    with open(CLEAN_FILE, "w", newline="", encoding="utf-8") as handle:
        writer = csv.DictWriter(handle, fieldnames=FIELDS)
        writer.writeheader()
        writer.writerows(final)

    cells_fixed = sum(changes.values())
    print("Rows in the raw file:        ", len(raw_rows))
    print("Rows with no email or phone: ", no_contact)
    print("Exact duplicate rows:        ", exact_copies)
    print("Same customer saved twice:   ", saved_twice)
    print("Rows in the clean file:      ", len(final))
    print()
    print("Rows each rule changed (out of the %d rows that had an email or a phone):" % len(rows))
    for name, count in changes.items():
        print("  %-12s %d" % (name, count))
    print()
    print("Cells fixed in total:        ", cells_fixed)


if __name__ == "__main__":
    main()
