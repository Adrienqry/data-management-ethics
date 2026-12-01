"""CTP 4 - Exercise 3 STARTER: pseudonymisation is not anonymisation.
Part A: an UNSALTED hash of an email can be reversed by anyone who has a list of emails.
Part B: k-anonymity of a 'harmless' export (postal code + birth year + tier).
"""
import hashlib, hmac
import secrets
import pandas as pd

c = pd.read_csv("../../datagov/shopfast-kit/data/customers.csv", dtype=str).drop_duplicates()
c["email"] = c["email"].str.strip().str.lower()
c = c[c["email"].notna()]

# ---------- Part A ----------
c["email_sha256"] = c["email"].map(lambda e: hashlib.sha256(e.encode()).hexdigest())          # what a junior engineer ships
# TODO A1: create c["email_hmac"] with hmac.new(SECRET, email, hashlib.sha256) - SECRET is a key kept outside Git
SECRET = secrets.token_bytes(32)
c["email_hmac"] = c["email"].map(
    lambda email: hmac.new(
        SECRET, email.encode("utf-8"), hashlib.sha256
    ).hexdigest()
)

leaked = pd.read_csv("../../datagov/shopfast-kit/data/marketing_campaign_export.csv", dtype=str)  # attacker has a list of emails
lookup = {hashlib.sha256(e.strip().lower().encode()).hexdigest(): e for e in leaked["email"].dropna()}
reid_plain = c["email_sha256"].map(lookup).notna().sum()
print(f"Part A - re-identified with a list of {len(lookup)} emails: plain SHA-256 = {reid_plain}")
# TODO A2: try the same attack on email_hmac. How many people can the attacker re-identify now? Why?
reid_hmac = c["email_hmac"].map(lookup).notna().sum()
print(f"Part A - re-identified without the HMAC key: HMAC-SHA-256 = {reid_hmac}")

# ---------- Part B ----------
import re
c["birth_year"] = c["birth_date"].map(lambda v: int(re.search(r"(\d{4})", str(v)).group(1)) if re.search(r"(\d{4})", str(v)) else None)
qi = ["postal_code", "birth_year", "loyalty_tier"]          # quasi-identifiers of a 'harmless' export
k = c.groupby(qi)["customer_id"].transform("count")       # k = size of the group each row belongs to
print(f"Part B - {int((k == 1).sum())} of {len(c)} rows are unique (k=1) on {qi}")
# TODO B1: generalise - postal code -> 2-digit department, birth year -> decade. Recompute k. Enough?
c["postal_prefix"] = c["postal_code"].str[:2]
c["birth_decade"] = (c["birth_year"] // 10) * 10

qi_generalized = ["postal_prefix", "birth_decade", "loyalty_tier"]
k_generalized = c.groupby(qi_generalized, dropna=False)["customer_id"].transform("size")

unique = int(k_generalized.eq(1).sum())
below_five = int(k_generalized.lt(5).sum())
print(f"Part B1 - unique rows (k=1): {unique}/{len(c)} ({unique / len(c):.1%})")
print(f"Part B1 - rows with k<5: {below_five}/{len(c)} ({below_five / len(c):.1%})")

# TODO B2: generalise more (country instead of department) until k >= 5 for most rows
country_codes = {
    "FR": "FR", "FRA": "FR", "FRANCE": "FR",
    "DE": "DE", "DEU": "DE", "ALLEMAGNE": "DE", "GERMANY": "DE",
    "ES": "ES", "ESPAGNE": "ES", "SPAIN": "ES",
    "BE": "BE", "BEL": "BE", "BELGIQUE": "BE", "BELGIUM": "BE",
}
c["country_code"] = c["country"].str.strip().str.upper().map(country_codes)

qi_country = ["country_code", "birth_decade", "loyalty_tier"]
k_country = c.groupby(qi_country, dropna=False)["customer_id"].transform("size")

below_five_country = int(k_country.lt(5).sum())
print(f"Part B2 - rows with k<5: {below_five_country}/{len(c)}")

# TODO B3: suppress (remove) the remaining rows with k < 5. How many rows did you lose? Is the export still useful?
export = c.loc[k_country.ge(5), qi_country].copy()
removed = len(c) - len(export)
min_k = export.groupby(qi_country, dropna=False).size().min()

print(f"Part B3 - suppressed: {removed}/{len(c)} ({removed / len(c):.1%})")
print(f"Part B3 - kept: {len(export)} rows; minimum k = {min_k}")