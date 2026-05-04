      ******************************************************************
      *  CPMSTR  -  CP ISSUANCE MASTER RECORD                           *
      *                                                                *
      *  VSAM KSDS, KEY = CP-CUSIP (9) + CP-ISSUE-SEQ (4)               *
      *  ALT KEY = CP-ISSUER-ID + CP-MAT-DATE  (NON-UNIQUE)             *
      *                                                                *
      *  Monetary fields are PIC S9(13)V99 COMP-3 (USD).                *
      *  Discount rate is PIC S9(3)V9(5) COMP-3 (decimal, 0.045 = 4.5%) *
      ******************************************************************
       01  CP-MASTER-RECORD.
           05  CP-KEY.
               10  CP-CUSIP                PIC X(09).
               10  CP-ISSUE-SEQ            PIC 9(04).
           05  CP-ISSUER-ID                PIC X(08).
           05  CP-DEALER-ID                PIC X(06).
           05  CP-PROGRAM-ID               PIC X(04).
           05  CP-DTC-ELIGIBLE-FLG         PIC X(01).
               88  CP-DTC-ELIGIBLE         VALUE 'Y'.
               88  CP-DTC-INELIGIBLE       VALUE 'N' ' '.
           05  CP-FACE-AMT                 PIC S9(13)V99 COMP-3.
           05  CP-DISCOUNT-RATE            PIC S9(3)V9(5) COMP-3.
           05  CP-ISSUE-DATE               PIC 9(08).
           05  CP-MAT-DATE                 PIC 9(08).
           05  CP-DAYS-TO-MAT              PIC S9(4)   COMP.
      *    Net proceeds advanced to issuer at issuance (face less
      *    discount).  Computed once at issuance and never restated.
           05  CP-PROCEEDS-AMT             PIC S9(13)V99 COMP-3.
      *    Total discount over the life of the paper = face - proceeds.
           05  CP-DISCOUNT-AMT             PIC S9(11)V99 COMP-3.
      *    Discount accreted into income to date.
           05  CP-ACCR-DISC-AMT            PIC S9(11)V99 COMP-3.
      *    Last accrual run date (CCYYMMDD).
           05  CP-LAST-ACCR-DATE           PIC 9(08).
           05  CP-STATUS-CODE              PIC X(02).
               88  CP-STAT-PENDING         VALUE 'PD'.
               88  CP-STAT-OUTSTANDING     VALUE 'OS' 'RO'.
               88  CP-STAT-MATURED         VALUE 'MT'.
               88  CP-STAT-CANCELLED       VALUE 'CN' 'XC'.
      *    Dealer commission is bps on face amount, accrued daily.
           05  CP-DLR-COMM-BPS             PIC S9(3)V99 COMP-3.
           05  CP-DLR-COMM-ACCR            PIC S9(9)V99 COMP-3.
      *    Roll-over linkage (sequence of the paper that was rolled
      *    INTO this CUSIP/seq on maturity, blank if new money).
           05  CP-ROLL-FROM-CUSIP          PIC X(09).
           05  CP-ROLL-FROM-SEQ            PIC 9(04).
      *    Audit timestamps (Lilian-format date plus HHMMSSTH).
           05  CP-AUDIT.
               10  CP-CRT-USER             PIC X(08).
               10  CP-CRT-TS               PIC X(16).
               10  CP-UPD-USER             PIC X(08).
               10  CP-UPD-TS               PIC X(16).
           05  FILLER                      PIC X(20).
