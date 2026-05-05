      *>***************************************************************
      *> WFTRIGGR - Step 030. Evaluate performance triggers.
      *>
      *>   OC test:        pool / sum(senior notes) >= OC threshold
      *>   Delinquency:    DLQ60+ / pool < DLQ threshold
      *>   Cumulative loss: cum charge-offs / cutoff pool < loss threshold
      *>
      *> A breach in any one trigger sets the deal trigger state to 'B',
      *> which switches principal allocation to fully sequential and
      *> blocks subordinate principal until cured.
      *>***************************************************************
       IDENTIFICATION DIVISION.
       PROGRAM-ID. WFTRIGGR.

       DATA DIVISION.
       WORKING-STORAGE SECTION.
           COPY DEALMSTR.
           COPY TRNCHMST.
           COPY COLLECT.
           COPY WTRFLOW.

       01  WS-SENIOR-NOTE-BAL       PIC S9(13)V99 COMP-3 VALUE 0.
       01  WS-OC-RATIO              PIC S9(05)V9(07) COMP-3.
       01  WS-DLQ-RATIO             PIC S9(05)V9(07) COMP-3.
       01  WS-LOSS-RATIO            PIC S9(05)V9(07) COMP-3.
       01  WS-CUM-CHARGEOFFS        PIC S9(13)V99 COMP-3.
       01  WS-IDX                   PIC 9(03).
       01  TRANCHE-TBL.
           05  TRNCH-ENTRY OCCURS 1 TO 50 TIMES
                          DEPENDING ON DEAL-NUMBER-TRANCHES.
               10  T-SENIORITY      PIC 9(02).
               10  T-FACE           PIC S9(13)V99 COMP-3.
               10  T-IS-IO          PIC X(01).

       PROCEDURE DIVISION.
       0000-MAIN.
           PERFORM 1000-SUM-SENIOR
           PERFORM 2000-OC-TEST
           PERFORM 3000-DLQ-TEST
           PERFORM 4000-LOSS-TEST
           PERFORM 5000-LATCH
           GOBACK.

       1000-SUM-SENIOR.
           MOVE 0 TO WS-SENIOR-NOTE-BAL
      *>     Senior = seniority 1..3 inclusive. Mezzanine and below are
      *>     excluded from the OC ratio numerator. IO strips never count.
           PERFORM VARYING WS-IDX FROM 1 BY 1
               UNTIL WS-IDX > DEAL-NUMBER-TRANCHES
               IF T-SENIORITY (WS-IDX) <= 3
                   IF T-IS-IO (WS-IDX) NOT = 'Y'
                       ADD T-FACE (WS-IDX) TO WS-SENIOR-NOTE-BAL
                   END-IF
               END-IF
           END-PERFORM.

       2000-OC-TEST.
           IF WS-SENIOR-NOTE-BAL = 0
               MOVE 'N' TO WF-OC-BREACH-FLG
           ELSE
               COMPUTE WS-OC-RATIO =
                   DEAL-CURRENT-POOL-BAL / WS-SENIOR-NOTE-BAL
               IF WS-OC-RATIO >= DEAL-OC-THRESHOLD
                   MOVE 'Y' TO WF-OC-BREACH-FLG
                   DISPLAY 'WFTRIGGR: OC BREACH ' WS-OC-RATIO
               ELSE
                   MOVE 'N' TO WF-OC-BREACH-FLG
               END-IF
           END-IF.

       3000-DLQ-TEST.
           IF DEAL-CURRENT-POOL-BAL = 0
               MOVE 'N' TO WF-DLQ-BREACH-FLG
           ELSE
               COMPUTE WS-DLQ-RATIO =
                   COLL-DLQ-60 / DEAL-CURRENT-POOL-BAL
      *>         60+ DPD includes the 60-bucket plus the 90+ bucket.
               IF WS-DLQ-RATIO > DEAL-DLQ-THRESHOLD
                   MOVE 'Y' TO WF-DLQ-BREACH-FLG
               ELSE
                   MOVE 'N' TO WF-DLQ-BREACH-FLG
               END-IF
           END-IF.

       4000-LOSS-TEST.
      *>     Cumulative-loss test compares cum net charge-offs against
      *>     the cut-off pool balance, not the current pool balance.
           ADD COLL-CHARGEOFFS TO WS-CUM-CHARGEOFFS
           IF DEAL-INITIAL-POOL-BAL = 0
               MOVE 'N' TO WF-LOSS-BREACH-FLG
           ELSE
               COMPUTE WS-LOSS-RATIO =
                   WS-CUM-CHARGEOFFS / DEAL-INITIAL-POOL-BAL
               IF WS-LOSS-RATIO > DEAL-CUM-LOSS-THRESHLD
                   MOVE 'Y' TO WF-LOSS-BREACH-FLG
               ELSE
                   MOVE 'N' TO WF-LOSS-BREACH-FLG
               END-IF
           END-IF.

       5000-LATCH.
      *>     If any trigger breached, raise the aggregate breach flag.
      *>     The latched deal-level state is updated by WFGLPOST after
      *>     the cycle is journalled (so that a clean cycle can clear
      *>     the latch where the indenture permits).
           IF WF-OC-BREACH-FLG = 'Y'
              OR WF-DLQ-BREACH-FLG = 'Y'
              OR WF-LOSS-BREACH-FLG = 'Y'
               MOVE 'Y' TO WF-ANY-BREACH-FLG
           ELSE
               MOVE 'N' TO WF-ANY-BREACH-FLG
           END-IF.
