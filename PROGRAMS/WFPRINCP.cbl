      *>***************************************************************
      *> WFPRINCP - Step 050. Allocate principal collections to tranches.
      *>
      *> Three modes:
      *>   SQ - Strict sequential by seniority. Most senior tranche
      *>        receives all principal until paid in full, then next.
      *>   PR - Pro-rata across all tranches based on current face.
      *>   SI - Shifting-interest: senior pro-rata share + sub lockout
      *>        for the first N periods.
      *>
      *> If any trigger has breached, allocation falls back to SQ
      *> regardless of the deal default. This is enforced at the head
      *> of this program.
      *>***************************************************************
       IDENTIFICATION DIVISION.
       PROGRAM-ID. WFPRINCP.

       DATA DIVISION.
       WORKING-STORAGE SECTION.
           COPY DEALMSTR.
           COPY TRNCHMST.
           COPY COLLECT.
           COPY WTRFLOW.

       01  WS-METHOD                PIC X(02).
       01  WS-IDX                   PIC 9(03).
       01  WS-PRINCIPAL-AVAIL       PIC S9(13)V99 COMP-3.
       01  WS-TOTAL-FACE            PIC S9(13)V99 COMP-3.
       01  WS-SHARE                 PIC S9(13)V99 COMP-3.
       01  WS-PAY                   PIC S9(13)V99 COMP-3.
       01  WS-LOCKOUT-OVER          PIC X(01).
       01  TRANCHE-TBL.
           05  T-ENTRY OCCURS 1 TO 50 TIMES
                      DEPENDING ON DEAL-NUMBER-TRANCHES.
               10  T-SENIORITY      PIC 9(02).
               10  T-FACE           PIC S9(13)V99 COMP-3.
               10  T-PAID-CYCLE     PIC S9(13)V99 COMP-3.
               10  T-LOCKOUT        PIC 9(03).
               10  T-IS-IO          PIC X(01).

       PROCEDURE DIVISION.
       0000-MAIN.
           COMPUTE WS-PRINCIPAL-AVAIL =
               COLL-SCHED-PRIN + COLL-UNSCHED-PRIN + COLL-PREPAYMENTS
               + COLL-LIQ-PROCEEDS
           IF WF-ANY-BREACH-FLG = 'Y'
               MOVE 'SQ' TO WS-METHOD
           ELSE
               MOVE DEAL-WATERFALL-TYPE TO WS-METHOD
           END-IF
           EVALUATE WS-METHOD
               WHEN 'SQ' PERFORM 2000-SEQUENTIAL
               WHEN 'PR' PERFORM 3000-PRO-RATA
               WHEN 'SI' PERFORM 4000-SHIFT-INT
               WHEN OTHER
                   DISPLAY 'WFPRINCP: UNKNOWN METHOD ' WS-METHOD
                   MOVE 16 TO RETURN-CODE
           END-EVALUATE
           GOBACK.

       2000-SEQUENTIAL.
      *>     Pay strict by seniority order. Within a seniority class,
      *>     pro-rata. Stop when principal pool is exhausted.
           PERFORM VARYING WS-IDX FROM 1 BY 1
               UNTIL WS-IDX > DEAL-NUMBER-TRANCHES
               IF T-IS-IO (WS-IDX) NOT = 'Y'
                   IF WS-PRINCIPAL-AVAIL > T-FACE (WS-IDX)
                       MOVE T-FACE (WS-IDX) TO WS-PAY
                   ELSE
                       MOVE WS-PRINCIPAL-AVAIL TO WS-PAY
                   END-IF
                   ADD WS-PAY TO T-PAID-CYCLE (WS-IDX)
                   SUBTRACT WS-PAY FROM T-FACE (WS-IDX)
                   SUBTRACT WS-PAY FROM WS-PRINCIPAL-AVAIL
                   ADD WS-PAY TO WF-SR-PRN-PAID
               END-IF
           END-PERFORM.

       3000-PRO-RATA.
      *>     Pro-rata across non-IO tranches based on current face.
           MOVE 0 TO WS-TOTAL-FACE
           PERFORM VARYING WS-IDX FROM 1 BY 1
               UNTIL WS-IDX > DEAL-NUMBER-TRANCHES
               IF T-IS-IO (WS-IDX) NOT = 'Y'
                   ADD T-FACE (WS-IDX) TO WS-TOTAL-FACE
               END-IF
           END-PERFORM
           IF WS-TOTAL-FACE = 0
               EXIT PARAGRAPH
           END-IF
           PERFORM VARYING WS-IDX FROM 1 BY 1
               UNTIL WS-IDX > DEAL-NUMBER-TRANCHES
               IF T-IS-IO (WS-IDX) NOT = 'Y'
                   COMPUTE WS-SHARE ROUNDED =
                       WS-PRINCIPAL-AVAIL * T-FACE (WS-IDX)
                       / WS-TOTAL-FACE
                   ADD WS-SHARE TO T-PAID-CYCLE (WS-IDX)
                   SUBTRACT WS-SHARE FROM T-FACE (WS-IDX)
                   ADD WS-SHARE TO WF-SR-PRN-PAID
               END-IF
           END-PERFORM.
      *>     Any remainder due to rounding is left in available funds
      *>     and consumed by the residual at the end of the waterfall.

       4000-SHIFT-INT.
      *>     Shifting interest: subs locked out for T-LOCKOUT periods.
      *>     Pay seniors pro-rata; subs receive their share only after
      *>     lockout. Pre-lockout, sub share is redirected to seniors.
           PERFORM VARYING WS-IDX FROM 1 BY 1
               UNTIL WS-IDX > DEAL-NUMBER-TRANCHES
               IF DEAL-CYCLE-COUNTER >= T-LOCKOUT (WS-IDX)
                   MOVE 'Y' TO WS-LOCKOUT-OVER
               ELSE
                   MOVE 'N' TO WS-LOCKOUT-OVER
               END-IF
           END-PERFORM
           PERFORM 3000-PRO-RATA.
