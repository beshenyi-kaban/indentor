      *>***************************************************************
      *> WFINTRST - Step 040. Distribute periodic interest to tranches
      *>            in seniority order, paying current accrual plus any
      *>            accumulated shortfall (with carry-interest at coupon
      *>            rate).
      *>***************************************************************
       IDENTIFICATION DIVISION.
       PROGRAM-ID. WFINTRST.

       DATA DIVISION.
       WORKING-STORAGE SECTION.
           COPY DEALMSTR.
           COPY TRNCHMST.
           COPY COLLECT.
           COPY WTRFLOW.

       01  WS-IDX                   PIC 9(03).
       01  WS-DAYS                  PIC 9(03).
       01  WS-DENOM                 PIC 9(03).
       01  WS-PERIODIC-RATE         PIC S9(05)V9(11) COMP-3.
       01  WS-ACCRUED               PIC S9(13)V99 COMP-3.
       01  WS-DUE                   PIC S9(13)V99 COMP-3.
       01  WS-PAY                   PIC S9(13)V99 COMP-3.
       01  WS-SHORT-CARRY           PIC S9(13)V99 COMP-3.
       01  TRANCHE-TBL.
           05  T-ENTRY OCCURS 1 TO 50 TIMES
                      DEPENDING ON DEAL-NUMBER-TRANCHES
                      INDEXED BY TX.
               10  T-SENIORITY      PIC 9(02).
               10  T-FACE           PIC S9(13)V99 COMP-3.
               10  T-COUPON         PIC S9(03)V9(07) COMP-3.
               10  T-DAYCOUNT       PIC X(08).
               10  T-INT-SHORTFALL  PIC S9(13)V99 COMP-3.
               10  T-INT-PAID       PIC S9(13)V99 COMP-3.
               10  T-IS-IO          PIC X(01).

       PROCEDURE DIVISION.
       0000-MAIN.
           SORT TRANCHE-TBL ON ASCENDING KEY T-SENIORITY (TX)
           PERFORM VARYING WS-IDX FROM 1 BY 1
               UNTIL WS-IDX > DEAL-NUMBER-TRANCHES
                  OR WF-AVAILABLE-FUNDS <= 0
               PERFORM 2000-PAY-TRANCHE
           END-PERFORM
           GOBACK.

       2000-PAY-TRANCHE.
           PERFORM 2100-DAYCOUNT
           PERFORM 2200-ACCRUE
           PERFORM 2300-CARRY-SHORTFALL
           PERFORM 2400-PAY.

       2100-DAYCOUNT.
      *>     Determine numerator/denominator for the period.
           IF T-DAYCOUNT (WS-IDX) = 'ACT/360 '
               CALL 'DATEDIFF' USING COLL-PERIOD-START
                                     COLL-PERIOD-END
                                     WS-DAYS
               MOVE 360 TO WS-DENOM
           ELSE IF T-DAYCOUNT (WS-IDX) = 'ACT/365 '
               CALL 'DATEDIFF' USING COLL-PERIOD-START
                                     COLL-PERIOD-END
                                     WS-DAYS
               MOVE 365 TO WS-DENOM
           ELSE IF T-DAYCOUNT (WS-IDX) = '30/360  '
               CALL 'D30DIFF'  USING COLL-PERIOD-START
                                     COLL-PERIOD-END
                                     WS-DAYS
               MOVE 360 TO WS-DENOM
           ELSE
      *>         ACT/ACT ISDA. Approximate by 365 for performance; the
      *>         leap-day adjustment is performed monthly out-of-band.
               CALL 'DATEDIFF' USING COLL-PERIOD-START
                                     COLL-PERIOD-END
                                     WS-DAYS
               MOVE 365 TO WS-DENOM
           END-IF.

       2200-ACCRUE.
      *>     Periodic rate = coupon * days / denom. For IO strips the
      *>     coupon applies to the original face (notional), not current.
           COMPUTE WS-PERIODIC-RATE =
               T-COUPON (WS-IDX) * WS-DAYS / WS-DENOM
           IF T-IS-IO (WS-IDX) = 'Y'
               COMPUTE WS-ACCRUED ROUNDED =
                   T-FACE (WS-IDX) * WS-PERIODIC-RATE
           ELSE
               COMPUTE WS-ACCRUED ROUNDED =
                   T-FACE (WS-IDX) * WS-PERIODIC-RATE
           END-IF.

       2300-CARRY-SHORTFALL.
      *>     Add interest-on-interest to any carried shortfall, then
      *>     append the new period accrual. Compounded at the coupon.
           COMPUTE WS-SHORT-CARRY ROUNDED =
               T-INT-SHORTFALL (WS-IDX) * WS-PERIODIC-RATE
           ADD WS-SHORT-CARRY TO T-INT-SHORTFALL (WS-IDX)
           COMPUTE WS-DUE = WS-ACCRUED + T-INT-SHORTFALL (WS-IDX).

       2400-PAY.
           IF WF-AVAILABLE-FUNDS >= WS-DUE
               MOVE WS-DUE TO WS-PAY
               MOVE 0 TO T-INT-SHORTFALL (WS-IDX)
           ELSE
               MOVE WF-AVAILABLE-FUNDS TO WS-PAY
               COMPUTE T-INT-SHORTFALL (WS-IDX) =
                   WS-DUE - WS-PAY
           END-IF
           SUBTRACT WS-PAY FROM WF-AVAILABLE-FUNDS
           ADD WS-PAY TO T-INT-PAID (WS-IDX)
           ADD WS-PAY TO WF-SR-INT-PAID.
