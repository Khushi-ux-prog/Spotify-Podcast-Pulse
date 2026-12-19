# Spotify Podcast Pulse 🎧
## Podcast Video-First Feed A/B Testing Experiment

An end-to-end product analytics project investigating whether introducing video previews in a podcast discovery feed increases user engagement and daily podcast listening time compared with a traditional cover-art feed.

**Experiment ID:** EXP-PODVID-014

*Independent portfolio project. Not affiliated with or endorsed by Spotify.*

---

## 1. Business Problem

The project investigates whether changing the podcast discovery experience from a traditional cover-art feed to a video-first feed can improve podcast engagement.

The primary business question is:

**Do users exposed to video previews listen to more podcast minutes per day than users who see the traditional cover-art feed?**

The experiment evaluates engagement, statistical significance, user behavior and potential negative impacts on the application experience.

## 2. Experiment Design

| Component | Description |
|---|---|
| Control Group | Traditional cover-art feed |
| Treatment Group | Video-first feed with video previews |
| Total Users | 2,000 |
| Control Users | 1,015 |
| Treatment Users | 985 |
| Experiment Duration | 14 days |
| Experiment Period | March 3–16, 2025 |
| Primary Metric | Average daily podcast listening minutes |

### Hypotheses

**Null Hypothesis (H₀):** The video-first discovery feed has no effect on average daily podcast listening time per user.

**Alternative Hypothesis (H₁):** Users exposed to the video-first discovery feed listen to more podcast minutes per day than users exposed to the traditional cover-art feed.

Significance level: α = 0.05.

## 3. Tools & Technologies

- **Python:** Data analysis and statistical computing.
- **Pandas:** Data manipulation, cleaning and aggregation.
- **NumPy:** Numerical operations.
- **SQL (SQLite):** Data cleaning, joins, CTEs, window functions and user-level metric generation.
- **SciPy:** Statistical hypothesis testing.
- **Statsmodels:** Statistical power and minimum detectable effect analysis.
- **Matplotlib:** Data visualization.
- **WPS Spreadsheets:** Independent statistical result cross-validation.
- **Jupyter Notebook:** Analytical workflow and documentation.

## 4. Project Workflow

### Phase 1: Data Cleaning and Preparation

Started with:
- 2,000 user records.
- 19,741 daily user activity records.

Performed data quality checks and handled:
- Duplicate user-day records.
- Unmatched user IDs.
- Impossible podcast listening durations exceeding 1,440 minutes per day.
- Missing podcast listening values.
- Inconsistent region names.
- Missing account age values.

**Cleaning results:**
- Removed 78 duplicate activity records.
- Removed 20 unmatched activity records.
- Removed 12 remaining records with impossible listening durations.
- Standardized region names into five categories.
- Retained all 2,000 users.

Final activity records: **19,631**.

### Phase 2: Experiment Validation

Validated the experimental groups before evaluating the results.

Performed:
- Sample Ratio Mismatch (SRM) testing using a Chi-square goodness-of-fit test.
- Regional distribution balance checks.
- Premium status balance checks.
- Account age balance checks using Welch's t-test.

**Key validation results:**

| Validation | p-value |
|---|---:|
| Sample Ratio Mismatch | 0.5023 |
| Region Balance | 0.0257 |
| Premium Status Balance | 0.9468 |
| Account Age Balance | 0.1380 |

The sample split was reasonably balanced. A small regional imbalance was identified and documented for cautious interpretation.

### Phase 3: SQL-Based User-Level Analysis

Used SQLite and SQL queries to create a user-level analytical dataset.

Implemented:
- Common Table Expressions (CTEs).
- Window functions.
- Joins and aggregations.
- Data deduplication.
- User-level metric calculations.
- Daily engagement and listening metrics.

Calculated:
- Average daily podcast listening minutes.
- Average daily music listening minutes.
- Discovery feed clicks.
- App crashes.
- Active-day rate.
- Podcast listening days.

All users were retained in their assigned experiment groups, with inactive days counted as zero.

### Phase 4: Statistical Hypothesis Testing

Used SciPy to evaluate differences between the control and treatment groups.

Statistical methods included:

- Welch's independent-samples t-test.
- Mann–Whitney U test.
- Bootstrap confidence intervals using 5,000 resamples.
- Cohen's d effect size.
- Chi-square testing.
- Bonferroni correction for secondary metrics.
- Statistical power analysis using Statsmodels.

The primary comparison used a two-sided Welch's t-test with a 5% significance level.

### Phase 5: Spreadsheet Cross-Validation

Repeated the primary Welch's t-test in WPS Spreadsheets using:

`=T.TEST(Treatment_Range, Control_Range, 2, 3)`

The spreadsheet and Python results matched:

- p-value: 0.0149
- Difference in average listening time: 1.08 minutes per day.

This provided an independent cross-check of the primary statistical result.

## 5. Key Results

### Primary Metric: Average Daily Podcast Listening Time

| Metric | Control | Treatment |
|---|---:|---:|
| Average Listening Time | 10.35 min/day | 11.42 min/day |
| Users | 1,015 | 985 |

**Key statistical findings:**

- Absolute increase: +1.08 minutes per user per day.
- Relative improvement: +10.4%.
- 95% Confidence Interval: [0.21, 1.94].
- Welch's t-statistic: 2.437.
- p-value: 0.0149.
- Cohen's d: 0.109.

The primary result was statistically significant at the 5% level, although the effect size was small.

### Secondary Metrics

| Metric | Relative Change | Result |
|---|---:|---|
| Discovery Feed Clicks | +43.3% | Significant |
| Podcast Listening Days | +4.0% | Significant |
| Active-Day Rate | +1.78% | Not significant |

Secondary tests used a Bonferroni-adjusted significance threshold of 0.0167.

### Guardrail Analysis

| Guardrail | Change | Outcome |
|---|---:|---|
| App Crashes | +18.8% | Breached |
| Music Listening Minutes | -0.18% | Within limit |
| Active-Day Rate | Increased | No evidence of harm |
| Premium Cancellation | Not available | Not evaluable |

The increase in app crashes exceeded the project's 10% limit, creating a reliability concern.

## 6. Statistical Robustness and Power Analysis

Additional statistical checks were conducted to assess the reliability of the findings.

| Method | Result |
|---|---|
| Welch's t-test | p = 0.0149 |
| Bootstrap (5,000 resamples) | 95% CI [0.24, 1.91] |
| Mann–Whitney U test | p = 0.0577 |
| Minimum Detectable Effect | 1.12 min/day |

The Mann–Whitney result was slightly above the 0.05 threshold, indicating that the evidence was positive but not unanimous across statistical methods.

The experiment had approximately 80% power to detect an effect of 1.12 minutes per day (10.8%) with around 1,000 users per group.

## 7. Final Recommendation

**Decision: ITERATE – Fix and Re-test**

Although the video-first feed improved average daily podcast listening time by 10.4%, the increase in application crashes breached the predefined guardrail.

Recommended next steps:

1. Investigate and address the increased application crash rate.
2. Conduct a larger follow-up experiment.
3. Monitor podcast engagement and application reliability.
4. Track premium subscription cancellations in future experiments.
5. Evaluate whether the engagement improvement persists over a longer period.

The project demonstrates why product experimentation should evaluate both user engagement and application reliability before recommending a product launch.

## 8. Key Learnings

Through this project, I developed practical experience in:

- Designing and evaluating A/B experiments.
- Data cleaning and quality validation.
- SQL-based analytical data preparation.
- Statistical hypothesis testing and inference.
- Confidence intervals and effect size interpretation.
- Statistical power and minimum detectable effect.
- Product engagement and guardrail analysis.
- Cross-validating analytical results.
- Translating statistical findings into business recommendations.

## 9. Repository Structure

```text
Spotify-Podcast-Pulse/
│
├── README.md
│
├── analysis.ipynb
│
├── analysis.sql
│
├── executive_summary.md
│
└── excel_cross_check.xlsx
```

## 10. Author

**Gurumayum Khushi Devi**

Data Analytics | Statistics | Python | SQL | A/B Testing

GitHub: https://github.com/Khushi-ux-prog

---

*This is an independent educational and portfolio project using the supplied experiment dataset. The results should not be interpreted as actual internal Spotify experiment results.*
