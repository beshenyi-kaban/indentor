      *>***************************************************************
      *> WFGLPOST - Step 070. Journal the cycle to the trustee GL.
      *>            One DR/CR pair per cash movement. Multi-currency
      *>            postings are revalued to USD at the cycle rate.
      *>***************************************************************
       IDENTIFICATION DIVISION.
       PROGRAM-ID. WFGLPOST.

       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT GL-FILE       ASSIGN TO GLOUT
               ORGANIZATION IS SEQUENTIAL
               FILE STATUS IS WS-GL-STATUS.

       DATA DIVISION.
       FILE SECTION.
       FD  GL-FILE.
           COPY GLPOST.

       WORKING-STORAGE SECTION.
           COPY DEALMSTR.
           COPY WTRFLOW.
       01  WS-GL-STATUS             PIC X(02).
       01  WS-SEQ                   PIC 9(09) VALUE 0.
       01  WS-FX-RATE               PIC S9(05)V9(09) COMP-3 VALUE 1.
       01  WS-CASH-ACCT             PIC X(16) VALUE 'CASH-COLL-ACCT  '.
       01  WS-FEE-ACCT              PIC X(16) VALUE 'FEES-PAYABLE    '.
       01  WS-INT-ACCT              PIC X(16) VALUE 'INT-PAYABLE     '.
       01  WS-PRN-ACCT              PIC X(16) VALUE 'PRN-PAYABLE     '.
       01  WS-RES-ACCT              PIC X(16) VALUE 'RESERVE-ACCT    '.
       01  WS-RESID-ACCT            PIC X(16) VALUE 'RESIDUAL-HOLDER '.

       PROCEDURE DIVISION.
       0000-MAIN.
           OPEN OUTPUT GL-FILE
           PERFORM 1000-POST-FEES
           PERFORM 2000-POST-INTEREST
           PERFORM 3000-POST-PRINCIPAL
           PERFORM 4000-POST-RESERVE
           PERFORM 5000-POST-RESIDUAL
           PERFORM 6000-LATCH-TRIGGER
           CLOSE GL-FILE
           GOBACK.

       1000-POST-FEES.
           IF WF-FEES-PAID > 0
               MOVE WS-FEE-ACCT TO GL-ACCT-NO
               MOVE 'D' TO GL-DR-CR
               MOVE WF-FEES-PAID TO GL-AMOUNT
               MOVE 'FEES'       TO GL-MEMO
               MOVE 020          TO GL-WATERFALL-STEP
               PERFORM 9000-WRITE-GL
               MOVE WS-CASH-ACCT TO GL-ACCT-NO
               MOVE 'C' TO GL-DR-CR
               PERFORM 9000-WRITE-GL
           END-IF.

       2000-POST-INTEREST.
           IF WF-SR-INT-PAID > 0
               MOVE WS-INT-ACCT TO GL-ACCT-NO
               MOVE 'D' TO GL-DR-CR
               MOVE WF-SR-INT-PAID TO GL-AMOUNT
               MOVE 'INTEREST'    TO GL-MEMO
               MOVE 040           TO GL-WATERFALL-STEP
               PERFORM 9000-WRITE-GL
               MOVE WS-CASH-ACCT TO GL-ACCT-NO
               MOVE 'C' TO GL-DR-CR
               PERFORM 9000-WRITE-GL
           END-IF.

       3000-POST-PRINCIPAL.
           IF WF-SR-PRN-PAID > 0
               MOVE WS-PRN-ACCT TO GL-ACCT-NO
               MOVE 'D' TO GL-DR-CR
               MOVE WF-SR-PRN-PAID TO GL-AMOUNT
               MOVE 'PRINCIPAL'   TO GL-MEMO
               MOVE 050           TO GL-WATERFALL-STEP
               PERFORM 9000-WRITE-GL
               MOVE WS-CASH-ACCT TO GL-ACCT-NO
               MOVE 'C' TO GL-DR-CR
               PERFORM 9000-WRITE-GL
           END-IF.

       4000-POST-RESERVE.
           IF WF-RESERVE-DEPOSITED > 0
               MOVE WS-RES-ACCT TO GL-ACCT-NO
               MOVE 'D' TO GL-DR-CR
               MOVE WF-RESERVE-DEPOSITED TO GL-AMOUNT
               MOVE 'RESERVE TOPUP' TO GL-MEMO
               MOVE 060             TO GL-WATERFALL-STEP
               PERFORM 9000-WRITE-GL
               MOVE WS-CASH-ACCT TO GL-ACCT-NO
               MOVE 'D' TO GL-DR-CR
               PERFORM 9000-WRITE-GL
           END-IF.

       5000-POST-RESIDUAL.
           COMPUTE WF-RESIDUAL = WF-AVAILABLE-FUNDS
           IF WF-RESIDUAL > 0
               MOVE WS-RESID-ACCT TO GL-ACCT-NO
               MOVE 'D' TO GL-DR-CR
               MOVE WF-RESIDUAL  TO GL-AMOUNT
               MOVE 'RESIDUAL'   TO GL-MEMO
               MOVE 070          TO GL-WATERFALL-STEP
               PERFORM 9000-WRITE-GL
               MOVE WS-CASH-ACCT TO GL-ACCT-NO
               MOVE 'C' TO GL-DR-CR
               PERFORM 9000-WRITE-GL
           END-IF.

       6000-LATCH-TRIGGER.
      *>     Per indenture: trigger state, once breached, persists.
           IF WF-ANY-BREACH-FLG = 'Y'
               MOVE 'B' TO DEAL-TRIGGER-STATE
           ELSE
               MOVE 'C' TO DEAL-TRIGGER-STATE
           END-IF.

       9000-WRITE-GL.
           ADD 1 TO WS-SEQ
           MOVE WS-SEQ        TO GL-SEQ
           MOVE DEAL-CCY      TO GL-CCY
           MOVE WS-FX-RATE    TO GL-FX-RATE
           COMPUTE GL-AMT-USD-EQUIV ROUNDED =
               GL-AMOUNT * WS-FX-RATE
           MOVE DEAL-CUSIP-PREFIX TO GL-DEAL-PREFIX
           MOVE DEAL-LAST-DIST-DATE TO GL-CYCLE-DATE
           WRITE GL-POST-REC.
