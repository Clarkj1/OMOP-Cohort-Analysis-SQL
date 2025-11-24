# OMOP-Cohort-Analysis-SQL

# Project 4: OMOP Cohort Characterization in SQL

I created an OMOP Database on PostgreSQL and populated it with synthetic patient data from Synthea.

Objective
To simulate a real-world clinical research study by defining and characterizing a patient cohort using only advanced SQL. This project bypasses "point-and-click" tools to demonstrate mastery of database logic, advanced window functions, and clinical informatics by writing cohorting algorithms from scratch.

Tools
Database:PostgreSQL
Language: Advanced SQL (CTEs, Window Functions, Joins, Aggregations)
Data Model: OMOP CDM v5 (from Synthea data)

---

Process

Step 1: Data Investigation & Cohort Definition
I first investigated the `concept` and `condition_occurrence` tables to find the *actual* `concept_id` (`201826`) for "Type 2 Diabetes" used in the Synthea dataset. I then wrote the algorithm using `ROW_NUMBER()` and `PARTITION BY` to build a cohort of all 69 patients with their first-ever diagnosis.

Step 2: Cohort Characterization
I then wrote the query to analyze this cohort's entire medical history to find their most common co-existing conditions.

---

Final Results: Top 10 Comorbidities

Running the final query produced the following report, identifying the most common co-existing conditions for this patient cohort.

| concept_name | patient_count |
| :--- | :--- |
| Hypertriglyceridemia | 66 |
| Metabolic syndrome X | 64 |
| Hyperglycemia | 57 |
| Hypertensive disorder | 46 |
| Viral sinusitis | 44 |
| No matching concept | 42 |
| Acute viral pharyngitis | 37 |
| Acute bronchitis | 34 |
| Disorder of kidney due to diabetes mellitus | 31 |
| Impaired glucose tolerance | 31 |
