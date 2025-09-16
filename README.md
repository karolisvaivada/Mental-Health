# DS.v3.2.1.5

# Mental Health in the Tech Industry Analysis

## Project Overview

This repository contains an exploratory data analysis (EDA) of the "Mental Health in the Tech Industry" dataset. I investigate the prevalence of mental health conditions among tech professionals, examine how demographic factors relate to mental health outcomes, and explore workplace support structures such as employer-provided mental health benefits.

## Goals & Objectives

- **Describe the Respondents**
  - Determine the total sample size and key sociodemographic features (age, gender, country, company size, family history).
  - Identify any evidence of sampling bias (e.g., overrepresentation of certain groups).
- **Explore Key Relationships**
  - Analyze year-over-year participation trends, gender breakdown, and top countries of respondents.
  - Cross-tabulate mental health status by age group and gender.
  - Investigate treatment-seeking behavior among those diagnosed.
- **Quantify Prevalence & Uncertainty**
  - Calculate prevalence rates for depression, anxiety, and PTSD.
  - Plot 95% confidence intervals to communicate estimate uncertainty.
- **Assess Workplace Support**
  - Evaluate the availability of employer-provided mental health benefits across organization sizes and company types.
- **Provide Recommendations**
  - Suggest ways to address sampling bias, improve statistical rigor, and extend the analysis.

## Data

- **Source:** Kaggle "Mental Health in Tech Industry" dataset.
- **Storage:** Raw data is ingested into a SQLite database (`mental_health.sqlite`).
- **Key tables:**
  - `Answer`: individual responses to survey questions.
  - `Question`: survey questions and IDs.
  - `united_table` view: joined table of answers with question text.

## File Structure

```
├── data/
│   └── mental_health.sqlite    # SQLite database of survey responses
├── pickles/                    # Pickled DataFrames for fast reload
├── src/
│   ├── functions.py            # Helper functions (plotting, pickling)
│   └── get_pickles.ipynb          # Script to generate DataFrame pickles
├── EDA.ipynb                   # Jupyter notebook with analysis and visualizations
└── README.md                   # Project overview and instructions
```

## Usage

1. **Install dependencies**
   ```bash
   pip install pandas numpy matplotlib seaborn
   ```
2. **Generate pickles** (only once or when database changes):
   ```bash
   python src/get_pickles.py
   ```
3. **Run the analysis notebook**
   - Open `EDA.ipynb` in Jupyter or VS Code and execute the cells.

## Key Findings

- **Sample size**: 4,218 unique respondents (2014–2019).
- **Demographics**: Majority male, US-based, young adults in tech roles; family history of mental illness reported by ~69%.
- **Prevalence**: Depression ~29% (CI 26–32%), Anxiety ~24% (CI 21–26%), PTSD <1% (CI ~0–1%).
- **Treatment-Seeking**: Of those diagnosed, ~74% sought care, ~26% did not.
- **Benefits**: Larger organizations (>1,000 employees) provide benefits at ~66% coverage; small orgs (<25 employees) only ~13%.
- **Correlation Highlights**:
  - Diagnosis ↔ Treatment (r≈0.77)
  - Family history ↔ Diagnosis (r≈0.52)
  - Weak links between age and other outcomes.

## Suggestions for Improvement

1. **Address Sampling Bias**: Weight the sample to reflect industry demographics; collect more non-US and non-tech responses.
2. **Statistical Rigor**: Implement hypothesis testing (e.g., χ² tests) for categorical associations; use regression models to adjust for confounders.
3. **Additional Conditions**: Extend prevalence analysis to other conditions (e.g., bipolar, OCD) reported in the dataset.
4. **Temporal Trends**: Analyze how prevalence and benefits changed year-over-year with time-series methods.
5. **Interactive Dashboard**: Build a web-based dashboard (e.g., with Plotly Dash) for stakeholders to explore the data dynamically.

---

*This analysis is intended as a standalone report. All code and charts are documented in **`EDA.ipynb`** to ensure reproducibility.*