# Android - Quality-in-Use Evaluation Form

**Product:** Akadi: Student Hub for Android (`ACN`)  
**Model:** ISO/IEC 25019:2023 Quality-in-Use  
**Build under evaluation:** Record the exact Android release tag and commit. Latest documented Android tag as of 2026-12-19: `ACN.01.0.008` (`18d7c2b`). Confirm the installed build matches before evaluation.

This version is specialized for actual student use of the Akadi Android app and structured for direct conversion to Google Forms. Treat each `Q` item as one form question. Use the stated response type and options. Rate only a task you attempted in the identified build; select N/A when it was not observed or does not apply.

## Form Description

Answer based on your actual use of Akadi: Student Hub for Android in the stated task and context. The app helps students organize academic work and estimate grades; it does not replace official university results. Responses are confidential and used only for the approved evaluation. Do not record passwords, payment details, private keys, authentication tokens, precise personal locations, or unnecessary personal information.

## Standard Rating Question

Use this option set for every quality-in-use rating question:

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

**Q04 - Task or scenario performed**  
Response type: Paragraph; Required: Yes  
Prompt: Describe the goal attempted, such as setting up a term, entering grades, checking GWA or a target, adding upcoming work, using a focus session, or reviewing sync.

**Q05 - Device or operating environment**  
Response type: Short answer; Required: Yes  
Prompt: Record Android version and device model, plus guest/signed-in and online/offline state as relevant.

## Section 2: Respondent Profile

**Q06 - Respondent name**  
Response type: Short answer; Required: No

**Q07 - Respondent group**  
Response type: Multiple choice; Required: Yes  
Options: Student; QA tester; Developer; Support or operations; Other

**Q08 - Prior experience with academic organizer or grade calculator apps**  
Response type: Multiple choice; Required: Yes  
Options: None; Limited; Moderate; Extensive

## Section 3: Effectiveness

Description: Users achieve academic planning and organization goals accurately and completely.

**Q09 - Did you achieve the goal you intended in the Android app?**  
Response type: Multiple choice; Required: Yes; Options: Use the Standard Rating Question option set.

**Q10 - Were the subject grade, GWA, target-grade, schedule, or task results accurate and complete for your inputs and goal?**  
Response type: Multiple choice; Required: Yes; Options: Use the Standard Rating Question option set.

**Q11 - Could you complete the workflow without an error preventing the intended outcome?**  
Response type: Multiple choice; Required: Yes; Options: Use the Standard Rating Question option set.

## Section 4: Efficiency

Description: Users complete student workflows with an appropriate amount of time, steps, effort, and device resources.

**Q12 - Could you complete your Android task in a reasonable amount of time?**  
Response type: Multiple choice; Required: Yes; Options: Use the Standard Rating Question option set.

**Q13 - Could you find the required academic record, planner, calendar, or focus control with minimal unnecessary steps?**  
Response type: Multiple choice; Required: Yes; Options: Use the Standard Rating Question option set.

**Q14 - Did the app avoid excessive battery, storage, memory, or network use during your task?**  
Response type: Multiple choice; Required: Yes; Options: Use the Standard Rating Question option set.

## Section 5: Satisfaction

Description: The app fulfills student needs and supports trust, comfort, and acceptance.

**Q15 - Was the Android app useful for your academic planning or study task?**  
Response type: Multiple choice; Required: Yes; Options: Use the Standard Rating Question option set.

**Q16 - Did you trust the displayed grade estimates, calculation basis, data handling, and sync behavior you observed?**  
Response type: Multiple choice; Required: Yes; Options: Use the Standard Rating Question option set.

**Q17 - Was the Android interaction and presentation pleasant enough for continued use?**  
Response type: Multiple choice; Required: Yes; Options: Use the Standard Rating Question option set.

**Q18 - Did you feel comfortable and confident managing your academic records in the app?**  
Response type: Multiple choice; Required: Yes; Options: Use the Standard Rating Question option set.

## Section 6: Freedom from Risk

Description: The app avoids or mitigates unacceptable risks to people, information, assets, and student operations.

**Q19 - Did the app operate without crashes, corrupted entries, lost records, or harmful side effects?**  
Response type: Multiple choice; Required: Yes; Options: Use the Standard Rating Question option set.

**Q20 - Did the app protect your information and account boundaries during the task, including any guest/account transition you attempted?**  
Response type: Multiple choice; Required: Yes; Options: Use the Standard Rating Question option set.

**Q21 - Could you use the app safely in your study context, including while tracking a focus session or reviewing academic information?**  
Response type: Multiple choice; Required: Yes; Options: Use the Standard Rating Question option set.

**Q22 - Did the app avoid unacceptable operational, privacy, or security risks during your task?**  
Response type: Multiple choice; Required: Yes; Options: Use the Standard Rating Question option set.

## Section 7: Comments and Summary

**Q23 - Most successful Android outcome**  
Response type: Paragraph; Required: No

**Q24 - Most difficult Android step**  
Response type: Paragraph; Required: No

**Q25 - Most important improvement to the student workflow**  
Response type: Paragraph; Required: No

**Q26 - Observed calculation, record-loss, sync, privacy, or stability risks**  
Response type: Paragraph; Required: No

**Q27 - Additional comments**  
Response type: Paragraph; Required: No

## Android Specialization Notes

- Use one task scenario per response where practical. Student scenarios include creating a term and subjects, entering or revising grades, checking subject standing or GWA, using the target planner, managing deadlines or exams, running a Pomodoro/stopwatch session, and using guest or signed-in sync.
- Android release notes identify `ACN.01.0.008` (`18d7c2b`) as the latest documented tag on 2026-12-19. Record the actual installed tag/commit and device; the tag itself does not establish test evidence.
- The Android implementation repository and installed build are not present in this specs repository. Device compatibility, observed results, privacy protections, accessibility, and quality-in-use outcomes cannot be verified from specifications alone. Use N/A for unobserved behavior and describe evidence gaps in Q26/Q27.
- No product feature questions were removed or added; the original Q01-Q27 IDs, section order, response types, required settings, and rating options are preserved. Wording was specialized for Android student tasks.
