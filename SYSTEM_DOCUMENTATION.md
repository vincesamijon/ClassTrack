# Instructor Course & Student Manager

## 1. Title

**Instructor Course & Student Manager — System Documentation**

This document describes the Flutter application in `studentrecord/`, which lets instructors manage courses, student profiles, and attendance using Supabase for authentication and data storage.

## 2. Problem Statement

Instructors need a consistent way to organize course rosters, maintain student information, and record class attendance. Paper-based records or disconnected spreadsheets can make information harder to find, update, and review.

This system provides a single authenticated workspace for course and student records, daily attendance, and attendance history. Records are stored in Supabase and are scoped to the signed-in instructor by database row-level security (RLS).

## 3. Objectives

- Allow instructors to create an account, sign in, and sign out.
- Allow instructors to create, view, edit, and delete their courses.
- Store optional course codes and weekly meeting schedules.
- Allow instructors to add, search, sort, view, and edit students in a course.
- Generate student numbers in the database rather than asking users to enter them.
- Record a student's attendance as **Present**, **Late**, **Absent**, or **Not marked** for the current date.
- Support bulk marking of students who are still unmarked and an optional note for that attendance date.
- Show course attendance history and attendance remarks in a student profile.
- Protect course, student, and attendance data so instructors can access only their own records.
- Persist the selected theme color locally on the device.

## 4. Algorithm Design

### 4.1 Architecture

The app is organized into four main layers:

1. **Screens** collect user input and display application state.
2. **Services** perform Supabase Auth and database operations.
3. **Models** convert database rows into typed Dart objects.
4. **Supabase Postgres** stores records and enforces constraints, relationships, and RLS policies.

Authentication is observed through Supabase's auth-state stream. The app displays the sign-in screen when there is no current user and the instructor workspace when a user is signed in.

### 4.2 Main workflows

**Course management**

- Load the signed-in instructor's courses, ordered by name.
- Create or edit a course with a required name, optional code, and optional weekly schedule.
- For each selected schedule day, require valid start and end times and ensure the end is later than the start.
- On deletion, ask for confirmation. The database's cascading foreign keys also remove the course's students and attendance records.

**Student management**

- Load students for the selected course.
- Filter the in-memory list by student name or generated student number.
- Sort by surname, student number, or year level in ascending or descending order.
- Validate a new or edited profile before sending it to Supabase.
- Let Postgres generate the student number on creation. The number remains unchanged when profile details are edited.

**Attendance**

- Initialize one nullable status for each student in the selected course and load any records already saved for today's date.
- Let the instructor set or clear each student's status. Bulk actions set a status only for currently unmarked students.
- Before saving, show a confirmation summary including counts of present, absent, late, and unmarked students.
- Save one row per student and date using an upsert on `(subject_id, student_id, attendance_date)`. Re-submitting that date updates the existing rows instead of creating duplicates.
- Attendance records can be viewed by course/date, by course history, and in an individual student profile.

### 4.3 Data validation and security

The student form validates name, age, address, year level, email, and phone number. The database repeats important constraints:

- Name contains alphabetic words separated by spaces or hyphens.
- Age is between 15 and 100.
- Year level is one of 1st, 2nd, 3rd, or 4th Year.
- Email has a basic valid-address shape.
- Contact number is an 11-digit Philippine mobile number beginning with `09`.
- Course name and code have configured maximum lengths.

RLS policies on `subjects`, `students`, and `attendance` restrict access to the authenticated instructor who owns the related course. Foreign keys maintain relationships and cascade deletion from courses to dependent records.

## 5. Pseudocode

### 5.1 Sign-in gate

```text
START APP
Initialize Supabase
IF Supabase is not configured or initialization fails
    Show configuration screen
ELSE
    Listen for authentication state
    IF there is a current user
        Show instructor workspace
    ELSE
        Show sign-in screen
    ENDIF
ENDIF
```

### 5.2 Add or edit a student

```text
READ student profile fields
VALIDATE required values and accepted formats
IF any field is invalid
    Show validation messages
    STOP
ENDIF

IF creating a student
    INSERT profile with selected course ID
    Let database generate student number
ELSE
    UPDATE profile using existing database ID
    Preserve generated student number
ENDIF

IF database operation succeeds
    Return saved profile to course roster
ELSE
    Show the error
ENDIF
```

### 5.3 Record daily attendance

```text
SET attendance date to today
CREATE nullable status for each course student
LOAD existing attendance for course and date
APPLY loaded statuses and date note

INSTRUCTOR changes individual statuses or bulk-marks unmarked students
SHOW confirmation counts
IF instructor cancels
    Keep the screen open without saving
ELSE
    UPSERT each student's status and optional note
    USING unique course + student + date key
    IF save succeeds
        Show success and return to course
    ELSE
        Show error and keep the attendance screen available
    ENDIF
ENDIF
```

## 6. Flowchart

```mermaid
flowchart TD
    A([Start]) --> B{Supabase configured<br/>and initialized?}
    B -- No --> C[Show configuration screen]
    B -- Yes --> D{Instructor signed in?}
    D -- No --> E[Sign in or create account]
    E --> D
    D -- Yes --> F[Load instructor courses]
    F --> G{Choose a workflow}
    G --> H[Create, edit, or delete course]
    G --> I[Open course roster]
    I --> J[Search, sort, add, or edit students]
    I --> K[Mark today's attendance]
    I --> L[View attendance history]
    K --> M[Load existing daily statuses]
    M --> N[Set individual or bulk statuses]
    N --> O[Review confirmation summary]
    O --> P{Confirm submission?}
    P -- No --> N
    P -- Yes --> Q[Upsert attendance records]
    Q --> R{Save succeeded?}
    R -- No --> S[Show error; retain attendance screen]
    R -- Yes --> T[Show success; return to course]
    J --> U[View student profile and attendance remarks]
    L --> V[Review records grouped by date]
```

## 7. Source Code

The implementation is in the Flutter project under `lib/`. The following files contain the main behavior described in this document:

| Area | Source files |
|---|---|
| App startup, Supabase initialization, and theme | `lib/main.dart`, `lib/config/supabase_config.dart` |
| Authentication | `lib/screens/auth_gate.dart`, `lib/screens/sign_in_screen.dart`, `lib/screens/sign_up_screen.dart`, `lib/services/auth_service.dart` |
| Course management and schedule | `lib/screens/home_screen.dart`, `lib/screens/add_subject_screen.dart`, `lib/screens/edit_subject_screen.dart`, `lib/widgets/course_schedule_picker.dart`, `lib/services/subject_service.dart` |
| Student management | `lib/screens/subject_detail_screen.dart`, `lib/screens/add_student_screen.dart`, `lib/screens/edit_student_screen.dart`, `lib/screens/student_details_screen.dart`, `lib/services/student_service.dart` |
| Attendance | `lib/screens/attendance_screen.dart`, `lib/screens/attendance_history_screen.dart`, `lib/services/attendance_service.dart` |
| Data models | `lib/models/subject.dart`, `lib/models/student.dart`, `lib/models/attendance.dart` |
| Database schema, constraints, and RLS | `supabase_schema.sql` |

The attendance status model is defined as:

```dart
enum AttendanceStatus { present, absent, late }
```

The model also permits a nullable status, representing a student who has not been marked. The application writes records through `AttendanceService.saveForDate`, using the database's unique course/student/date key for upsert behavior.

## 8. Test Cases

The following are recommended functional/manual test cases. They describe expected behavior and are **not claimed as already executed**.

| ID | Test | Expected result |
|---|---|---|
| TC-01 | Sign in with valid credentials | Authentication succeeds and the course workspace opens. |
| TC-02 | Submit a new account with mismatched passwords | Submission is blocked and a mismatch message is shown. |
| TC-03 | Create a course with a valid name and no schedule | Course is saved and appears in the workspace. |
| TC-04 | Select a schedule day but omit a start or end time | Course save is blocked with a schedule validation message. |
| TC-05 | Set a schedule end time equal to or earlier than its start | Course save is blocked. |
| TC-06 | Add a student with valid profile information | Student is saved under the selected course and receives a generated student number. |
| TC-07 | Add a student with an age below 15 or above 100 | Form validation blocks submission. |
| TC-08 | Enter an invalid email, name, or phone number | Form validation blocks submission and identifies the invalid field. |
| TC-09 | Search for a partial student name or ID | Only matching roster entries are shown. |
| TC-10 | Apply each roster sort option | Students appear in the selected surname, ID, or year-level order. |
| TC-11 | Mark attendance individually and submit | Confirmed statuses and note are stored for the current date. |
| TC-12 | Use a bulk attendance action when some students are marked | Only unmarked students receive the bulk-selected status. |
| TC-13 | Submit attendance again for the same course/date | Existing rows are updated; duplicate student/date rows are not created. |
| TC-14 | Cancel attendance confirmation | No attendance save is performed. |
| TC-15 | Open course history and a student profile | Records are displayed in date order/grouping with the applicable status and note. |
| TC-16 | Sign in as a different instructor and query another instructor's records | RLS prevents access to records not owned by the signed-in instructor. |
| TC-17 | Delete a course after confirming | Course and its dependent students and attendance records are deleted by cascade. |

The current automated test at `test/widget_test.dart` checks the Supabase configuration values. It does not currently exercise the course, student, or attendance workflows.

## 9. Results

From the implementation, the delivered system provides:

- Authenticated instructor access backed by Supabase Auth.
- Course records with optional codes and weekly meeting schedules.
- Student profiles associated with courses and database-generated student numbers.
- Searchable and sortable course rosters.
- Daily attendance with present, late, absent, and unmarked states, optional notes, bulk actions, confirmation, and upsert-based repeat submissions.
- Attendance history and per-student attendance views.
- Database-enforced ownership boundaries through RLS.

Functional results should be confirmed by running the test cases in Section 8 against a configured Supabase project. The project includes only a configuration-focused automated test; no end-to-end execution results are asserted here.

## 10. Complexity Analysis

Let **n** be the number of students in the currently loaded course roster and **r** the number of attendance rows returned by a history query.

| Operation | Time complexity | Notes |
|---|---:|---|
| Filter roster by name or student number | O(n) | Performed locally on the loaded roster. |
| Sort roster | O(n log n) | Performed locally after filtering. |
| Initialize in-memory attendance statuses | O(n) | One nullable status is created per student. |
| Bulk-mark unmarked students | O(n) | Each current status is checked once. |
| Build and submit attendance upsert rows | O(n) client-side, plus network/database work | One row is prepared for each student in the roster. |
| Group and sort returned history records | O(r log r) | Date grouping follows sorting of the loaded records. |
| Load course/student/attendance data | Database/network dependent | Queries filter by course, date, and/or student; indexes support key attendance and student lookups. |

These are algorithmic estimates for the current implementation; actual response times depend on device, network, Supabase load, and data volume. Roster search and sorting operate on records already fetched by the client, and the current service methods do not implement pagination.

## 11. Comparison

| Aspect | Paper records or separate spreadsheets | Instructor Course & Student Manager |
|---|---|---|
| Course organization | Often split across files or pages | Course roster and details are organized in one app. |
| Student identification | May require manual ID entry and consistency checks | Database generates a unique student number. |
| Attendance recording | Manual tallying and later transcription may be required | Statuses are recorded per student and saved by course/date. |
| Finding a student | Usually manual scanning or spreadsheet search | Search by name or student number and sort the roster. |
| Reviewing prior attendance | Requires locating and comparing past sheets | Course history and student-specific attendance views are available. |
| Data access | Depends on where copies are stored and shared | Supabase Auth and RLS scope records to the instructor account. |
| Internet and backend dependency | Can be used offline on paper | Cloud operations require a configured Supabase project and network access. |
| Reporting/export | Can require manual compilation | The current implementation shows attendance records and counts but does not provide a report-export workflow. |

## 12. Conclusion

The Instructor Course & Student Manager brings instructor authentication, course organization, student profiles, and attendance tracking into one Flutter application backed by Supabase. Its database schema supplies generated student numbers, relational integrity, validation constraints, and instructor-level RLS policies. Attendance records can be reviewed by course and student, while repeat submissions for a date update the existing records.

The project is suitable for managing the implemented workflows, subject to correct Supabase setup and functional verification. The existing automated test coverage is limited to configuration; the manual cases in Section 8 should be exercised for full workflow validation. The app currently has no pagination or attendance export/report-generation workflow.
