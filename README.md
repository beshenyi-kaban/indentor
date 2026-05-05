# INDENTOR

Bond Paying Agent / Waterfall Distribution Engine for asset-backed and
mortgage-backed securitizations (ABS / RMBS / CMO / REMIC).

INDENTOR runs the periodic remittance cycle for a structured-finance trust:
it ingests collections from the master servicer, applies the indenture
waterfall (fees, senior interest, principal allocation, subordinate
interest, reserve account, residual), evaluates performance triggers, and
posts the resulting cash movements to the trustee general ledger.

## Scope

| Step | Program     | Description                                          |
|------|-------------|------------------------------------------------------|
| 010  | WFINTAKE    | Collection report intake (servicer remittance file)  |
| 020  | WFFEES      | Trustee, master servicer, backup servicer fees       |
| 030  | WFTRIGGR    | OC, delinquency, cumulative-loss trigger evaluation  |
| 040  | WFINTRST    | Periodic interest distribution by tranche seniority  |
| 050  | WFPRINCP    | Principal allocation (sequential / pro-rata / shift) |
| 060  | WFRESRV     | Reserve account top-up & release                     |
| 070  | WFGLPOST    | Trustee GL posting (double-entry, multi-CCY)         |

## Day-Count and Rounding

INDENTOR supports ACT/360, ACT/365F, 30/360 (US/ISDA) and ACT/ACT (ISDA).
Rounding follows the indenture: amounts are computed at the tranche level
to 8 decimals and rounded to the bond denomination (typically USD 0.01,
GBP 0.01, JPY 1) using HALF-UP banker's convention.

## Triggers

Three trigger families are evaluated each period:

* **OC test** — pool balance vs. note balance ratio
* **Delinquency** — 60+ DPD as % of pool
* **Cumulative loss** — net charge-offs vs. cut-off pool balance

Trigger breach switches the principal waterfall from pro-rata (Group I+II)
to fully sequential and disables the subordinate principal release.

## Files

```
JCL/         Job control for nightly distribution cycle
COPYBOOK/    Record layouts (deal master, tranche, collections, GL)
PROGRAMS/    COBOL source (IBM Enterprise COBOL 6.3)
SAMPLE/      Test deal: INDENTOR-2024-A, 4 tranches, sequential pay
DOC/         Indenture excerpt and waterfall specification
```

## Build

```
cobc -x -free -O2 PROGRAMS/WFINTAKE.cbl -o bin/wfintake
cobc -x -free -O2 PROGRAMS/WFFEES.cbl   -o bin/wffees
...
```

Tested under GnuCOBOL 3.2 and IBM Enterprise COBOL 6.3 (z/OS 2.5).

## License

Internal — Trustee Operations.
