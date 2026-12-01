# Erasure runbook — request DSAR-2026-014 (Camille Rousseau)

**Response deadline:** 4 January 2027 under GDPR Art. 12(3). The request was received on 1 December 2026 and the one-month date falls on a French public holiday.

**Owner of the decision:** CRM Manager  
**DPO review:** 1 December 2026 (course simulation)  
**Executed by (custodian):** Data Engineer using the local shopfast_admin account  
**Steward:** Data Steward

## 1. Identify the person (all accounts!)
| System / table | How we searched | IDs found |
|---|---|---|
| raw.customers | Matched normalized email to the known account and confirmed the phone number, address, and birth date. | 10423 and 11233 |

## 2. Inventory of her data (use lineage from CTP 3 + your inventory from the CM 2 lab)
| Where | What | Action | Legal reason if kept | Rows |
|---|---|---|---|---:|
| raw.customers | Both customer accounts | DELETE | — | 2 |
| raw.orders | Operational order history | DELETE | — | 9 |
| raw.order_items | Items linked through order ID | DELETE | — | 15 |
| raw.payments | Operational payment records linked through order ID | DELETE | — | 9 |
| raw.support_tickets | Support messages and agent notes | DELETE | — | 2 |
| raw.marketing_campaign_export | Marketing entry located by customer ID or email | DELETE | — | 1 |
| analytics.customers and analytics.orders | Derived customer and order records that feed the access views | DELETE | — | 2 customers, 9 orders |
| dbt DuckDB | Customer and order marts fed by staging views | DELETE affected records and refresh derived data | — | 2 dimension rows, 9 fact rows |
| CSV, OpenRefine, and GitHub copies | Customer exports, redacted tickets, and Presidio findings | DELETE affected records or regenerate copies. Verify each location | — | 2 per customer CSV, 2 tickets, 6 findings |
| Accounting archive, if applicable | Invoices and required accounting evidence | KEEP with Finance-only access for 10 years | French Commercial Code L123-22 and GDPR Art. 17(3)(b) | To verify |
| Backups, if present | Historical snapshots | KEEP until scheduled expiry. Reapply erasure on any restore | — | To verify |

## 3. Execution (SQL file name, date, who)

The custodian ran erase_10423.sql as shopfast_admin on 1 December 2026 at 10:32 CET. PostgreSQL committed 49 deletions across eight tables in the local training database.

Audit run ID: 32de2a99-309f-44b7-9e18-f98dc7b783c7. The log records the tables, operations, row counts, and time.

## 4. Verification (queries proving nothing is left, Presidio re-scan)

A new read-only PostgreSQL session returned zero matching records in all eight tables. Checks used the two account IDs, nine original order IDs, two original ticket IDs, and the normalized email where applicable. The audit log contained eight entries for 49 deletions.

Presidio scanned all 420 remaining support tickets. It found zero results matching the known identifiers. A text search also found zero tickets with a known identifier or order reference.

The DuckDB database, CSV files, OpenRefine projects, and GitHub copy still require follow-up. Accounting archives and backups are pending verification.

## 5. Answer to the customer (5 lines: what was deleted, what is kept and why, until when)

> Hello Camille, we removed both ShopFast accounts and the related orders, payment records and support tickets from our operational database.  
> We removed your entry from the marketing list in that database and recorded your request to stop promotional emails.  
> We will check exported copies, other mailing systems and backups to confirm where further action is needed.  
> Any legally required accounting documents are kept with restricted access for ten years from the close of the relevant financial year.  
> We will tell you which accounting documents, if any, we hold and when their retention periods end.
