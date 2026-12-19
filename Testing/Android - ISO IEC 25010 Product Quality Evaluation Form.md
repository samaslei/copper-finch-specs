# Android - Product Quality Evaluation Form

**Product:** Akadi: Student Hub for Android (`ACN`)  
**Model:** ISO/IEC 25010:2023 Product Quality  
**Build under evaluation:** Record the exact Android release tag and commit. Latest documented Android tag as of 2026-12-19: `ACN.01.0.008` (`18d7c2b`). Confirm the installed build matches before evaluation.

This version is specialized for the Akadi Android app and structured for direct conversion to Google Forms. Treat each `Q` item as one form question. Use the stated response type and options. Evaluate only behavior observed in the identified build; use N/A when a feature or condition is unavailable.

## Form Description

Evaluate Akadi: Student Hub for Android using the recorded release and conditions. The app is a student-first academic organizer and calculator, not a university system of record. Grade and GWA results are planning estimates; official university results take precedence. Responses are confidential and used only for the approved evaluation. Do not record passwords, payment details, private keys, authentication tokens, or unnecessary personal information.

## Standard Rating Question

Use this option set for every product-quality rating question:

- 5 - Excellent
- 4 - Very Good
- 3 - Good
- 2 - Needs Improvement
- 1 - Fail
- N/A - Not observed or not applicable

Use **Multiple choice** for rating questions so respondents can select **N/A**. Make rating questions required unless the evaluator intentionally permits skipped items.

## Section 1: Evaluation Record

**Q01 - Project or product name**  
Response type: Short answer; Required: Yes  
Suggested value: Akadi: Student Hub for Android

**Q02 - Android release tag and commit**  
Response type: Short answer; Required: Yes

**Q03 - Evaluation date**  
Response type: Date; Required: Yes

**Q04 - Evaluation conditions**  
Response type: Paragraph; Required: Yes  
Prompt: Record Android version, device model, app build, guest or signed-in state, network condition, account role if applicable, and the workflow tested. Do not include account credentials.

## Section 2: Respondent Profile

**Q05 - Respondent name**  
Response type: Short answer; Required: No

**Q06 - Respondent group**  
Response type: Multiple choice; Required: Yes  
Options: Student; QA tester; Developer; Support or operations; Other

**Q07 - Role or use context**  
Response type: Short answer; Required: Yes  
Prompt: For example, guest student, signed-in student, or technical evaluator.

**Q08 - Experience with academic organizer or grade calculator apps**  
Response type: Multiple choice; Required: Yes  
Options: None; Limited; Moderate; Extensive

## Section 3: Functional Suitability

Description: The Android app provides the intended student workflows under the stated conditions.

**Q09 - Does the app provide the academic workflows you needed, such as terms, subjects, grades, GWA, planning, or upcoming work?**  
Response type: Multiple choice; Required: Yes; Options: Use the Standard Rating Question option set.

**Q10 - Are subject grades, term or cumulative GWA, and target-grade results accurate and complete for the inputs you tested?**  
Response type: Multiple choice; Required: Yes; Options: Use the Standard Rating Question option set.

**Q11 - Does the app help you complete your intended task, such as reviewing standing, planning a target, managing academic work, or tracking a focus session?**  
Response type: Multiple choice; Required: Yes; Options: Use the Standard Rating Question option set.

## Section 4: Performance Efficiency

Description: The Android app performs within acceptable time and device-resource limits.

**Q12 - Does the app open screens, save academic entries, calculate results, and update the dashboard in an acceptable time?**  
Response type: Multiple choice; Required: Yes; Options: Use the Standard Rating Question option set.

**Q13 - Does the app use device resources, including battery, memory, storage, and network, efficiently during the workflows tested?**  
Response type: Multiple choice; Required: Yes; Options: Use the Standard Rating Question option set.

**Q14 - Can the app handle the terms, subjects, grades, and upcoming work you reasonably expect to manage?**  
Response type: Multiple choice; Required: Yes; Options: Use the Standard Rating Question option set.

## Section 5: Compatibility

Description: The app works with supported Android devices and its connected services.

**Q15 - Does the app work correctly on the Android version and device used for this evaluation?**  
Response type: Multiple choice; Required: Yes; Options: Use the Standard Rating Question option set.

**Q16 - When signed in and online, does the app exchange and synchronize supported records, including class schedule where available, without mixing guest data with account data?**  
Response type: Multiple choice; Required: Yes; Options: Use the Standard Rating Question option set.

## Section 6: Usability

Description: Students can learn and operate Android workflows effectively, efficiently, and comfortably.

**Q17 - Is the app's purpose and the distinction between planning estimates and official university results clear?**  
Response type: Multiple choice; Required: Yes; Options: Use the Standard Rating Question option set.

**Q18 - Is it easy to learn how to set up a term, add subjects, and enter grades or upcoming work?**  
Response type: Multiple choice; Required: Yes; Options: Use the Standard Rating Question option set.

**Q19 - Is it easy to navigate and operate the dashboard, academic records, planner, calendar, and focus timer or stopwatch?**  
Response type: Multiple choice; Required: Yes; Options: Use the Standard Rating Question option set.

**Q20 - Does the app help you prevent or correct entry mistakes, missing grading inputs, and task or date errors?**  
Response type: Multiple choice; Required: Yes; Options: Use the Standard Rating Question option set.

**Q21 - Are grade inputs, calculation basis, GWA inclusion or exclusion, and incomplete-data states presented clearly?**  
Response type: Multiple choice; Required: Yes; Options: Use the Standard Rating Question option set.

**Q22 - Can students with different accessibility needs use the Android interface effectively, including readable content and clear labels?**  
Response type: Multiple choice; Required: Yes; Options: Use the Standard Rating Question option set.

## Section 7: Reliability

Description: The app performs consistently and preserves or recovers student records across interruptions.

**Q23 - Does the app work reliably without crashes, incorrect calculations, or lost academic entries?**  
Response type: Multiple choice; Required: Yes; Options: Use the Standard Rating Question option set.

**Q24 - Are core guest workflows available when needed on the device, including under the offline conditions supported by the build?**  
Response type: Multiple choice; Required: Yes; Options: Use the Standard Rating Question option set.

**Q25 - Can the app continue working when the network is unavailable or the sync service is temporarily behind or unavailable?**  
Response type: Multiple choice; Required: Yes; Options: Use the Standard Rating Question option set.

**Q26 - After leaving the app, restarting it, or recovering from an interruption, are records and focus timer or stopwatch values handled correctly?**  
Response type: Multiple choice; Required: Yes; Options: Use the Standard Rating Question option set.

## Section 8: Security

Description: The app protects student information and enforces appropriate account boundaries.

**Q27 - Is student information protected from access by another account or unauthorized user in the scenarios tested?**  
Response type: Multiple choice; Required: Yes; Options: Use the Standard Rating Question option set.

**Q28 - Are student records protected from unintended changes or loss during edits and synchronization?**  
Response type: Multiple choice; Required: Yes; Options: Use the Standard Rating Question option set.

**Q29 - Are security-relevant actions or failures recorded appropriately for authorized support, without exposing unnecessary academic data?**  
Response type: Multiple choice; Required: Yes; Options: Use the Standard Rating Question option set.  
Evaluator note: If logging cannot be observed from an approved test environment, select N/A.

**Q30 - Can authorized evaluators trace relevant account, sync, or data-control outcomes when required?**  
Response type: Multiple choice; Required: Yes; Options: Use the Standard Rating Question option set.  
Evaluator note: If audit evidence is unavailable, select N/A.

**Q31 - Does sign-in and account access behave appropriately, including account-specific access and account/data deletion controls where available?**  
Response type: Multiple choice; Required: Yes; Options: Use the Standard Rating Question option set.

## Section 9: Maintainability

Description: Use this section for technical evaluators with approved access to the Android repository or release evidence.

**Q32 - Can an Android feature or component be changed without unnecessarily affecting unrelated student workflows?**  
Response type: Multiple choice; Required: Yes; Options: Use the Standard Rating Question option set.

**Q33 - Can shared grading rules, acceptance vectors, or suitable Android components be reused consistently?**  
Response type: Multiple choice; Required: Yes; Options: Use the Standard Rating Question option set.

**Q34 - Can evaluators diagnose Android issues and assess the effects of changes using available code, logs, and release evidence?**  
Response type: Multiple choice; Required: Yes; Options: Use the Standard Rating Question option set.

**Q35 - Can the Android app be updated with manageable effort while preserving supported records and behavior?**  
Response type: Multiple choice; Required: Yes; Options: Use the Standard Rating Question option set.

**Q36 - Can the app be tested against approved grading vectors, account boundaries, offline behavior, sync recovery, and user workflows?**  
Response type: Multiple choice; Required: Yes; Options: Use the Standard Rating Question option set.

## Section 10: Portability

Description: The app can be installed, updated, and operated across supported Android environments.

**Q37 - Can the app run on the Android versions and device configurations supported for this release?**  
Response type: Multiple choice; Required: Yes; Options: Use the Standard Rating Question option set.

**Q38 - Is the Android app straightforward to install, update, and uninstall without unexpected loss or exposure of student data?**  
Response type: Multiple choice; Required: Yes; Options: Use the Standard Rating Question option set.

**Q39 - Can users move from guest use to account backup/sync, or replace the app with another supported version, without unreasonable disruption to records?**  
Response type: Multiple choice; Required: Yes; Options: Use the Standard Rating Question option set.

## Section 11: Comments and Summary

**Q40 - Most important strength in the Android app**  
Response type: Paragraph; Required: No

**Q41 - Most important Android workflow or interface improvement**  
Response type: Paragraph; Required: No

**Q42 - Observed calculation, data-loss, sync, privacy, accessibility, or stability risks**  
Response type: Paragraph; Required: No

**Q43 - Additional comments**  
Response type: Paragraph; Required: No

## Android Specialization Notes

- The Android release history identifies `ACN.01.0.008` (`18d7c2b`) as the latest documented tag on 2026-12-19. Confirm the evaluator has that exact build; do not treat the tag as proof of a tested installation.
- Product requirements cover terms, subjects, Philippine grading and GWA, target-grade planning, tasks/deadlines/exams/quizzes, Pomodoro and stopwatch, dashboard, local guest use, sign-in, backup/sync, account deletion, privacy/help, and feedback. Release notes also mention semester progress, a sample-semester guide, class-schedule sync, guest/account separation, and add/edit sheet fixes.
- The Android implementation repository and installed build are not present in this specs repository. Actual Android version/device support, runtime behavior, accessibility conformance, security logging, service behavior, and test results cannot be verified from these specifications. Use N/A when evidence is unavailable and record the evidence needed in Q42/Q43.
- No product feature questions were removed or added; the original Q01-Q43 IDs, section order, response types, required settings, and rating options are preserved. Wording was specialized for Android workflows.
