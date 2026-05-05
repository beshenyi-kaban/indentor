      *>***************************************************************
      *> WFFEES  - Step 020. Compute periodic fees and deduct from the
      *>           available funds bucket BEFORE senior interest.
      *>
      *> Fee schedule (per indenture, INDENTOR-2024-A as reference):
      *>   - Trustee fee:        2.5 bp p.a. on current pool balance
      *>   - Master servicer:    25  bp p.a. on current pool balance
      *>   - Backup servicer:    flat USD 1,500 / period (cap 18,000/yr)
      *>
      *> Day count for fee accrual is ACT/360 regardless of deal day count
      *> (per Section 5.03 of the indenture).
      *>***************************************************************
       IDENTIFICATION DIVISION.
       PROGRAM-ID. WFFEES.

       DATA DIVISION.
       WORKING-STORAGE SECTION.
           COPY DEALMSTR.
           COPY COLLECT.
           COPY WTRFLOW.
       01  WS-DAYS-IN-PERIOD        PIC 9(03).
       01  WS-TRUSTEE-BP            PIC S9(05) COMP-3 VALUE +25.
      *>     2.5 bp expressed in tenths of a basis point (25 = 2.5 bp).
       01  WS-MS-BP                 PIC S9(05) COMP-3 VALUE +25.
       01  WS-BACKUP-FEE            PIC S9(09)V99 COMP-3 VALUE 1500.00.
       01  WS-BACKUP-CAP-YEAR       PIC S9(09)V99 COMP-3 VALUE 18000.00.
       01  WS-BACKUP-PAID-YTD       PIC S9(09)V99 COMP-3 VALUE 0.
       01  WS-FEE-AMT               PIC S9(13)V99 COMP-3.
       01  WS-CALC                  PIC S9(15)V9(06) COMP-3.

       PROCEDURE DIVISION.
       0000-MAIN.
           PERFORM 1000-DAYS-IN-PERIOD
           PERFORM 2000-TRUSTEE-FEE
           PERFORM 3000-MASTER-SERVICER-FEE
           PERFORM 4000-BACKUP-SERVICER-FEE
           DISPLAY 'WFFEES: TOTAL ' WF-FEES-PAID
           GOBACK.

       1000-DAYS-IN-PERIOD.
      *>     ACT/360 numerator: actual day count between PERIOD-START
      *>     and PERIOD-END inclusive. For monthly cycles this is ~30.
           CALL 'DATEDIFF' USING COLL-PERIOD-START
                                 COLL-PERIOD-END
                                 WS-DAYS-IN-PERIOD.

       2000-TRUSTEE-FEE.
      *>     Trustee fee = pool * 2.5bp * days/360.
           COMPUTE WS-CALC =
               (DEAL-CURRENT-POOL-BAL * WS-TRUSTEE-BP)
               / WF-BP-DIVISOR
               * WS-DAYS-IN-PERIOD
               / WF-DAYS-IN-YEAR-360
           PERFORM 8000-ROUND
           ADD WS-FEE-AMT TO WF-FEES-PAID
           SUBTRACT WS-FEE-AMT FROM WF-AVAILABLE-FUNDS.

       3000-MASTER-SERVICER-FEE.
      *>     Master servicer fee = pool * 25bp * days/360.
           COMPUTE WS-CALC =
               DEAL-CURRENT-POOL-BAL * WS-MS-BP
               / WF-BP-DIVISOR
               * WS-DAYS-IN-PERIOD
               / WF-DAYS-IN-YEAR-360
           PERFORM 8000-ROUND
           ADD WS-FEE-AMT TO WF-FEES-PAID
           SUBTRACT WS-FEE-AMT FROM WF-AVAILABLE-FUNDS.

       4000-BACKUP-SERVICER-FEE.
      *>     Flat fee, capped at USD 18,000 per calendar year.
           IF WS-BACKUP-PAID-YTD + WS-BACKUP-FEE > WS-BACKUP-CAP-YEAR
               COMPUTE WS-FEE-AMT =
                   WS-BACKUP-CAP-YEAR - WS-BACKUP-PAID-YTD
           ELSE
               MOVE WS-BACKUP-FEE TO WS-FEE-AMT
           END-IF
           ADD WS-FEE-AMT TO WS-BACKUP-PAID-YTD
           ADD WS-FEE-AMT TO WF-FEES-PAID
           SUBTRACT WS-FEE-AMT FROM WF-AVAILABLE-FUNDS.

       8000-ROUND.
      *>     Half-up rounding to USD 0.01. WS-CALC carries 6 decimals.
           IF WF-ROUNDING-MODE = 'HU'
               COMPUTE WS-FEE-AMT ROUNDED = WS-CALC
           ELSE
               MOVE WS-CALC TO WS-FEE-AMT
           END-IF.
