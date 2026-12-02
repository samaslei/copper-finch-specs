# 04 — Change Rules

**Purpose:** Track lockstep sets whose members must change together.

**Confidence note:** verified against all tracked files on 2026-11-12. No implementation lockstep sets exist yet. The code wins (see 16).

## Inventory

1. No constants, enums, registries, column lists, error codes, mirrored types, routes, or generated artifacts are present.
2. The ecosystem has four names and release prefixes (`WCN`, `BCN`, `ACN`, `SCN`) defined in `copper-finch-specs/Deployment/git-guidelines.md`; update the release guidance and this inventory together if they change.
3. **Compliance disclosures lockstep set:** `copper-finch-web` compliance metadata and policies (`app/data/compliance.ts`, `/privacy`, `/terms`, `/cookies`, `/data-deletion`, and `app/utils/cookieConsent.ts`) must stay lockstep with:
   - Browser storage keys (`localStorage`, `sessionStorage`, `IndexedDB`, cookies) used by `copper-finch-web`.
   - Server-recorded tables, columns, and deletion triggers in `copper-finch-specs/Design/db-schema/` and `copper-finch-api/logic/resources.py`.
   - Third-party processors, hosting providers, and external network dependencies across `copper-finch-web` and `copper-finch-api`.
   - Whenever any of the above change, update the compliance inventory, increment the policy/consent version if storage categories change, update the effective date, and re-run `copper-finch-web` Vitest compliance checks before release.

## Safe change procedure

1. Search all four repositories for the symbol or contract before editing.
2. Identify every producer and consumer.
3. Change the contract and all consumers in one reviewed change.
4. If storage keys, server-recorded fields, deletion behavior, or third parties changed, update the compliance disclosures and policy effective date in `copper-finch-web` in the same review cycle.
5. Run the tests and build commands once they exist; record them here.

Miss → changing an API field, database column, or generated client in only one repository will silently break a consumer. High-risk areas cannot yet be ranked because they do not exist.

