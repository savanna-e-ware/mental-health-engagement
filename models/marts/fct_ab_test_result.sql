-- One row with the A/B test result for C4:
-- Did the reminder group reach a first session within 7 days more often than the no-reminder group?
-- Rates per group, difference, z-score, 95% confidence interval, and an SRM check (share in reminder group)

WITH per_group AS (
    SELECT
        test_group,
        COUNT(*)          AS n,
        SUM(activated_7d) AS x,
        AVG(activated_7d) AS rate
    FROM {{ ref('fct_ab_test_groups') }}
    GROUP BY test_group
),

pivoted AS (   -- one row: reminder (t) and no_reminder (c) side by side
    SELECT
        MAX(CASE WHEN test_group = 'reminder'    THEN n END)    AS n_t,
        MAX(CASE WHEN test_group = 'reminder'    THEN x END)    AS x_t,
        MAX(CASE WHEN test_group = 'reminder'    THEN rate END) AS rate_t,
        MAX(CASE WHEN test_group = 'no_reminder' THEN n END)    AS n_c,
        MAX(CASE WHEN test_group = 'no_reminder' THEN x END)    AS x_c,
        MAX(CASE WHEN test_group = 'no_reminder' THEN rate END) AS rate_c
    FROM per_group
),

calc AS (
    SELECT
        *,
        rate_t - rate_c                                           AS diff,
        (x_t + x_c) * 1.0 / (n_t + n_c)                           AS p_pool,           -- pooled rate, assumes no effect (for z)
        n_t * 1.0 / (n_t + n_c)                                   AS share_reminder,   -- SRM check: should be close to 0.5
        SQRT(rate_t * (1 - rate_t) / n_t + rate_c * (1 - rate_c) / n_c) AS se_diff     -- unpooled SE (for the CI)
    FROM pivoted
)

SELECT
    *,
    diff / SQRT(p_pool * (1 - p_pool) * (1.0 / n_t + 1.0 / n_c)) AS z_score,   -- |z| > 1.96 = significant at 5%
    diff - 1.96 * se_diff                                         AS ci_low,    -- 95% CI for the difference
    diff + 1.96 * se_diff                                         AS ci_high
FROM calc
