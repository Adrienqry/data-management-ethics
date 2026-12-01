# ShopFast — Data Retention Policy (draft)

**Version:** 0.1 · **Owner:** Head of Data · **DPO review:** Pending · **Review:** Every 12 months

## 1. Purpose and scope

ShopFast keeps personal data for as long as needed for its stated purposes and documented legal obligations, in line with GDPR Article 5(1)(e). The schedule applies to operational databases, analytics, shared exports, processors and backups. An approved erasure request can trigger earlier deletion. Any exception requires a documented reason. [GDPR Article 5](https://eur-lex.europa.eu/eli/reg/2016/679/oj/eng)

## 2. Retention schedule

| Data category | Example tables | Retention period | Starts from | Legal or business reason | Action at the end |
|---|---|---|---|---|---|
| Customer account | `raw.customers`, CRM copies, customer-level analytics | For the active account. Review for closure after 24 months of inactivity. | Last meaningful account activity, such as a login or purchase. | Provide account and purchase services. The inactivity threshold prevents indefinite retention. | Notify the customer before inactivity-based closure. At closure or approved erasure, remove the account from operational systems and related copies. |
| Orders and invoices | `raw.orders`, `raw.order_items`, `raw.payments`, separate Finance archive | Operational records for up to 12 months after closure. Required accounting evidence for 10 years. | Final order closure, including any outstanding return or refund. For accounting evidence, close of the relevant financial year. | Resolve after-sales issues. Accounting records and supporting documents are retained under Article L123-22 of the French Commercial Code. | Archive required accounting evidence with restricted Finance access. Delete operational copies and expire archive items at the applicable deadlines. |
| Support tickets | `raw.support_tickets`, ticket exports | 12 months after closure. | Ticket closure. | Handle follow-up on resolved cases and review recurring service issues. | Delete the ticket text, agent notes and linked exports. Retain anonymous aggregate metrics where useful. |
| Marketing lists | `raw.marketing_campaign_export`, `analytics.v_marketing_audience`, campaign exports | With valid consent during the customer relationship and up to 3 years after it ends. Stop outreach on objection or withdrawal. Keep any necessary suppression record for 3 years. | End of the customer relationship for the 3-year limit. Receipt of an objection or withdrawal for immediate removal from active campaigns. The suppression period starts when the objection or withdrawal is received. | Send opted-in promotional emails and respect contact preferences. | Remove from active audiences and campaign copies. When required to prevent renewed contact, restrict minimal suppression data to that purpose. |
| Analytics aggregates | Anonymous sales and service reports, dbt marts | 36 months for verified anonymous aggregates. Linkable records follow the underlying source schedule. | End of the reporting period for aggregates. Source deadlines for linkable records. | Compare seasonal trends across three reporting years. | Expire old aggregates. Remove linkable records when due and rebuild the affected downstream models and reports. |
| Logs and backups | Security logs, `governance.erasure_log`, database snapshots | 12 months for audit and security logs. 30 days rolling for routine backups. | Time of the logged event or creation of the backup. | Investigate incidents, demonstrate erasure and recover from operational failures. | Expire logs and rotate snapshots. On restore, reapply recorded erasures before returning the restored data to use. |

The schedule uses the statutory accounting period and the CNIL guidance for customer accounts, marketing and security logs. ShopFast’s proposed periods for operational records, support, aggregates and backups are internal policy choices. [Accounting retention](https://entreprendre.service-public.gouv.fr/vosdroits/F10029), [CNIL commercial activities reference](https://www.cnil.fr/sites/default/files/atoms/files/referentiel_traitements-donnees-caractere-personnel_gestion-activites-commerciales.pdf#page=11), [CNIL guidance on opt-outs and commercial retention](https://www.cnil.fr/fr/questions-reponses-sur-les-referentiels-relatifs-la-gestion-des-activites-commerciales-et-des), [CNIL guidance on logging](https://www.cnil.fr/fr/securite-tracer-les-operations)

## 3. Legal hold

A legal hold suspends scheduled deletion or anonymisation for a defined set of records when preservation is necessary for a documented dispute, a statutory audit or a binding request from a competent authority. Legal Counsel authorises and releases the hold in writing on behalf of ShopFast after consulting the DPO. The DPO reviews the necessity, scope and privacy impact. [GDPR Article 17(3)(b) and (e)](https://eur-lex.europa.eu/eli/reg/2016/679/oj/eng)

1. **Record the decision.** Enter the case reference, legal basis, systems and records covered, start date, approving role, next review date and release criteria in the restricted legal hold register. Keep detailed record identifiers in that register.
2. **Apply the hold.** The Data Custodian excludes the approved records from scheduled purges and limits access to staff who need them for the documented purpose. The ordinary retention schedule continues to apply to records outside the hold. Refer any erasure request affecting held records to Legal Counsel for a documented decision.
3. **Review and release.** Legal Counsel reviews the hold at least every 90 days and whenever the legal basis changes. Record any extension or release with its reason and date. The Data Custodian removes the hold and processes overdue records under the original retention deadlines. The Data Steward verifies and records the result.

## 4. Roles (RACI)

**R** performs the work. **A** owns the outcome and approves the decision. **C** is consulted. **I** is informed.

| Activity | Head of Data | Data Owner | Data Steward | Data Custodian | Legal Counsel | DPO |
|---|---|---|---|---|---|---|
| Define the retention period and start event for each category | I | A | R | C | C | C |
| Review and approve the policy and its changes | A | R | C | C | C | C |
| Authorise, review or release a legal hold | I | I | C | I | A/R | C |
| Schedule and run deletion, anonymisation or archiving | I | A | C | R | I | I |
| Verify results and review the evidence | A | C | R | C | I | C |

The Data Owner documents the business need for their data category. The Head of Data approves the schedule after reviewing the DPO's advice and verifies that the owner has assigned a custodian.

## 5. Evidence

- **Record each run.** The custodian records a random run ID, timestamp, table or system, applicable policy version, action, counts eligible and held, counts deleted, anonymised or archived, and the final status. Use sanitised failure codes for unresolved records.
- **Verify the result.** The steward reconciles the recorded counts with the affected stores, checks that expired records are gone and that held records remain protected, and records the verification outcome. Any mismatch is assigned to the Data Owner for correction.
- **Control access.** Limit the purge log to aggregate counts and execution metadata. Keep record identifiers needed to reapply an erasure in the restricted request register. Retain the identifiers needed for restore only until the last relevant backup expires.
- **Demonstrate the procedure.** The trial erasure in CTP4 used `governance.erasure_log` for the run ID, action, table, row count and timestamp. The erasure runbook records the independent verification.
