      *>***************************************************************
      *> GLPOST - Trustee general ledger posting record. Double-entry.
      *>          One pair of records (DR / CR) per cash movement.
      *>***************************************************************
       01  GL-POST-REC.
           05  GL-DEAL-PREFIX          PIC X(06).
           05  GL-CYCLE-DATE           PIC 9(08).
           05  GL-SEQ                  PIC 9(09).
           05  GL-ACCT-NO              PIC X(16).
           05  GL-DR-CR                PIC X(01).
      *>     D = Debit, C = Credit
           05  GL-AMOUNT               PIC S9(13)V99 COMP-3.
           05  GL-CCY                  PIC X(03).
           05  GL-FX-RATE              PIC S9(05)V9(09) COMP-3.
           05  GL-AMT-USD-EQUIV        PIC S9(13)V99 COMP-3.
           05  GL-MEMO                 PIC X(60).
           05  GL-WATERFALL-STEP       PIC 9(03).
           05  GL-TRNCH-CUSIP-SUFFIX   PIC X(03).
           05  FILLER                  PIC X(20).
