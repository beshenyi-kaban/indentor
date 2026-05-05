      *>***************************************************************
      *> WTRFLOW - Working storage shared by the waterfall programs.
      *>           Buckets the available funds and tracks consumption.
      *>***************************************************************
       01  WATERFALL-WS.
           05  WF-AVAILABLE-FUNDS      PIC S9(13)V99 COMP-3 VALUE 0.
           05  WF-INTEREST-COLLECTED   PIC S9(13)V99 COMP-3 VALUE 0.
           05  WF-PRIN-COLLECTED       PIC S9(13)V99 COMP-3 VALUE 0.
           05  WF-FEES-PAID            PIC S9(13)V99 COMP-3 VALUE 0.
           05  WF-SR-INT-PAID          PIC S9(13)V99 COMP-3 VALUE 0.
           05  WF-SR-PRN-PAID          PIC S9(13)V99 COMP-3 VALUE 0.
           05  WF-SUB-INT-PAID         PIC S9(13)V99 COMP-3 VALUE 0.
           05  WF-SUB-PRN-PAID         PIC S9(13)V99 COMP-3 VALUE 0.
           05  WF-RESERVE-DEPOSITED    PIC S9(13)V99 COMP-3 VALUE 0.
           05  WF-RESIDUAL             PIC S9(13)V99 COMP-3 VALUE 0.
           05  WF-RUNNING-SHORTFALL    PIC S9(13)V99 COMP-3 VALUE 0.

       01  WF-FLAGS.
           05  WF-OC-BREACH-FLG        PIC X(01) VALUE 'N'.
           05  WF-DLQ-BREACH-FLG       PIC X(01) VALUE 'N'.
           05  WF-LOSS-BREACH-FLG      PIC X(01) VALUE 'N'.
           05  WF-ANY-BREACH-FLG       PIC X(01) VALUE 'N'.
           05  WF-ROUNDING-MODE        PIC X(02) VALUE 'HU'.
      *>     HU=Half-up, HE=Half-even, TR=Truncate

       01  WF-CONST.
           05  WF-DAYS-IN-YEAR-360     PIC 9(03) VALUE 360.
           05  WF-DAYS-IN-YEAR-365     PIC 9(03) VALUE 365.
           05  WF-BP-DIVISOR           PIC 9(05) VALUE 10000.
