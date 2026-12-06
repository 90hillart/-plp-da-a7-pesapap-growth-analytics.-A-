# PesaPap Growth Analytics — Management Growth Memo

**To:** PesaPap Management and Growth Team  
**From:** Data Analysis Team  
**Subject:** Customer Growth, Transaction Performance and Onboarding Experiment  
**Reporting Period:** January–June 2026  
**Dataset:** Synthetic PesaPap dataset, random seed 77

---

## 1. Result

PesaPap recorded **KES 10,956,778 in valid post-signup transaction value** across 8,263 transactions from 2,716 active users.

The average transaction value was KES 1,326, with an average of 3.04 transactions per active user.

Monthly transaction value increased from KES 284,963 in January to a peak of KES 3,365,002 in May. Month-over-month growth was positive from February through May, although the growth rate slowed from 300.26% in February to 19.78% in May. June recorded KES 1,426,509, but the month is incomplete.

The onboarding experiment also showed a positive treatment effect:

- Group A conversion rate: 10.46% (151 of 1,443 users).
- Group B conversion rate: 13.81% (215 of 1,557 users).
- Absolute conversion lift: 3.34 percentage points.
- Relative conversion lift: 31.96%.
- Chi-square p-value: 0.005168.
- 95% confidence interval: 1.01 to 5.67 percentage points.

The result is statistically significant at the 5% level.

## 2. Impact

The transaction analysis demonstrates increasing transaction activity through May and establishes a measurable baseline for customer engagement and transaction value.

The experiment indicates that the simplified onboarding experience is associated with a higher conversion rate in the generated dataset.

The RFM and cohort analyses provide additional ways to identify valuable customers, customers at risk of disengagement and opportunities to improve retention.

However, the observed conversion improvement does not by itself establish additional revenue or profitability. The financial impact depends on transaction value, contribution margin and the cost of implementing the treatment.

## 3. Recommendation

Proceed with a controlled validation of the simplified onboarding experience rather than immediately implementing a full rollout.

The growth team should:

1. Validate the experiment assignment process and investigate the unequal group allocation.
2. Run a further experiment using a predetermined sample size and duration.
3. Monitor conversion, transaction frequency, average transaction value and customer retention.
4. Compare the financial value of additional conversions against implementation and operational costs.
5. Use RFM segments to prioritise retention campaigns for valuable and at-risk customers.
6. Monitor monthly transaction performance using complete observation periods.

If the conversion improvement is replicated and produces positive contribution margin, management can consider a wider rollout.

## 4. Caveats

- The analysis uses synthetic data generated with NumPy seed 77 and does not represent verified real-world PesaPap performance.
- Of the 12,000 generated transactions, 8,263 occurred after customer signup. The remaining 3,737 pre-signup transactions were flagged and excluded from behavioural analysis.
- The experiment groups were unequal: Group A contained 1,443 users and Group B contained 1,557 users. The allocation test returned p = 0.0374.
- County and acquisition-channel balance checks returned p-values of 0.6987 and 0.5758 respectively, showing no statistically significant differences in those tested distributions.
- January and June are incomplete observation periods. Their monthly transaction values should not be compared directly with complete months without accounting for the shorter observation periods.
- The experiment measures conversion, not profitability. Delivery or operational costs, contribution margin, average transaction value and customer retention require further assessment.
- The experiment should follow a predetermined duration and sample-size plan rather than stopping early when a favourable p-value appears.

---

**Overall conclusion:** PesaPap's generated data shows promising transaction growth and a statistically significant improvement in conversion for the simplified onboarding treatment. Further validation and financial assessment are necessary before a full rollout decision.