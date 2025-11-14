--SELECT * FROM public.concept
--ORDER BY concept_id ASC 

--select *
--from concept
--where concept_name like '%Diabetes%'

-- diabetes type 1: 3968674
-- diabetes type 2: 3968732

--select *
--from concept
--where concept_name like '%Hypertension%'
----------------------------------------------

WITH
	all_diabetes_diagnoses as (
	-- finding all occurences of the type 2 diabetes concept ids
	select
		person_id,
		condition_start_date
	from
		public.condition_occurrence
	where
		condition_concept_id = 201826
	), 

	first_diagnosis_ever as (
	-- ranking diagnoses by date for each patient
	select
		person_id,
		condition_start_date,
		-- grouping by patient and will sort by date
		row_number() over(
			partition by person_id
			order by 
				condition_start_date asc
	) as diagnosis_rank
	FROM
		all_diabetes_diagnoses
)
-- selecting only the patients whose #1 ranked diagnosis is diabetes
select
	person_id,
	condition_start_date as date_of_first_diagnosis
from
	first_diagnosis_ever
where
	diagnosis_rank = 1;
--------------------------------------------
select
	c.concept_id,
	c.concept_name,
	count(distinct co.person_id) as patient_count
from 
	public.condition_occurrence as co
join public.concept as c on co.condition_concept_id = c.concept_id
where
	lower(c.concept_name) like '%diabetes%'
group by
	c.concept_id,
	c.concept_name
order by
	patient_count desc;


select
	*
from 
	public.condition_occurrence as co
join public.concept as c on co.condition_concept_id = c.concept_id;

-------------------------------------------------
WITH
	diabetes_cohort as (
	-- finding all occurences of the type 2 diabetes concept ids
	select
		person_id,
		condition_start_date as date_of_first_diagnosis
	from
		( select
		person_id,
		condition_start_date,
		-- grouping by patient and will sort by date
		row_number() over(
			partition by person_id
			order by 
				condition_start_date asc
	) as diagnosis_rank
	FROM
		public.condition_occurrence
	where 
		condition_concept_id = 201826
		) as ranked_diagnoses
		where
		diagnosis_rank = 1
	),

	comorbidities AS (
-- finding all other conditions for the specific patients
	select
		c.person_id,
		c.condition_concept_id
	from
		public.condition_occurrence as c
		-- joining cohort to the full table
	join diabetes_cohort as cohort on c.person_id = cohort.person_id
	where
		--filter 1: NOT type 2 diabetes (they already have it)
		c.condition_concept_id != 201826
		-- filter 2: the condition must have started before their first Type 2 diabetes diagnosis
		AND c.condition_start_date < cohort.date_of_first_diagnosis
		-- filter 3: and it must be within the 1-year windoe
		AND c.condition_start_date >= cohort.date_of_first_diagnosis - INTERVAL '365 days'
		)

		select 
			con.concept_name,
			count(distinct com.person_id) as patient_count
		from
			comorbidities as com
			-- were joining to the dictonary to get the human readable names
			join public.concept as con on com.condition_concept_id = con.concept_id
			group by 
				con.concept_name
			order by 
				patient_count desc
			limit 10;

		
-------------------------------------------------------------

select
	c.concept_id,
	c.concept_name, 
	count(distinct co.person_id) as patient_count
from 
	public.condition_occurrence as co
join 
	public.concept as c on c.concept_id = co.condition_concept_id
where
	lower(c.concept_name) like '%diabetes%'
group by
	c.concept_id,
	c.concept_name
order by
	patient_count desc;

-------------------------------------
/* what are the top 10 most common conditions these 69 diabetes 
patients have in their entire history?
*/

WITH
	diabetes_cohort as (
	-- finding all occurences of the type 2 diabetes concept ids
	select
		person_id,
		condition_start_date as date_of_first_diagnosis
	from
		( select
		person_id,
		condition_start_date,
		-- grouping by patient and will sort by date
		row_number() over(
			partition by person_id
			order by 
				condition_start_date asc
	) as diagnosis_rank
	FROM
		public.condition_occurrence
	where 
		condition_concept_id = 201826
		) as ranked_diagnoses
		where
		diagnosis_rank = 1
	),

	comorbidities AS (
-- finding all other conditions for the specific patients
	select
		c.person_id,
		c.condition_concept_id
	from
		public.condition_occurrence as c
		-- joining cohort to the full table
	join diabetes_cohort as cohort on c.person_id = cohort.person_id
	where
		--filter 1: NOT type 2 diabetes (they already have it)
		c.condition_concept_id != 201826
		-- filter 2: the condition must have started before their first Type 2 diabetes diagnosis
	
		)

		select 
			con.concept_name,
			count(distinct com.person_id) as patient_count
		from
			comorbidities as com
			-- were joining to the dictonary to get the human readable names
			join public.concept as con on com.condition_concept_id = con.concept_id
			GROUP BY 
				con.concept_name
			ORDER BY
				patient_count DESC
			LIMIT 10;
-- "Hypertriglyceridemia" 66 patients out of 69 is number 1



		