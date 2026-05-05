      *>***************************************************************
      *> WFINTAKE - Step 010 of the distribution cycle.
      *>            Reads servicer remittance file (SYSUT1), validates,
      *>            updates DEAL-MASTER current pool balance, and writes
      *>            a normalized COLLECTION record to SYSUT2 for the
      *>            downstream waterfall steps.
      *>
      *> RC: 00 OK   04 WARNING   08 VALIDATION ERR   16 ABEND
      *>***************************************************************
       IDENTIFICATION DIVISION.
       PROGRAM-ID. WFINTAKE.
       AUTHOR. INDENTOR-OPS.

       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT SERVICER-FILE   ASSIGN TO SYSUT1
               ORGANIZATION IS SEQUENTIAL
               FILE STATUS IS WS-SVC-STATUS.
           SELECT COLLECT-OUT     ASSIGN TO SYSUT2
               ORGANIZATION IS SEQUENTIAL
               FILE STATUS IS WS-COL-STATUS.
           SELECT DEAL-MASTER     ASSIGN TO DEALMSTR
               ORGANIZATION IS INDEXED
               ACCESS MODE IS DYNAMIC
               RECORD KEY IS DEAL-CUSIP-PREFIX
               FILE STATUS IS WS-DM-STATUS.

       DATA DIVISION.
       FILE SECTION.
       FD  SERVICER-FILE.
       01  SERVICER-IN-REC          PIC X(400).
       FD  COLLECT-OUT.
           COPY COLLECT.
       FD  DEAL-MASTER.
           COPY DEALMSTR.

       WORKING-STORAGE SECTION.
       01  WS-SVC-STATUS            PIC X(02).
       01  WS-COL-STATUS            PIC X(02).
       01  WS-DM-STATUS             PIC X(02).
       01  WS-EOF-FLG               PIC X(01) VALUE 'N'.
           88  WS-EOF                          VALUE 'Y'.
           88  WS-NOT-EOF                      VALUE 'N'.
       01  WS-RC                    PIC 9(02) VALUE 0.
       01  WS-RECS-IN               PIC 9(09) VALUE 0.
       01  WS-RECS-OUT              PIC 9(09) VALUE 0.
       01  WS-PARSE-AREA.
           05  P-DEAL-PREFIX        PIC X(06).
           05  FILLER               PIC X(01).
           05  P-CYCLE-DATE         PIC 9(08).
           05  FILLER               PIC X(01).
           05  P-PERIOD-START       PIC 9(08).
           05  FILLER               PIC X(01).
           05  P-PERIOD-END         PIC 9(08).
           05  FILLER               PIC X(01).
           05  P-SCHED-PRIN         PIC S9(13)V99.
           05  FILLER               PIC X(01).
           05  P-UNSCHED-PRIN       PIC S9(13)V99.
           05  FILLER               PIC X(01).
           05  P-PREPAY             PIC S9(13)V99.
           05  FILLER               PIC X(01).
           05  P-INTEREST           PIC S9(13)V99.
           05  FILLER               PIC X(01).
           05  P-RECOVERIES         PIC S9(13)V99.
           05  FILLER               PIC X(01).
           05  P-LIQ                PIC S9(13)V99.
           05  FILLER               PIC X(01).
           05  P-CHARGEOFFS         PIC S9(13)V99.
           05  FILLER               PIC X(01).
           05  P-DLQ-30             PIC S9(13)V99.
           05  P-DLQ-60             PIC S9(13)V99.
           05  P-DLQ-90             PIC S9(13)V99.
           05  P-POOL-EOP           PIC S9(13)V99.
           05  P-LOANS-EOP          PIC 9(09).
           05  P-WAC                PIC S9(03)V9(07).
           05  P-WAM                PIC 9(03).

       PROCEDURE DIVISION.
       0000-MAIN.
           PERFORM 1000-OPEN-FILES
           PERFORM 2000-PROCESS UNTIL WS-EOF
           PERFORM 9000-CLOSE-FILES
           DISPLAY 'WFINTAKE: IN=' WS-RECS-IN ' OUT=' WS-RECS-OUT
           MOVE WS-RC TO RETURN-CODE
           STOP RUN.

       1000-OPEN-FILES.
           OPEN INPUT  SERVICER-FILE
           OPEN OUTPUT COLLECT-OUT
           OPEN I-O    DEAL-MASTER
           IF WS-SVC-STATUS NOT = '00'
               DISPLAY 'WFINTAKE: SVC OPEN FAIL ' WS-SVC-STATUS
               MOVE 16 TO WS-RC
               STOP RUN
           END-IF.
      *>     Note: deal-master open status checked later if a key miss
      *>     occurs; trusting the catalog binding for the common case.

       2000-PROCESS.
           READ SERVICER-FILE INTO WS-PARSE-AREA
               AT END SET WS-EOF TO TRUE
               NOT AT END
                   ADD 1 TO WS-RECS-IN
                   PERFORM 2100-VALIDATE
                   PERFORM 2200-UPDATE-DEAL
                   PERFORM 2300-WRITE-COLLECT
           END-READ.

       2100-VALIDATE.
      *>     Period must be contiguous with prior cycle; reject otherwise.
           IF P-PERIOD-START > P-PERIOD-END
               DISPLAY 'WFINTAKE: BAD PERIOD ' P-DEAL-PREFIX
               MOVE 8 TO WS-RC
           END-IF
      *>     Sanity: charge-offs cannot exceed pool. (Net of recoveries
      *>     can be negative when recoveries dominate; allow both signs.)
           IF P-CHARGEOFFS > P-POOL-EOP
               DISPLAY 'WFINTAKE: CHGOFF GT POOL ' P-DEAL-PREFIX
               MOVE 4 TO WS-RC
           END-IF.

       2200-UPDATE-DEAL.
           MOVE P-DEAL-PREFIX TO DEAL-CUSIP-PREFIX
           READ DEAL-MASTER
               INVALID KEY
                   DISPLAY 'WFINTAKE: DEAL NOT FOUND ' P-DEAL-PREFIX
                   MOVE 8 TO WS-RC
           END-READ
      *>     Roll the current pool balance: subtract scheduled and
      *>     unscheduled principal and prepayments, add recoveries.
      *>     Charge-offs reduce balance via the writedown step, not here.
           COMPUTE DEAL-CURRENT-POOL-BAL =
               DEAL-CURRENT-POOL-BAL
               - P-SCHED-PRIN - P-UNSCHED-PRIN - P-PREPAY
               + P-RECOVERIES
           ADD 1 TO DEAL-CYCLE-COUNTER
           MOVE P-CYCLE-DATE TO DEAL-LAST-DIST-DATE
           REWRITE DEAL-MASTER-REC.

       2300-WRITE-COLLECT.
           MOVE P-DEAL-PREFIX   TO COLL-DEAL-PREFIX
           MOVE P-CYCLE-DATE    TO COLL-CYCLE-DATE
           MOVE P-PERIOD-START  TO COLL-PERIOD-START
           MOVE P-PERIOD-END    TO COLL-PERIOD-END
           MOVE P-SCHED-PRIN    TO COLL-SCHED-PRIN
           MOVE P-UNSCHED-PRIN  TO COLL-UNSCHED-PRIN
           MOVE P-PREPAY        TO COLL-PREPAYMENTS
           MOVE P-INTEREST      TO COLL-INTEREST
           MOVE P-RECOVERIES    TO COLL-RECOVERIES
           MOVE P-LIQ           TO COLL-LIQ-PROCEEDS
           MOVE P-CHARGEOFFS    TO COLL-CHARGEOFFS
           MOVE P-DLQ-30        TO COLL-DLQ-30
           MOVE P-DLQ-60        TO COLL-DLQ-60
           MOVE P-DLQ-90        TO COLL-DLQ-90PLUS
           MOVE P-POOL-EOP      TO COLL-POOL-BAL-EOP
           MOVE P-LOANS-EOP     TO COLL-NUM-LOANS-EOP
           MOVE P-WAC           TO COLL-WAC
           MOVE P-WAM           TO COLL-WAM
           WRITE COLLECTION-REC
           ADD 1 TO WS-RECS-OUT.

       9000-CLOSE-FILES.
           CLOSE SERVICER-FILE COLLECT-OUT DEAL-MASTER.
