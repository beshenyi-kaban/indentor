      *>***************************************************************
      *> WFRESRV - Step 060. Reserve account top-up and release.
      *>
      *> Mechanics per indenture Section 6.04:
      *>   target = max(floor_pct * INITIAL_pool, target_pct * CURRENT_pool)
      *>   if reserve_balance < target then top up from available funds
      *>   if reserve_balance > target then release excess to residual
      *>
      *> The reserve floor is a hard floor: the reserve is never released
      *> below floor_pct * INITIAL_pool until the deal is paid in full.
      *>***************************************************************
       IDENTIFICATION DIVISION.
       PROGRAM-ID. WFRESRV.

       DATA DIVISION.
       WORKING-STORAGE SECTION.
           COPY DEALMSTR.
           COPY WTRFLOW.
       01  WS-FLOOR                 PIC S9(13)V99 COMP-3.
       01  WS-TARGET-PCT            PIC S9(13)V99 COMP-3.
       01  WS-TARGET                PIC S9(13)V99 COMP-3.
       01  WS-NEED                  PIC S9(13)V99 COMP-3.
       01  WS-RELEASE               PIC S9(13)V99 COMP-3.

       PROCEDURE DIVISION.
       0000-MAIN.
           COMPUTE WS-FLOOR ROUNDED =
               DEAL-INITIAL-POOL-BAL * DEAL-RESERVE-FLOOR-PCT
           COMPUTE WS-TARGET-PCT ROUNDED =
               DEAL-CURRENT-POOL-BAL * DEAL-RESERVE-TARGET-PCT
           IF WS-FLOOR > WS-TARGET-PCT
               MOVE WS-FLOOR TO WS-TARGET
           ELSE
               MOVE WS-TARGET-PCT TO WS-TARGET
           END-IF
           IF DEAL-RESERVE-ACCT-BAL < WS-TARGET
               PERFORM 2000-TOPUP
           ELSE
               PERFORM 3000-RELEASE
           END-IF
           GOBACK.

       2000-TOPUP.
           COMPUTE WS-NEED = WS-TARGET - DEAL-RESERVE-ACCT-BAL
           IF WS-NEED > WF-AVAILABLE-FUNDS
               MOVE WF-AVAILABLE-FUNDS TO WS-NEED
           END-IF
           ADD WS-NEED TO DEAL-RESERVE-ACCT-BAL
           ADD WS-NEED TO WF-RESERVE-DEPOSITED
           SUBTRACT WS-NEED FROM WF-AVAILABLE-FUNDS.

       3000-RELEASE.
      *>     Release excess above target back into available funds for
      *>     residual distribution. Never breach the floor.
           COMPUTE WS-RELEASE = DEAL-RESERVE-ACCT-BAL - WS-TARGET
           IF DEAL-RESERVE-ACCT-BAL - WS-RELEASE < WS-FLOOR
               COMPUTE WS-RELEASE = DEAL-RESERVE-ACCT-BAL - WS-FLOOR
           END-IF
           SUBTRACT WS-RELEASE FROM DEAL-RESERVE-ACCT-BAL
           ADD WS-RELEASE TO WF-AVAILABLE-FUNDS.
