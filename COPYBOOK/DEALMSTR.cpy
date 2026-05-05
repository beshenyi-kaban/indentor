      *>***************************************************************
      *> DEALMSTR - Deal master record (one per securitization trust).
      *>            VSAM KSDS keyed on DEAL-CUSIP-PREFIX (6 bytes).
      *>***************************************************************
       01  DEAL-MASTER-REC.
           05  DEAL-CUSIP-PREFIX       PIC X(06).
           05  DEAL-NAME               PIC X(40).
           05  DEAL-CLOSING-DATE       PIC 9(08).
           05  DEAL-CUTOFF-DATE        PIC 9(08).
           05  DEAL-FIRST-PAY-DATE     PIC 9(08).
           05  DEAL-CCY                PIC X(03).
           05  DEAL-DAY-COUNT          PIC X(08).
      *>     ACT/360, ACT/365, 30/360, ACT/ACT
           05  DEAL-PAY-FREQ           PIC X(01).
      *>     M = Monthly, Q = Quarterly, S = Semi-annual
           05  DEAL-INITIAL-POOL-BAL   PIC S9(13)V99 COMP-3.
           05  DEAL-CURRENT-POOL-BAL   PIC S9(13)V99 COMP-3.
           05  DEAL-NUMBER-TRANCHES    PIC 9(02).
           05  DEAL-WATERFALL-TYPE     PIC X(02).
      *>     SQ=Sequential, PR=Pro-rata, SI=Shifting Interest
           05  DEAL-OC-THRESHOLD       PIC S9(03)V9(05) COMP-3.
      *>     Overcollateralization ratio. Indenture trip: pool/notes < OC.
           05  DEAL-DLQ-THRESHOLD      PIC S9(03)V9(05) COMP-3.
           05  DEAL-CUM-LOSS-THRESHLD  PIC S9(03)V9(05) COMP-3.
           05  DEAL-RESERVE-FLOOR-PCT  PIC S9(03)V9(05) COMP-3.
      *>     Reserve account floor as percent of INITIAL pool balance.
           05  DEAL-RESERVE-TARGET-PCT PIC S9(03)V9(05) COMP-3.
           05  DEAL-RESERVE-ACCT-BAL   PIC S9(13)V99 COMP-3.
           05  DEAL-TRIGGER-STATE      PIC X(01).
      *>     C = Clean, B = Breached (latching; never resets once set)
           05  DEAL-CYCLE-COUNTER      PIC 9(04).
           05  DEAL-LAST-DIST-DATE     PIC 9(08).
           05  FILLER                  PIC X(20).
