      *>***************************************************************
      *> TRNCHMST - Tranche master. One record per class of notes.
      *>            VSAM KSDS, key = DEAL-CUSIP-PREFIX || TRNCH-CUSIP-SFX
      *>***************************************************************
       01  TRANCHE-MASTER-REC.
           05  TRNCH-DEAL-PREFIX       PIC X(06).
           05  TRNCH-CUSIP-SUFFIX      PIC X(03).
           05  TRNCH-CLASS-NAME        PIC X(08).
      *>     A1, A2, A3, M1, M2, B, IO, R, ...
           05  TRNCH-SENIORITY         PIC 9(02).
      *>     1 = most senior. Lower number paid first in waterfall.
           05  TRNCH-ORIG-FACE         PIC S9(13)V99 COMP-3.
           05  TRNCH-CURRENT-FACE      PIC S9(13)V99 COMP-3.
           05  TRNCH-COUPON-RATE       PIC S9(03)V9(07) COMP-3.
      *>     Annualized. Floating-rate tranches store the current fix.
           05  TRNCH-RATE-TYPE         PIC X(01).
      *>     F = Fixed, V = Floating (SOFR + spread)
           05  TRNCH-SPREAD-BP         PIC S9(05) COMP-3.
           05  TRNCH-DAY-COUNT         PIC X(08).
           05  TRNCH-INT-ACCRUED       PIC S9(13)V99 COMP-3.
           05  TRNCH-INT-SHORTFALL     PIC S9(13)V99 COMP-3.
      *>     Cumulative interest shortfall, carried with interest at the
      *>     tranche coupon rate (compounded each period per indenture).
           05  TRNCH-PRIN-PAID-CYCLE   PIC S9(13)V99 COMP-3.
           05  TRNCH-PRIN-PAID-CUM     PIC S9(13)V99 COMP-3.
           05  TRNCH-WRITEDOWN-CUM     PIC S9(13)V99 COMP-3.
           05  TRNCH-LAST-FACTOR       PIC S9V9(09) COMP-3.
           05  TRNCH-PAYDOWN-METHOD    PIC X(02).
      *>     SQ=Sequential, PR=Pro-rata
           05  TRNCH-LOCKOUT-PERIODS   PIC 9(03).
      *>     Periods before this tranche may receive principal.
           05  TRNCH-IS-IO             PIC X(01).
      *>     Y if interest-only strip; principal is notional only.
           05  FILLER                  PIC X(16).
