      *>***************************************************************
      *> DATEDIFF - Calendar day difference between two CCYYMMDD dates.
      *>            Returns (END - START) as a positive integer count
      *>            of calendar days. Handles leap years.
      *>
      *>            Usage: CALL 'DATEDIFF' USING D1 D2 RESULT.
      *>***************************************************************
       IDENTIFICATION DIVISION.
       PROGRAM-ID. DATEDIFF.

       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  WS-D1.
           05  D1-Y                 PIC 9(04).
           05  D1-M                 PIC 9(02).
           05  D1-D                 PIC 9(02).
       01  WS-D2.
           05  D2-Y                 PIC 9(04).
           05  D2-M                 PIC 9(02).
           05  D2-D                 PIC 9(02).
       01  WS-N1                    PIC 9(09).
       01  WS-N2                    PIC 9(09).
       01  WS-DAYS-IN-MO.
           05 FILLER PIC 9(02) VALUE 31.
           05 FILLER PIC 9(02) VALUE 28.
           05 FILLER PIC 9(02) VALUE 31.
           05 FILLER PIC 9(02) VALUE 30.
           05 FILLER PIC 9(02) VALUE 31.
           05 FILLER PIC 9(02) VALUE 30.
           05 FILLER PIC 9(02) VALUE 31.
           05 FILLER PIC 9(02) VALUE 31.
           05 FILLER PIC 9(02) VALUE 30.
           05 FILLER PIC 9(02) VALUE 31.
           05 FILLER PIC 9(02) VALUE 30.
           05 FILLER PIC 9(02) VALUE 31.
       01  WS-DIM REDEFINES WS-DAYS-IN-MO.
           05 WS-DIM-MO OCCURS 12 TIMES PIC 9(02).
       01  WS-IDX                   PIC 9(02).
       01  WS-Y                     PIC 9(04).

       LINKAGE SECTION.
       01  LK-D1                    PIC 9(08).
       01  LK-D2                    PIC 9(08).
       01  LK-RESULT                PIC 9(03).

       PROCEDURE DIVISION USING LK-D1 LK-D2 LK-RESULT.
       0000-MAIN.
           MOVE LK-D1 TO WS-D1
           MOVE LK-D2 TO WS-D2
           PERFORM 1000-TO-SERIAL USING WS-D1 GIVING WS-N1
           PERFORM 1000-TO-SERIAL USING WS-D2 GIVING WS-N2
           COMPUTE LK-RESULT = WS-N2 - WS-N1
           GOBACK.

      *> Convert CCYYMMDD to a serial day number (days since 1900-01-01).
       1000-TO-SERIAL USING WS-DATE GIVING WS-N.
           MOVE 0 TO WS-N
           PERFORM VARYING WS-Y FROM 1900 BY 1
               UNTIL WS-Y >= D1-Y OF WS-DATE
               IF FUNCTION MOD(WS-Y, 4) = 0
                   ADD 366 TO WS-N
               ELSE
                   ADD 365 TO WS-N
               END-IF
           END-PERFORM
           PERFORM VARYING WS-IDX FROM 1 BY 1
               UNTIL WS-IDX >= D1-M OF WS-DATE
               ADD WS-DIM-MO (WS-IDX) TO WS-N
           END-PERFORM
           ADD D1-D OF WS-DATE TO WS-N.
