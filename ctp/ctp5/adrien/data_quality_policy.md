# ShopFast Data Quality Policy

**Version** 0.1 · **Owner** Head of Data · **Approval** Pending Data Council review · **Review** Every 12 months

## 1. Purpose

The cents incident inflated payment amounts a hundredfold and put revenue reports at risk. ShopFast applies explicit quality standards before publishing business-critical data.

## 2. Scope

Year one covers Gold data products used for Finance and Sales reporting and the source interfaces that feed them.

## 3. Principles

- Every Gold data product has a named Owner and Steward.
- Producers document field meanings, units and delivery commitments.
- Gold data meets its quality standards before publication.
- Owners resolve recurring defects at the source.
- Affected consumers approve breaking changes before rollout.

## 4. Standards

| Dimension | Rule per Gold delivery | Threshold |
|---|---|---|
| Completeness | Each required field is populated | At least 99% of rows per field |
| Uniqueness | Each primary key is present and unique | 100% of rows |
| Validity | Values meet format, domain and range rules | At least 99% per rule. Critical contract checks require 100%. |
| Timeliness | Data arrives by the agreed SLA | 100% of deliveries. Payments are due by 06:00 Paris time daily. |

## 5. Roles (RACI)

| Activity | Owner | Steward | Custodian | Data Council |
|---|---|---|---|---|
| Set thresholds | A | R | C | C |
| Document the business rule | C | A/R | C | I |
| Implement and run checks | I | C | A/R | I |
| Fix the source | A | R | I | I |
| Report scores monthly | I | A/R | C | I |

**R** Responsible · **A** Accountable · **C** Consulted · **I** Informed

## 6. Incident handling

- **Critical** — Stop the load, keep the last accepted batch and alert the on-call Custodian and Owner immediately.
- **High** — Quarantine affected rows and notify the Steward by the next business morning.
- **Medium** — Normalize known variants, log the fix and review it with the Steward weekly.
- **Low** — Load and report the issue in the monthly quality review. [CTP2 severity and actions](https://github.com/Adrienqry/data-management-ethics/blob/main/ctp/ctp2/adrien/quality_scorecard.csv)

## 7. Procedures

[Orders expectations](https://github.com/Adrienqry/data-management-ethics/blob/main/ctp/ctp2/adrien/gx_orders.py) · [Payment expectations](https://github.com/Adrienqry/data-management-ethics/blob/main/ctp/ctp2/adrien/gx_payments.py) · [Payments contract](payments.yaml)

## 8. Exceptions and review

The Data Council may grant a documented exception for up to 30 days, with an owner, mitigation and expiry date. The Council reviews this policy annually and after a material incident.
