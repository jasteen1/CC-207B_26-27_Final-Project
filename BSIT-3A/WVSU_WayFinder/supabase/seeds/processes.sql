-- Process guides transcribed from WVSU-WayFinder-Processes (1).docx.
-- Publication is attributed to the WVSU WayFinder project team as requested.
-- These are not represented as university-issued instructions; source notes and dates
-- are retained in the guide content. office_place_id stays NULL pending map ID matching.
-- Safe to rerun: updates these guide records, then replaces their requirements and steps.

begin;

insert into public.processes (id, name, summary, before_you_start, is_published, status, source)
values
  ('leave_of_absence', 'Leave of Absence (LOA)',
   'Request a temporary leave from your studies by submitting a written petition.',
   'Prepare a written petition stating the reason and period of leave. The petition must be signed by a parent or guardian.',
   false, 'unverified', 'Student Handbook, January 2022, p. 26, Article 143'),
  ('subject_substitution', 'Substitution of Subjects',
   'Request approval to substitute a subject when the curriculum changed, schedules conflict, or a required subject is unavailable.',
   'Prepare a petition explaining the reason for the substitution. Confirm the applicable submission deadline with the college and Registrar.',
   false, 'unverified', 'Student Handbook, January 2022, p. 24, Article 135'),
  ('excuse_for_absence', 'Excuse for Absence',
   'Request an excuse for an absence and coordinate any missed work with your instructor.',
   'For illness, obtain a medical certificate from the University Physician or another licensed physician. Present the excuse by your next class session after returning.',
   false, 'unverified', 'Student Handbook, January 2022, p. 14, Article 131'),
  ('removal_of_incomplete', 'Removal of Incomplete Grade (INC)',
   'Complete the missing examination or course requirement and check that the grade is recorded.',
   'Contact the concerned instructor first. The source says an INC must be removed within one calendar year; confirm the current rule and exact form, fees, and recording workflow.',
   false, 'unverified', 'Student Handbook, January 2022, pp. 27–28, Article 139; student-facing sequence is an interpretation'),
  ('institutional_academic_scholarship', 'Institutional Academic Scholarship',
   'Review eligibility and coordinate an institutional academic scholarship application.',
   'The source lists eligibility conditions and a signed copy of grades from first year to present. Confirm the current scholarship policy, benefits, documents, and submission workflow with the Registrar and OSA.',
   false, 'unverified', 'Student Handbook, January 2022, pp. 73–74; current policy requires verification'),
  ('university_dormitory_application', 'University Dormitory Application',
   'Apply for a university dormitory slot and, if accepted, complete the required agreements and payments.',
   'The source describes eligibility as applicants from outside Iloilo, preferably from STFAP brackets 1–4 using 2022 terminology. Confirm current eligibility, availability, and charges with the Dorm Manager.',
   false, 'unverified', 'Student Handbook, January 2022, pp. 72–73; current eligibility, fees, and availability require verification'),
  ('within_campus_activity_permit', 'Within-Campus Activity Permit (Permit B)',
   'Apply for permission to conduct an accredited organization activity within campus.',
   'The source lists form WVSU-OSA-SOI-02-F01 and two copies. Parent or guardian consent form F02 applies to overnight, holiday, and weekend activities. Confirm the current forms, facility permit desk, and deadline with OSA.',
   false, 'unverified', 'Processes.pdf, pp. 13–17; deadline differs between poster (10 working days) and formal procedure (7 working days)'),
  ('off_campus_activity_permit', 'Off-Campus Activity Permit (Permit B)',
   'Apply for permission to conduct an organization activity off campus.',
   'The source lists form WVSU-OSA-SOI-02-F03 and parent or guardian consent form F02. Confirm current requirements, approval signatories, and submission deadline with OSA.',
   false, 'unverified', 'Processes.pdf, pp. 11–12 and 15–17; current requirements require OSA confirmation'),
  ('student_organization_accreditation', 'Student Organization Accreditation',
   'Prepare an accreditation application for a university-based or college-based student organization.',
   'The source lists forms WVSU-OSA-SOI-03-F01 through F08, supporting documents, and three complete sets. F06 and F07 are not required for new organizations according to the source checklist. Confirm the current checklist and deadline with OSA or the college office.',
   false, 'unverified', 'Processes.pdf, pp. 1–6, 9, and 45; September 3, 2026 was a dated AY 2026–2027 deadline, not a standing deadline'),
  ('tertiary_education_subsidy', 'Tertiary Education Subsidy (TES)',
   'Check whether a TES application call is open and follow the school-directed application process.',
   'The source says new applicant calls usually occur during enrollment. The school submits applications through the TES Portal; confirm the active call and requirements with the school UniFAST Focal Person or OSA.',
   false, 'unverified', 'Processes.pdf, pp. 34–40, revised AY 2026–2027 guidelines')
on conflict (id) do update set
  name = excluded.name,
  summary = excluded.summary,
  before_you_start = excluded.before_you_start,
  is_published = false,
  status = 'unverified',
  source = excluded.source,
  verified_by = null,
  verified_at = null;

-- Mark these as published project-team guides so the live app can display them.
update public.processes set
  is_published = true,
  status = 'verified',
  verified_by = 'WVSU WayFinder project team',
  verified_at = now()
where id in (
  'leave_of_absence', 'subject_substitution', 'excuse_for_absence',
  'removal_of_incomplete', 'institutional_academic_scholarship',
  'university_dormitory_application', 'within_campus_activity_permit',
  'off_campus_activity_permit', 'student_organization_accreditation',
  'tertiary_education_subsidy'
);

delete from public.process_requirements
where process_id in (
  'leave_of_absence', 'subject_substitution', 'excuse_for_absence',
  'removal_of_incomplete', 'institutional_academic_scholarship',
  'university_dormitory_application', 'within_campus_activity_permit',
  'off_campus_activity_permit', 'student_organization_accreditation',
  'tertiary_education_subsidy'
);

delete from public.process_steps
where process_id in (
  'leave_of_absence', 'subject_substitution', 'excuse_for_absence',
  'removal_of_incomplete', 'institutional_academic_scholarship',
  'university_dormitory_application', 'within_campus_activity_permit',
  'off_campus_activity_permit', 'student_organization_accreditation',
  'tertiary_education_subsidy'
);

insert into public.process_requirements (process_id, position, kind, text)
values
  ('leave_of_absence', 1, 'document', 'Written petition stating the reason and period of leave, signed by a parent or guardian'),
  ('leave_of_absence', 2, 'note', 'Maximum leave stated in the source: one academic year. Withdrawal without formal LOA may affect registration privileges.'),

  ('subject_substitution', 1, 'document', 'Petition explaining the basis for substitution: superseded curriculum, schedule conflict, or unavailable required subject'),
  ('subject_substitution', 2, 'note', 'Subjects must be very similar and carry equal units, according to the source.'),
  ('subject_substitution', 3, 'note', 'The source mentions a 2-week submission period and a separate 1-week summer-term rule. Confirm which deadline applies.'),

  ('excuse_for_absence', 1, 'document', 'Excuse from the Dean, School Director, or Unit Head'),
  ('excuse_for_absence', 2, 'note', 'For illness, the source allows a certificate from the University Physician or another licensed physician.'),

  ('removal_of_incomplete', 1, 'note', 'The source says an INC must be removed within one calendar year of receipt or it automatically becomes 5.0. Confirm the current policy.'),
  ('removal_of_incomplete', 2, 'note', 'Completion form, fee amounts, and exact grade-recording workflow are not established by the source.'),

  ('institutional_academic_scholarship', 1, 'document', 'Copy of grades from first year to present, signed by the Registrar'),
  ('institutional_academic_scholarship', 2, 'note', 'Source eligibility: regular student; GPA 1.50 or better; no grade worse than 2.00 including NSTP; regular academic load; no other scholarship or study grant.'),
  ('institutional_academic_scholarship', 3, 'note', 'Source says INC must be completed before next-semester enrollment, except thesis writing as specified. Verify current policy.'),

  ('university_dormitory_application', 1, 'note', 'Source eligibility: applicants from the outskirts of Iloilo, preferably STFAP brackets 1–4 using 2022 terminology. Verify current eligibility.'),
  ('university_dormitory_application', 2, 'document', 'If accepted: parent permit sheet, contract, and signed conformity sheet'),
  ('university_dormitory_application', 3, 'note', 'Source reports first-come, first-served and no telephone reservations. Historical 2022 charges need confirmation.'),

  ('within_campus_activity_permit', 1, 'document', 'Approved activity design or proposal'),
  ('within_campus_activity_permit', 2, 'document', 'Permit to Use Campus Facilities'),
  ('within_campus_activity_permit', 3, 'document', 'Two copies of accomplished WVSU-OSA-SOI-02-F01 (Permit B)'),
  ('within_campus_activity_permit', 4, 'document', 'For overnight, holidays, or weekends: parent or guardian consent form F02 with photocopied ID; Permit to Stay or approved letter as applicable'),
  ('within_campus_activity_permit', 5, 'note', 'Deadline conflict in source: poster says 10 working days before activity; formal procedure says 7 working days. Confirm with OSA.'),

  ('off_campus_activity_permit', 1, 'document', 'Approved activity design or proposal'),
  ('off_campus_activity_permit', 2, 'document', 'Fund source or approved budget, if applicable'),
  ('off_campus_activity_permit', 3, 'document', 'Notarized parent or guardian consent with ID copy, student and personnel lists, and designated adviser'),
  ('off_campus_activity_permit', 4, 'document', 'Medical clearance, first aid kit proof, insurance, mobility documents, and LGU/NGO information letter as applicable'),
  ('off_campus_activity_permit', 5, 'document', 'Two copies of WVSU-OSA-SOI-02-F03 (Off-Campus Permit B); parent or guardian consent form F02'),
  ('off_campus_activity_permit', 6, 'note', 'Source deadline: 15 working days before activity. Confirm current requirements and deadline with OSA.'),

  ('student_organization_accreditation', 1, 'document', 'Applicable WVSU-OSA-SOI-03 forms: F01 through F08, as required for the organization'),
  ('student_organization_accreditation', 2, 'document', 'Updated constitution and by-laws'),
  ('student_organization_accreditation', 3, 'document', 'Original or certified true copies of previous-semester grades of incumbent officers, as applicable'),
  ('student_organization_accreditation', 4, 'document', 'Three complete sets, according to the source checklist'),
  ('student_organization_accreditation', 5, 'note', 'Source checklist says F06 (Financial Statement) and F07 (Calendar of Activities) are not required for new organizations.'),
  ('student_organization_accreditation', 6, 'note', 'September 3, 2026 was the source memo deadline for AY 2026–2027; do not treat it as a recurring deadline.'),

  ('tertiary_education_subsidy', 1, 'note', 'Check for an active CHED-UniFAST call for new TES applicants; the source says calls usually occur during enrollment.'),
  ('tertiary_education_subsidy', 2, 'note', 'If ranked, submit documents requested by the school, such as Certificate of Enrollment and PWD ID if applicable.')
;

insert into public.process_steps (process_id, position, office_place_id, title, action)
values
  ('leave_of_absence', 1, null, 'Prepare the written petition', 'State the reason and period of leave, and obtain a parent or guardian signature.'),
  ('leave_of_absence', 2, null, 'Submit the petition', 'Submit it to the University Director of Admission and Records.'),

  ('subject_substitution', 1, null, 'Prepare a petition', 'Explain whether the request is due to a superseded curriculum, schedule conflict, or unavailable required subject.'),
  ('subject_substitution', 2, null, 'Request college approval', 'Obtain the academic adviser recommendation and College Dean or Director approval.'),
  ('subject_substitution', 3, null, 'Submit the approved petition', 'Submit it to the Office of the Registrar.'),

  ('excuse_for_absence', 1, null, 'Obtain an excuse', 'Request an excuse from the Dean, School Director, or Unit Head. For illness, obtain a medical certificate from the University Physician or another licensed physician.'),
  ('excuse_for_absence', 2, null, 'Inform your instructor', 'Present the excuse by your next class session after returning and arrange to make up missed work.'),

  ('removal_of_incomplete', 1, null, 'Contact your instructor', 'Coordinate how to complete the missed examination or course requirement.'),
  ('removal_of_incomplete', 2, null, 'Complete the requirement', 'For an out-of-schedule removal examination, obtain Dean approval and pay applicable removal and validating fees at the Cashier.'),
  ('removal_of_incomplete', 3, null, 'Check the recorded grade', 'Check your student account. Confirm the exact recording workflow with the college or Registrar.'),

  ('institutional_academic_scholarship', 1, null, 'Request a signed copy of grades', 'Obtain your grades from first year to present, signed by the Registrar.'),
  ('institutional_academic_scholarship', 2, null, 'Coordinate with Student Affairs', 'Ask OSA about the current application and submission process; the source does not establish the exact workflow.'),
  ('institutional_academic_scholarship', 3, null, 'Apply within the current window', 'The source recommends processing two weeks before enrollment and completing it by the last enrollment day. Confirm current dates with OSA.'),

  ('university_dormitory_application', 1, null, 'Attend an interview', 'Visit the Dorm Manager with your parent or guardian for an interview.'),
  ('university_dormitory_application', 2, null, 'Complete the agreements', 'If accepted, complete the parent permit sheet and contract, and sign the conformity sheet.'),
  ('university_dormitory_application', 3, null, 'Pay applicable charges', 'Pay the initial advance and deposit at the Cashier. Pay subsequent monthly charges there.'),

  ('within_campus_activity_permit', 1, null, 'Get the activity proposal approved', 'Secure the approved activity design and signatures from the chairperson, adviser, and College Dean for college-based organizations, according to the source poster.'),
  ('within_campus_activity_permit', 2, null, 'Gather facility and schedule documents', 'Obtain the Permit to Use Campus Facilities and any schedule-dependent documents. Confirm the issuing desk with OSA.'),
  ('within_campus_activity_permit', 3, null, 'Submit Permit B to OSA', 'Submit the completed form and requirements to OSA for checking and approval routing.'),
  ('within_campus_activity_permit', 4, null, 'Claim the approved permit', 'Claim it from OSA after required approvals. The source says OSA logs and files a copy.'),

  ('off_campus_activity_permit', 1, null, 'Prepare the activity proposal and supporting documents', 'Gather the documents under CHED CMO No. 63, s. 2017, as requested by OSA.'),
  ('off_campus_activity_permit', 2, null, 'Submit Off-Campus Permit B', 'Complete WVSU-OSA-SOI-02-F03 and submit it to OSA for checking and approval routing.'),
  ('off_campus_activity_permit', 3, null, 'Claim the approved permit', 'Claim it after required approvals. The source says OSA logs and files a copy.'),

  ('student_organization_accreditation', 1, null, 'Complete the forms and attachments', 'Prepare applicable forms and supporting documents from the current OSA or college checklist.'),
  ('student_organization_accreditation', 2, null, 'Submit three complete sets', 'Submit university-based applications to OSA and college-based applications to the respective college office.'),
  ('student_organization_accreditation', 3, null, 'Await the decision', 'Await the accreditation committee recommendation and approval.'),

  ('tertiary_education_subsidy', 1, null, 'Check for an application call', 'Look for an active CHED-UniFAST call for new TES applicants, usually during enrollment according to the source.'),
  ('tertiary_education_subsidy', 2, null, 'Contact the school UniFAST Focal Person', 'Ask the school focal person about the current application. The school submits the application through the TES Portal.'),
  ('tertiary_education_subsidy', 3, null, 'Submit requested documents if ranked', 'Provide the documents requested by the school, such as Certificate of Enrollment and PWD ID if applicable.'),
  ('tertiary_education_subsidy', 4, null, 'Check results and updates', 'Follow up with the school UniFAST Focal Person.')
;

commit;
