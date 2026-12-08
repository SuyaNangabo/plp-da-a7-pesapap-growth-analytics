# Growth Memo: Simplified Sign-up Screen Test

**To:** Head of Growth, PesaPap
**From:** Brenda Suya, Data Analyst
**Subject:** Results of the onboarding A/B test and recommendation

## Result

The simplified sign-up screen (group B) converted better than the current screen (group A).

| Group | Users | Conversions | Conversion rate |
|---|---|---|---|
| A (current screen) | 1,443 | 151 | 10.46% |
| B (simplified screen) | 1,557 | 215 | 13.81% |

- **Absolute lift:** +3.34 percentage points
- **Relative lift:** +32.0%
- **Chi-square test:** p = 0.0061, below the 0.05 significance level, so the difference is very unlikely to be due to chance.
- **95% confidence interval for the lift:** +1.01 to +5.67 percentage points. Even the low end is an improvement.
- **Group balance:** county and acquisition-channel mix were the same in both groups (p = 0.699 and p = 0.576), so the difference comes from the screen, not from who was in each group.

## Impact

- PesaPap signs up about 750 new users a month (January to April 2026).
- At the current conversion rate, about 78 of them convert. With the simplified screen, about 104 would convert, which is **about 25 more converted users every month** (between 8 and 43 using the confidence interval).
- In May 2026, each active user moved about **KES 1,991** through PesaPap. If the extra users behave like current active users, that adds **about KES 49,800 in transaction value every month** (between KES 15,000 and KES 85,000), growing each month as these users keep transacting. About 52% to 58% of each cohort stays active month after month.
- These figures are transaction value moved through PesaPap, not PesaPap's fee revenue.

## Recommendation

1. **Roll out the simplified sign-up screen to all new users.**
2. Track onboarding conversion weekly for the first month after launch. It should stay at or above 12% (the lower end of the expected range).
3. Fix the data-quality issue below at the source so future KPI reports are complete.

## Caveats

- **Data quality:** 3,737 transactions (31.1%, KES 5,022,531) are dated before the user's signup date and were excluded from all analysis. All value and activity figures are therefore conservative. The data engineering team should check how signup dates and transaction dates are recorded.
- **Uneven split:** group B had 114 more users than group A (51.9% vs 48.1%). The group make-up was the same, so this does not change the result, but the split should be checked before future tests.
- **Power:** about 1,493 users per group were needed to detect a lift of this size with 80% power. The test had 1,443 and 1,557, so it was just large enough.
- **Short-term measure:** the test measured onboarding conversion only, not whether the new users keep transacting. The KES impact assumes they behave like current active users, which should be confirmed in the first months after launch.
- **Incomplete month:** data ends on 13 June 2026, so June figures were not used for growth comparisons.
