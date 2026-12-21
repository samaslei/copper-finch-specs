# Legal and privacy: what Akadi needs before release

Status: **draft for team review, not legal advice.** A lawyer, or at least the team's adviser, should review
`privacy-policy.md` and `terms-of-use.md` before the app is published. Sources were checked on 2026-12-11 and
are listed at the end; NPC rules change, so recheck them at release.

## What Akadi processes

| Data | Guest | Signed in | Where it goes |
| --- | --- | --- | --- |
| Terms, subjects, units, grades, INC and dropped status | Phone only | Phone and Supabase database | Supabase (processor) |
| Tasks, deadlines, exams, quizzes | Phone only | Phone and Supabase | Supabase |
| Focus sessions | Phone only | Phone and Supabase | Supabase |
| Email address | — | Supabase Auth, to send sign-in codes | Supabase |
| Consent record (versions, time, age confirmation) | — | Supabase Auth user metadata | Supabase |
| Feedback and bug reports, optional reply email | Not possible yet | Supabase | Supabase |
| IP address and device details in request logs | — | Kept by Supabase and Vercel as part of hosting | Supabase, Vercel |

No ads, analytics, tracking, location, contacts, camera or other device permissions. Android backup is off
(`allowBackup="false"`), so guest records never leave the phone.

## Obligations and how Akadi meets them

| # | Requirement | Source | Status |
| --- | --- | --- | --- |
| 1 | **Grades are likely sensitive personal information.** RA 10173 §3(l) lists "education". Processing it needs consent that is specific to the purpose, given before processing. | RA 10173 §3(l), §13 | App: separate, unticked consent for backing up academic records before an account is made. |
| 2 | **Consent must be freely given, specific, informed, and recorded** (written, electronic or recorded means). Agreeing to a policy alone is not enough. | RA 10173 §3(b); NPC Circular 2023-04 | App: three separate unticked checkboxes; the consent version, time and age answer are stored with the account. |
| 3 | **Layered privacy notice before processing**, with a short notice that links to the full one. | NPC Circular 2023-04 | App: short notice on the sign-in sheet linking to the full Privacy Policy, which is also in Profile. |
| 4 | **No deceptive design** (pressure, hidden refusal, confusing wording). | NPC Advisory 2023-01 | App: "Not now" is always shown beside account creation; the app works fully without an account; nothing is pre-ticked. |
| 5 | **Minors (under 18) can't consent alone.** Parents or guardians must be involved; child-friendly transparency applies. | NPC Advisory 2024-03 | App: an age checkbox: 18 or older, or a parent or guardian agreed. **Team decision:** whether that is enough, or whether under-18s should stay guests. |
| 6 | **Data subject rights:** be informed, access, object, erasure, correction, portability, complaint to the NPC. | RA 10173 §16–18 | Correction and erasure in app (edit any record, Delete account). **Gap:** access and portability (export) — handle by email request for now; an export feature would close it. |
| 7 | **Name a Data Protection Officer** and publish a contact. | RA 10173 §21; IRR | **Team action:** pick the DPO and a contact email for the policy. |
| 8 | **NPC registration** is mandatory for processing sensitive personal information of 1,000 or more people; otherwise file a sworn declaration of exemption. | NPC Circular 2022-04 | **Team action:** under 1,000 at launch, file the exemption; register before reaching 1,000 accounts. |
| 9 | **Processors need written agreements** (outsourcing / data processing agreements). | IRR Rule X §43–45 | **Team action:** accept Supabase's and Vercel's DPAs on the team's accounts and keep copies. |
| 10 | **Cross-border transfer:** tell students where data is stored; the controller stays accountable. | RA 10173 §21; IRR | **Team action:** record the Supabase project region and Vercel region in the policy. |
| 11 | **Security measures** (organisational, physical, technical). | RA 10173 §20 | HTTPS only, row-level security, encrypted session on device (Android Keystore), no secrets in the repo. Document them in the team's privacy manual. |
| 12 | **Breach notification** to the NPC and affected students within 72 hours. | NPC Circular 16-03 | **Team action:** write a short breach-response procedure (who decides, who notifies). |
| 13 | **Privacy Impact Assessment**, including a child privacy assessment if minors may use it. | NPC Circular 16-01; Advisory 2024-03 | **Team action:** fill the NPC PIA template using the table above. |
| 14 | **Google Play:** privacy policy at a public URL on the listing and inside the app; Data safety form; account deletion in the app and through a web link. | Play User Data policy; account deletion requirements | App: in-app Privacy Policy and Delete account. **Team action:** host both documents and a deletion request page, then fill the Data safety form (no data shared; data encrypted in transit; deletion available). |
| 15 | **Terms of Use** binding by electronic acceptance. | RA 8792 (E-Commerce Act) | App: Terms accepted with a checkbox before an account is made. |

## In the app (Android PR)

- The guide ends on a **Create your account** screen with "Not now" beside it.
- Sign-in shows a short notice and three unticked checkboxes: Terms and Privacy Policy, backing up academic
  records, and the age answer. "Send code" stays off until all three are ticked.
- The consent is sent with the first sign-in code request and saved as Supabase user metadata (`consent`),
  with the document versions and time. **Note:** Supabase only saves this metadata when the account is created;
  a changed policy needs a re-consent flow later.
- Profile → Your data shows the Privacy Policy and Terms, and Delete account.

## Placeholders to fill before release

`[Akadi team legal name]`, `[address]`, `[DPO name]`, `[privacy@ contact]`, `[Supabase region]`,
`[Vercel region]`, `[backup retention days]`, `[school]`.

## Sources

- RA 10173, Data Privacy Act of 2012: https://privacy.gov.ph/data-privacy-act/
- IRR of RA 10173 (as amended): https://privacy.gov.ph/wp-content/uploads/2023/06/IRR_RA-10173-as-amended.pdf
- NPC Circular 2023-04, Guidelines on Consent: https://privacy.gov.ph/wp-content/uploads/2023/11/NPC-Circular-No.-2023-04_Guidelines-on-Consent_07Nov2023.pdf
- NPC Advisory 2023-01, Deceptive Design Patterns: https://digitalpolicyalert.org/event/15578-adopted-national-privacy-commission-advisory-guidelines-on-deceptive-design-patterns-no-2023-01
- NPC Advisory 2024-03, Child-Oriented Transparency (FAQ): https://privacy.gov.ph/wp-content/uploads/2024/12/FAQs-Advisory-on-Guidelines-on-Child-Oriented-Transparency.pdf
- NPC Circular 2022-04, Registration: https://privacy.gov.ph/wp-content/uploads/2023/05/Circular-2022-04.pdf
- NPC Circular 16-03, Personal Data Breach Management: https://privacy.gov.ph/?p=553
- Google Play, account deletion requirements: https://support.google.com/googleplay/android-developer/answer/13327111
- Google Play, User Data policy: https://support.google.com/googleplay/android-developer/answer/10144311
