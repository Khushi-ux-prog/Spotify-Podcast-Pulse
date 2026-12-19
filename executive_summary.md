### Executive Summary: Podcast Video-First Discovery Feed A/B Test (EXP-PODVID-014)

##### Hypothesis:
**H0:** The Video-First Discovery Feed has no effect on average daily podcast listening time per user.

**H1:** Users who see the Video-First Discovery Feed listen to more podcast minutes per day than users who see the cover-art feed.

##### Test design:
2,000 users were randomly split into Control (cover-art feed, 1,015 users) and Treatment (video previews, 985 users) for 14 days (3 to 16 March 2025). All users were analysed in the group they were assigned, at user level, with inactive days counted as zero. The primary test was a two-sided Welch t-test at alpha = 0.05. The data was cleaned first (19,741 to 19,631 activity rows), and the split passed the fairness check (SRM p = 0.5023).

##### Primary result: average daily podcast minutes:
Control **10.35** vs Treatment **11.42** minutes per day: a lift of **1.08 minutes (+10.4%)**, 95% CI **[0.21, 1.94]**, **p = 0.0149**. We reject H0, and the effect size is small (Cohen's d = 0.109). A bootstrap and an Excel cross-check agree; a Mann-Whitney test is borderline (p = 0.0577).

##### Secondary results (Bonferroni-corrected alpha = 0.0167):
- Feed clicks per user-day: 0.688 to 0.986, **+43.3%** (p < 0.0001)
- Podcast listening days (out of 14): 6.72 to 6.99, **+4.0%** (p = 0.0090)
- Active-day rate: 69.5% to 70.7%, **no significant change** (p = 0.1339)

##### Guardrail results:
| Guardrail | Result | Status |
|---|---|---|
| App crashes per user-day | 0.0161 to 0.0191 (**+18.8%**), one-sided p = 0.0318 | **Breached** (limit: +10% or significantly higher) |
| Music minutes per day | 38.54 to 38.47 (-0.18%) | OK (limit: -3%) |
| Active-day rate | Increased (one-sided p = 0.9330 for a decline) | OK |
| Premium cancellation | No cancellation data in the tables | **Not evaluable** |

##### Caveats:
- **Premium cancellation could not be evaluated**, because the data has no cancellation event.
- **Multiple testing:** the three secondary tests use a Bonferroni correction. Guardrails are one-sided tests and are not corrected.
- **Segment results** (Premium vs Free, 5 regions) are exploratory, based on 7 uncorrected tests, and are hypotheses for a follow-up test, not conclusions.
- The effect is small and the CI is wide. The test could only reliably detect lifts of about 1.12 min/day (10.8%), so the true effect may be smaller.
- Empty podcast minutes count as zero, and the 12 impossible rows were removed completely.
- The daily chart shows no clear fade of the lift over the two weeks, but two weeks is too short to fully rule out a novelty effect.

##### Recommendation: ITERATE
By the decision framework (Section 1.4), the primary metric is significantly positive but a guardrail is breached (crashes +18.8%, above the +10% limit), so the decision is **Iterate: fix, then re-test**. Next steps: find and fix the cause of the extra crashes, then re-test with a larger sample, track Premium cancellations, and check whether the lift fades over time.
