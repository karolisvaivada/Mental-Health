--------------------------------------------------------------------------------
--  Survey summary: how many responses per survey year
--------------------------------------------------------------------------------
SELECT
  SurveyID,
  Description,
  COUNT(*) AS row_count
FROM Survey
GROUP BY SurveyID, Description
ORDER BY SurveyID
;

--------------------------------------------------------------------------------
--  Peek at the raw Answer table
--------------------------------------------------------------------------------
SELECT *
FROM Answer
;

--------------------------------------------------------------------------------
--  Peek at the raw Question table
--------------------------------------------------------------------------------
SELECT
  questionid,
  questiontext
FROM Question
;

--------------------------------------------------------------------------------
--  Build a joined view of all responses + question text
--------------------------------------------------------------------------------
DROP VIEW IF EXISTS united_table
;

CREATE VIEW united_table AS
SELECT
  a.UserID,
  a.SurveyID,
  a.QuestionID,
  a.AnswerText,
  q.questiontext
FROM Answer AS a
JOIN Question AS q
  ON a.QuestionID = q.questionid
;


--------------------------------------------------------------------------------
--  Verify the view
--------------------------------------------------------------------------------
SELECT *
FROM united_table
;

SELECT
        SurveyID,
        COUNT() AS No_of_Employee
    FROM Answer
    GROUP BY SurveyID
;
--------------------------------------------------------------------------------
--  Number of employees per survey
--------------------------------------------------------------------------------

SELECT
  SurveyID            AS survey_year,
  COUNT(DISTINCT UserID) AS respondent_count
FROM Answer
GROUP BY SurveyID
ORDER BY SurveyID
;


--------------------------------------------------------------------------------
--  female and male breakdown
--------------------------------------------------------------------------------

SELECT SurveyID,
       SUM(CASE WHEN AnswerText = 'male' OR AnswerText = 'Male' THEN 1 ELSE 0 END) AS male_count,
       SUM(CASE WHEN AnswerText = 'female' OR AnswerText = 'Female'THEN 1 ELSE 0 END) AS female_count
FROM Answer
WHERE     QuestionID == 2
      OR (QuestionID == 9 AND AnswerText == 1 )
      OR (QuestionID == 3 AND AnswerText =='United States of America' OR AnswerText =='United States')
GROUP BY SurveyID
;

--------------------------------------------------------------------------------
--  Non-binary & “other” gender breakdown
--------------------------------------------------------------------------------
SELECT
  CASE
    WHEN LOWER(AnswerText) IN ('non-binary','nonbinary','non binary') THEN 'nonbinary'
    WHEN AnswerText = '-1' THEN 'other'
    ELSE LOWER(AnswerText)
  END                         AS gender,
  COUNT(*)                    AS gender_count
FROM united_table
WHERE QuestionID = 2
GROUP BY gender
HAVING COUNT(*) > 1
ORDER BY gender_count DESC
;

--------------------------------------------------------------------------------
--  Top countries (with small-count filtered out)
--------------------------------------------------------------------------------
SELECT
  CASE
    WHEN AnswerText IN ('United States of America','United States') THEN 'United States'
    WHEN AnswerText IN ('-1','other') THEN 'Other'
    ELSE AnswerText
  END                         AS country,
  COUNT(*)                    AS country_count
FROM united_table
WHERE QuestionID = 3
GROUP BY country
HAVING country_count > 20
ORDER BY country_count DESC
;

--------------------------------------------------------------------------------
--  Age groups vs. mental-illness status (questions 32 & 33)
--------------------------------------------------------------------------------
WITH age_groups AS (
  SELECT
    u.UserID,
    CASE
      WHEN CAST(u.AnswerText AS INTEGER) BETWEEN 13 AND 19 THEN 'Adolescent'
      WHEN CAST(u.AnswerText AS INTEGER) BETWEEN 20 AND 34 THEN 'Young Adult'
      WHEN CAST(u.AnswerText AS INTEGER) BETWEEN 35 AND 44 THEN 'Early Midlife'
      WHEN CAST(u.AnswerText AS INTEGER) BETWEEN 45 AND 54 THEN 'Late Midlife'
      WHEN CAST(u.AnswerText AS INTEGER) BETWEEN 55 AND 64 THEN 'Early Senior'
      WHEN CAST(u.AnswerText AS INTEGER) BETWEEN 65 AND 74 THEN 'Mid Senior'
      WHEN CAST(u.AnswerText AS INTEGER) BETWEEN 75 AND 84 THEN 'Late Senior'
    END                          AS age_group
  FROM united_table AS u
  WHERE QuestionID = 1
    AND AnswerText != '-1'
),
illness AS (
  SELECT
    u.UserID,
    CASE
      WHEN q32.AnswerText = 'Yes' THEN 'Had Mental Illness'
      WHEN q33.AnswerText = 'Yes' THEN 'Has Mental Illness'
      ELSE 'No Reported Mental Illness'
    END                          AS illness_status
  FROM united_table AS u
  LEFT JOIN united_table AS q32
    ON u.UserID = q32.UserID AND q32.QuestionID = 32
  LEFT JOIN united_table AS q33
    ON u.UserID = q33.UserID AND q33.QuestionID = 33
  WHERE u.QuestionID = 1
    AND u.AnswerText != '-1'
)
SELECT
  ag.age_group,
  il.illness_status,
  COUNT(*)                     AS count_per_group
FROM age_groups AS ag
JOIN illness    AS il
  ON ag.UserID = il.UserID
GROUP BY ag.age_group, il.illness_status
ORDER BY
  CASE ag.age_group
    WHEN 'Adolescent'     THEN 1
    WHEN 'Young Adult'    THEN 2
    WHEN 'Early Midlife'  THEN 3
    WHEN 'Late Midlife'   THEN 4
    WHEN 'Early Senior'   THEN 5
    WHEN 'Mid Senior'     THEN 6
    WHEN 'Late Senior'    THEN 7
  END,
  il.illness_status
;

--------------------------------------------------------------------------------
--------------------------------------------------------------------------------
-- Mental health status by Gender
--------------------------------------------------------------------------------
WITH illness AS (
  SELECT
    u.UserID,
    CASE
      WHEN q32.AnswerText = 'Yes' THEN 'Had Mental Illness'
      WHEN q33.AnswerText = 'Yes' THEN 'Has Mental Illness'
      ELSE 'No Reported Mental Illness'
    END AS illness_status
  FROM united_table AS u
  LEFT JOIN united_table AS q32
    ON u.UserID = q32.UserID AND q32.QuestionID = 32
  LEFT JOIN united_table AS q33
    ON u.UserID = q33.UserID AND q33.QuestionID = 33
  WHERE u.QuestionID = 1
    AND u.AnswerText != '-1'
),
demogs AS (
  SELECT
    u.UserID,
    CASE
      WHEN LOWER(q2.AnswerText) IN ('non-binary','nonbinary','non binary') THEN 'nonbinary'
      WHEN q2.AnswerText = '-1' THEN 'other'
      ELSE LOWER(q2.AnswerText)
    END AS gender
  FROM united_table AS u
  LEFT JOIN united_table AS q2
    ON u.UserID = q2.UserID AND q2.QuestionID = 2
  WHERE u.QuestionID = 1
    AND u.AnswerText != '-1'
)
SELECT
  dg.gender,
  il.illness_status,
  COUNT(*) AS cnt
FROM illness AS il
JOIN demogs AS dg
  ON il.UserID = dg.UserID
GROUP BY dg.gender, il.illness_status
ORDER BY dg.gender, cnt DESC
;

--------------------------------------------------------------------------------
--  Mental-health support by company type & year
--------------------------------------------------------------------------------
SELECT year,company_type,
        COUNT(Mental_Health) AS total_Mental_Health,
        SUM(Mental_Health) AS have_Mental_Health,
        100.0*SUM(Mental_Health)/COUNT(Mental_Health) AS Percentage
FROM (
    SELECT SurveyID AS year,
            MAX(CASE WHEN (QuestionID == 4  AND AnswerText !=-1) THEN AnswerText END) AS state,
            MAX(CASE WHEN (QuestionID == 5  AND AnswerText != 1) THEN AnswerText END) AS Self_Employed,
            MAX(CASE WHEN (QuestionID == 13 AND AnswerText == 1) THEN 'Tech_company' ELSE 'Other_company' END) AS company_type,
            MAX(CASE WHEN (QuestionID == 33 AND AnswerText == 'Yes') THEN 1 ELSE 0 END) AS Mental_Health
    FROM Answer
    WHERE QuestionID IN (4,5,13, 33) AND year != 2014
    GROUP BY year, UserID
    HAVING state IS NOT NULL
       AND Self_Employed IS NOT NULL
) AS mh_data
GROUP BY year,company_type
;


--------------------------------------------------------------------------------
--  Family-history breakdown (only users with complete demos & MH flag)
--------------------------------------------------------------------------------
SELECT family_history,
       100.0 * COUNT(family_history) / SUM(COUNT(family_history)) OVER () AS percentage
FROM (
    SELECT SurveyID AS year,
            MAX(CASE WHEN (QuestionID == 4  AND AnswerText !=-1) THEN AnswerText END) AS state,
            MAX(CASE WHEN (QuestionID == 5  AND AnswerText != 1) THEN AnswerText END) AS Self_Employed,
            MAX(CASE WHEN (QuestionID == 13 AND AnswerText == 1) THEN 'Tech_company' END) AS tech_company,
            MAX(CASE WHEN (QuestionID == 33 AND AnswerText == 'Yes') THEN 1 END) AS Mental_Health,
            MAX(CASE WHEN (QuestionID == 6 ) THEN AnswerText END) AS family_history

    FROM Answer
    WHERE QuestionID IN (4,5,6, 13, 33) AND year != 2014
    GROUP BY year, UserID
    HAVING state IS NOT NULL
       AND Self_Employed IS NOT NULL
       AND tech_company IS NOT NULL
       AND Mental_Health IS NOT NULL
)
GROUP BY  family_history
;

--------------------------------------------------------------------------------
-- Organization size (Q8) vs. MH benefits (Q10) Below is a single SQL block that pulls each respondent’s organization size (Q8) and whether their employer provides mental-health benefits (Q10), then aggregates to show the support rate by size bin. 
--------------------------------------------------------------------------------
WITH demo AS (
  SELECT
    UserID,
    MAX(CASE WHEN QuestionID = 8  THEN AnswerText END)                           AS org_size,
    MAX(CASE WHEN QuestionID = 10 AND LOWER(AnswerText) = 'yes' THEN 1 ELSE 0 END) AS has_benefits
  FROM Answer
  WHERE QuestionID IN (8, 10)
  GROUP BY UserID
  HAVING org_size IS NOT NULL    -- drop users who didn’t answer size
)
SELECT
  org_size,
  COUNT(*)                                               AS respondents,
  SUM(has_benefits)                                      AS benefit_yes,
  ROUND(100.0 * SUM(has_benefits) / COUNT(*), 1)         AS pct_with_benefits
FROM demo
GROUP BY org_size
ORDER BY
  -- numeric sort by lower bound of the bin (assumes bins like '51–100', '<50', '1001+' etc.)
  CASE
    WHEN org_size = '< 25'      THEN 1
    WHEN org_size = '25–100'    THEN 2
    WHEN org_size = '100–500'   THEN 3
    WHEN org_size = '500–1000'  THEN 4
    WHEN org_size = '1001–5000' THEN 5
    WHEN org_size = '5001–10000'THEN 6
    WHEN org_size = '10001+'     THEN 7
    ELSE 8
  END
;

--------------------------------------------------------------------------------
-- Diagnosis (Q32) vs. Treatment-seeking (Q33)
--------------------------------------------------------------------------------
WITH flags AS (
  SELECT
    UserID,
    MAX(CASE 
          WHEN QuestionID = 32 
            AND LOWER(AnswerText) = 'yes' THEN 1 ELSE 0 
        END) AS diagnosed,
    MAX(CASE 
          WHEN QuestionID = 33 
            AND LOWER(AnswerText) = 'yes' THEN 1 ELSE 0 
        END) AS sought
  FROM Answer
  WHERE QuestionID IN (32, 33)
  GROUP BY UserID
)
SELECT
  SUM(CASE WHEN diagnosed = 1 AND sought = 1 THEN 1 ELSE 0 END) AS yes_yes,
  SUM(CASE WHEN diagnosed = 1 AND sought = 0 THEN 1 ELSE 0 END) AS yes_no,
  SUM(diagnosed)                                          AS total_diagnosed,
  ROUND(
    100.0 * SUM(CASE WHEN diagnosed = 1 AND sought = 0 THEN 1 ELSE 0 END)
    / NULLIF(SUM(diagnosed), 0)
  , 1)                                                     AS pct_no_treatment,
  ROUND(
    100.0 * SUM(CASE WHEN diagnosed = 1 AND sought = 1 THEN 1 ELSE 0 END)
    / NULLIF(SUM(diagnosed), 0)
  , 1)                                                     AS pct_with_treatment
FROM flags
;
---------------------------------------------------------------------------------
-- Prevalence of selected conditions (Q115)
---------------------------------------------------------------------------------
WITH cond AS (
  SELECT
    UserID,
    MAX(CASE WHEN AnswerText = 'Depression' THEN 1 ELSE 0 END)       AS depression,
    MAX(CASE WHEN AnswerText = 'Anxiety'    THEN 1 ELSE 0 END)       AS anxiety,
    MAX(CASE WHEN LOWER(AnswerText) LIKE '%ptsd%' THEN 1 ELSE 0 END)  AS ptsd
  FROM Answer
  WHERE QuestionID = 34

  GROUP BY UserID
)

SELECT 'Depression' AS condition, SUM(depression) AS count_yes, COUNT(*) AS total_n FROM cond
UNION ALL
SELECT 'Anxiety',    SUM(anxiety),    COUNT(*)                 FROM cond
UNION ALL
SELECT 'PTSD',       SUM(ptsd),       COUNT(*)                 FROM cond
;