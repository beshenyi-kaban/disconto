       IDENTIFICATION DIVISION.
       PROGRAM-ID.    CP100ISS.
       AUTHOR.        IPA OPERATIONS.
      ******************************************************************
      *  CP100ISS  -  COMMERCIAL PAPER ISSUANCE / PRICING               *
      *                                                                *
      *  Reads CPTRAN placement records (CT-TRAN-TYPE = 'NI'), prices  *
      *  the discount, computes proceeds advanced to the issuer and    *
      *  inserts/updates the CP master record (CPMSTR).  Rejected      *
      *  records are written to CPREJ with a reason code.              *
      *                                                                *
      *  Pricing convention (US domestic CP, money-market basis):      *
      *    discount = face * rate * days / 360                         *
      *    proceeds = face - discount                                  *
      *                                                                *
      *  Dealer-limit utilisation is updated via DLR-USED-LIMIT on the *
      *  dealer master.  Dealer status must be 'A' at issuance time.   *
      ******************************************************************
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       SOURCE-COMPUTER. IBM-ZOS.
       OBJECT-COMPUTER. IBM-ZOS.

       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT CPTRAN-FILE  ASSIGN TO CPTRAN
                  FILE STATUS  IS WS-CPTRAN-FS.
           SELECT CPMSTR-FILE  ASSIGN TO CPMSTR
                  ORGANIZATION IS INDEXED
                  ACCESS MODE  IS DYNAMIC
                  RECORD KEY   IS CP-KEY OF CP-MASTER-RECORD
                  ALTERNATE RECORD KEY IS CP-ISSUER-ID
                       WITH DUPLICATES
                  FILE STATUS  IS WS-CPMSTR-FS.
           SELECT CPDLR-FILE   ASSIGN TO CPDLR
                  ORGANIZATION IS INDEXED
                  ACCESS MODE  IS DYNAMIC
                  RECORD KEY   IS DLR-ID OF CP-DEALER-RECORD
                  FILE STATUS  IS WS-CPDLR-FS.
           SELECT CPREJ-FILE   ASSIGN TO CPREJ
                  FILE STATUS  IS WS-CPREJ-FS.

       DATA DIVISION.
       FILE SECTION.
       FD  CPTRAN-FILE
           RECORDING MODE IS F
           BLOCK CONTAINS 0 RECORDS.
           COPY CPTRAN.
       FD  CPMSTR-FILE.
           COPY CPMSTR.
       FD  CPDLR-FILE.
           COPY CPDLRREC.
       FD  CPREJ-FILE
           RECORDING MODE IS F.
       01  CP-REJ-RECORD.
           05  RJ-CUSIP                    PIC X(09).
           05  RJ-ISSUE-SEQ                PIC 9(04).
           05  RJ-REASON-CODE              PIC X(04).
           05  RJ-REASON-TEXT              PIC X(60).
           05  RJ-ORIG-RECORD              PIC X(123).

       WORKING-STORAGE SECTION.
       01  WS-FILE-STATUS.
           05  WS-CPTRAN-FS                PIC X(02) VALUE '00'.
           05  WS-CPMSTR-FS                PIC X(02) VALUE '00'.
           05  WS-CPDLR-FS                 PIC X(02) VALUE '00'.
           05  WS-CPREJ-FS                 PIC X(02) VALUE '00'.
       01  WS-COUNTERS.
           05  WS-READ-CNT                 PIC 9(09) VALUE 0.
           05  WS-ISSUED-CNT               PIC 9(09) VALUE 0.
           05  WS-REJECTED-CNT             PIC 9(09) VALUE 0.
           05  WS-DUP-CNT                  PIC 9(09) VALUE 0.
       01  WS-FLAGS.
           05  WS-EOF-FLAG                 PIC X(01) VALUE 'N'.
               88  WS-END-OF-FILE          VALUE 'Y'.
               88  WS-NOT-EOF              VALUE 'N'.
       01  WS-CALC.
           05  WS-DAYS                     PIC S9(4) COMP VALUE 0.
           05  WS-FACE-USD                 PIC S9(13)V99 COMP-3 VALUE 0.
           05  WS-DISCOUNT                 PIC S9(13)V99 COMP-3 VALUE 0.
           05  WS-PROCEEDS                 PIC S9(13)V99 COMP-3 VALUE 0.
           05  WS-RATE-DEC                 PIC S9(3)V9(5) COMP-3.
           05  WS-K-FACTOR                 PIC 9(05) VALUE 1000.
           05  WS-INT-LILIAN               PIC S9(7) COMP.
           05  WS-MAT-LILIAN               PIC S9(7) COMP.

           COPY CPDATES.

       PROCEDURE DIVISION.
       0000-MAIN.
           PERFORM 1000-OPEN-FILES
           PERFORM 2000-PROCESS-TRANS
                UNTIL WS-END-OF-FILE
           PERFORM 9000-CLOSE-FILES
           DISPLAY 'CP100ISS  READ=' WS-READ-CNT
                          ' ISSUED='   WS-ISSUED-CNT
                          ' REJECTED=' WS-REJECTED-CNT
                          ' DUPS='     WS-DUP-CNT
           IF WS-REJECTED-CNT > 0
               MOVE 4 TO RETURN-CODE
           ELSE
               MOVE 0 TO RETURN-CODE
           END-IF
           GOBACK.

       1000-OPEN-FILES.
           OPEN INPUT  CPTRAN-FILE
                I-O    CPMSTR-FILE
                       CPDLR-FILE
                OUTPUT CPREJ-FILE
           IF WS-CPTRAN-FS NOT = '00'
              DISPLAY 'OPEN CPTRAN FAILED FS=' WS-CPTRAN-FS
              MOVE 16 TO RETURN-CODE
              GOBACK
           END-IF.

       2000-PROCESS-TRANS.
           READ CPTRAN-FILE
              AT END SET WS-END-OF-FILE TO TRUE
           END-READ
           IF WS-NOT-EOF
              ADD 1 TO WS-READ-CNT
              IF CT-TYPE-NEW
                 PERFORM 2100-ISSUE-PAPER
              END-IF
           END-IF.

       2100-ISSUE-PAPER.
      *    --- Validate dealer ----------------------------------------
           MOVE CT-DEALER-ID TO DLR-ID OF CP-DEALER-RECORD
           READ CPDLR-FILE
              INVALID KEY
                 MOVE 'D404' TO RJ-REASON-CODE
                 MOVE 'DEALER NOT ON FILE' TO RJ-REASON-TEXT
                 PERFORM 8000-WRITE-REJECT
                 EXIT PARAGRAPH
           END-READ
           IF NOT DLR-ACTIVE
              MOVE 'DSUS' TO RJ-REASON-CODE
              MOVE 'DEALER NOT ACTIVE' TO RJ-REASON-TEXT
              PERFORM 8000-WRITE-REJECT
              EXIT PARAGRAPH
           END-IF

      *    --- Compute days to maturity (ACT, calendar days) ----------
      *    Note: Lilian-day arithmetic gives an inclusive span when
      *    both endpoints are business days, which is what we want
      *    for accrual purposes.
           COMPUTE WS-INT-LILIAN  = FUNCTION INTEGER-OF-DATE(CT-ISSUE-DATE)
           COMPUTE WS-MAT-LILIAN  = FUNCTION INTEGER-OF-DATE(CT-MAT-DATE)
           COMPUTE WS-DAYS = WS-MAT-LILIAN - WS-INT-LILIAN + 1

           IF WS-DAYS < 1 OR WS-DAYS > 397
              MOVE 'TENR' TO RJ-REASON-CODE
              MOVE 'TENOR OUT OF RANGE (>397D OR NEGATIVE)'
                TO RJ-REASON-TEXT
              PERFORM 8000-WRITE-REJECT
              EXIT PARAGRAPH
           END-IF

      *    --- Convert face from $1,000 wire-units to USD -------------
           COMPUTE WS-FACE-USD = CT-FACE-AMT-K * WS-K-FACTOR

      *    --- Discount on a 360-day money-market basis ---------------
      *    discount = face * rate * days / 360
           MOVE CT-DISC-RATE TO WS-RATE-DEC
           COMPUTE WS-DISCOUNT ROUNDED =
                   WS-FACE-USD * WS-RATE-DEC * WS-DAYS
                   / WD-DAYCOUNT-DENOM

      *    --- Proceeds advanced to issuer ----------------------------
           COMPUTE WS-PROCEEDS = WS-FACE-USD - WS-DISCOUNT

      *    --- Dealer notional-limit check ----------------------------
           ADD WS-FACE-USD TO DLR-USED-LIMIT
           IF DLR-USED-LIMIT > DLR-NOTIONAL-LIMIT
              MOVE 'DLIM' TO RJ-REASON-CODE
              MOVE 'DEALER NOTIONAL LIMIT EXCEEDED'
                TO RJ-REASON-TEXT
              PERFORM 8000-WRITE-REJECT
              EXIT PARAGRAPH
           END-IF
           REWRITE CP-DEALER-RECORD

      *    --- Build / write master record ----------------------------
           INITIALIZE CP-MASTER-RECORD
           MOVE CT-CUSIP        TO CP-CUSIP
           MOVE CT-ISSUE-SEQ    TO CP-ISSUE-SEQ
           MOVE CT-ISSUER-ID    TO CP-ISSUER-ID
           MOVE CT-DEALER-ID    TO CP-DEALER-ID
           MOVE CT-PROGRAM-ID   TO CP-PROGRAM-ID
           MOVE CT-DTC-FLG      TO CP-DTC-ELIGIBLE-FLG
           MOVE WS-FACE-USD     TO CP-FACE-AMT
           MOVE WS-RATE-DEC     TO CP-DISCOUNT-RATE
           MOVE CT-ISSUE-DATE   TO CP-ISSUE-DATE
           MOVE CT-MAT-DATE     TO CP-MAT-DATE
           MOVE WS-DAYS         TO CP-DAYS-TO-MAT
           MOVE WS-PROCEEDS     TO CP-PROCEEDS-AMT
           MOVE WS-DISCOUNT     TO CP-DISCOUNT-AMT
           MOVE 0               TO CP-ACCR-DISC-AMT
           MOVE CT-ISSUE-DATE   TO CP-LAST-ACCR-DATE
           MOVE 'OS'            TO CP-STATUS-CODE
           MOVE CT-DLR-COMM-BPS TO CP-DLR-COMM-BPS
           MOVE 0               TO CP-DLR-COMM-ACCR
           MOVE SPACES          TO CP-ROLL-FROM-CUSIP
           MOVE ZERO            TO CP-ROLL-FROM-SEQ
           MOVE CT-OPER-USER    TO CP-CRT-USER
           MOVE CT-OPER-TS      TO CP-CRT-TS
           MOVE CT-OPER-USER    TO CP-UPD-USER
           MOVE CT-OPER-TS      TO CP-UPD-TS

           WRITE CP-MASTER-RECORD
              INVALID KEY
                 ADD 1 TO WS-DUP-CNT
                 MOVE 'DUPK' TO RJ-REASON-CODE
                 MOVE 'DUPLICATE CUSIP/SEQ' TO RJ-REASON-TEXT
                 PERFORM 8000-WRITE-REJECT
           END-WRITE

           IF WS-CPMSTR-FS = '00' OR WS-CPMSTR-FS = '02'
              ADD 1 TO WS-ISSUED-CNT
           END-IF
           .

       8000-WRITE-REJECT.
           MOVE CT-CUSIP     TO RJ-CUSIP
           MOVE CT-ISSUE-SEQ TO RJ-ISSUE-SEQ
           MOVE CP-TRAN-RECORD(1:123) TO RJ-ORIG-RECORD
           WRITE CP-REJ-RECORD
           ADD 1 TO WS-REJECTED-CNT.

       9000-CLOSE-FILES.
           CLOSE CPTRAN-FILE
                 CPMSTR-FILE
                 CPDLR-FILE
                 CPREJ-FILE.
