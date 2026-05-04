      ******************************************************************
      *  CPTRAN  -  CP DAILY TRANSACTION RECORD                         *
      *  QSAM FIXED 200, RECFM=FB, LRECL=200, BLKSIZE=27800             *
      *                                                                *
      *  Carries placement / rollover / maturity / cancel events into  *
      *  CP100ISS / CP110ROL / CP300MAT.  All amounts are signed packed *
      *  decimal with two implied decimals (rates have five).           *
      ******************************************************************
       01  CP-TRAN-RECORD.
           05  CT-TRAN-TYPE                PIC X(02).
               88  CT-TYPE-NEW             VALUE 'NI'.
               88  CT-TYPE-ROLL            VALUE 'RO'.
               88  CT-TYPE-MATURE          VALUE 'MT'.
               88  CT-TYPE-CANCEL          VALUE 'CN' 'XC'.
               88  CT-TYPE-DEALER-CHG      VALUE 'DC'.
           05  CT-CUSIP                    PIC X(09).
           05  CT-ISSUE-SEQ                PIC 9(04).
           05  CT-ISSUER-ID                PIC X(08).
           05  CT-DEALER-ID                PIC X(06).
           05  CT-PROGRAM-ID               PIC X(04).
      *    Face amount is in thousands of USD on the wire (DTC
      *    convention: $1,000 minimum denomination).  We DO multiply
      *    by 1000 on the way in.
           05  CT-FACE-AMT-K               PIC S9(11)   COMP-3.
           05  CT-DISC-RATE                PIC S9(3)V9(5) COMP-3.
           05  CT-ISSUE-DATE               PIC 9(08).
           05  CT-MAT-DATE                 PIC 9(08).
           05  CT-DLR-COMM-BPS             PIC S9(3)V99 COMP-3.
           05  CT-ROLL-FROM-CUSIP          PIC X(09).
           05  CT-ROLL-FROM-SEQ            PIC 9(04).
           05  CT-DTC-FLG                  PIC X(01).
           05  CT-OPER-USER                PIC X(08).
           05  CT-OPER-TS                  PIC X(16).
           05  FILLER                      PIC X(99).
