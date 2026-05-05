      *>***************************************************************
      *> COLLECT - Servicer remittance / collection report record.
      *>           Sequential file, one record per deal per cycle.
      *>***************************************************************
       01  COLLECTION-REC.
           05  COLL-DEAL-PREFIX        PIC X(06).
           05  COLL-CYCLE-DATE         PIC 9(08).
           05  COLL-PERIOD-START       PIC 9(08).
           05  COLL-PERIOD-END         PIC 9(08).
      *>     Servicer collection period: inclusive both ends.
           05  COLL-SCHED-PRIN         PIC S9(13)V99 COMP-3.
           05  COLL-UNSCHED-PRIN       PIC S9(13)V99 COMP-3.
           05  COLL-PREPAYMENTS        PIC S9(13)V99 COMP-3.
           05  COLL-INTEREST           PIC S9(13)V99 COMP-3.
           05  COLL-RECOVERIES         PIC S9(13)V99 COMP-3.
           05  COLL-LIQ-PROCEEDS       PIC S9(13)V99 COMP-3.
           05  COLL-CHARGEOFFS         PIC S9(13)V99 COMP-3.
      *>     Net charge-offs (gross loss less recoveries) for the period.
           05  COLL-DLQ-30             PIC S9(13)V99 COMP-3.
           05  COLL-DLQ-60             PIC S9(13)V99 COMP-3.
           05  COLL-DLQ-90PLUS         PIC S9(13)V99 COMP-3.
           05  COLL-POOL-BAL-EOP       PIC S9(13)V99 COMP-3.
           05  COLL-NUM-LOANS-EOP      PIC 9(09).
           05  COLL-WAC                PIC S9(03)V9(07) COMP-3.
           05  COLL-WAM                PIC 9(03).
           05  FILLER                  PIC X(40).
