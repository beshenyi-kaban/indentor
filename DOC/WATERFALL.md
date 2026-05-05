# INDENTOR-2024-A Distribution Waterfall (Excerpt)

This document reproduces, in plain language, the relevant indenture
sections governing periodic distributions for trust INDENTOR-2024-A. The
COBOL programs under `PROGRAMS/` implement this waterfall.

## 1. Available Funds

For each Distribution Date, Available Funds equal the sum of:

  (a) Scheduled principal collections during the Collection Period;
  (b) Unscheduled principal (curtailments) and prepayments;
  (c) Interest collections, net of servicer-retained late fees;
  (d) Recoveries on previously charged-off loans;
  (e) Net liquidation proceeds; and
  (f) Reserve account amounts released pursuant to Section 6.04.

## 2. Order of Distribution

Available Funds are applied in the following order (Sections 5.01–5.07):

  i.    Trustee, master servicer, and backup servicer fees (Section 5.03)
  ii.   Senior class interest, in seniority order (Section 5.04)
  iii.  Senior class principal, per allocation rules (Section 5.05)
  iv.   Subordinate class interest (Section 5.06)
  v.    Subordinate class principal (Section 5.06)
  vi.   Reserve account top-up to target (Section 6.04)
  vii.  Residual to certificate holders (Section 5.07)

## 3. Performance Triggers (Section 7.02)

A "Trigger Event" exists on any Distribution Date if:

  (a) Pool Balance / Senior Note Balance is **less than** the OC
      Threshold (i.e., overcollateralization has eroded);
  (b) 60+ Day Delinquency Ratio exceeds the Delinquency Threshold; or
  (c) Cumulative Net Loss (since the Cut-off Date) divided by the
      Cut-off Pool Balance exceeds the Cumulative Loss Threshold.

A Trigger Event in effect on any Distribution Date causes the principal
allocation method to switch to fully sequential and disables the release
of subordinate principal. The Trigger Event status is **not latched**:
each Distribution Date is evaluated independently, and a clean cycle
restores the normal allocation.

## 4. Day Count

Fee accrual: ACT/360, exclusive of period end date.
Tranche interest accrual: per the day-count convention shown on the
class data sheet (typically 30/360 ISDA for fixed-rate, ACT/360 for
floating-rate). Leap-day handling for ACT/ACT (ISDA) follows the ISDA
2006 Definitions.

## 5. Rounding

Distributions are computed to 8 decimals at the tranche level and
rounded to the bond denomination using banker's rounding (HALF-EVEN).
Aggregate rounding differences are absorbed by the residual.
