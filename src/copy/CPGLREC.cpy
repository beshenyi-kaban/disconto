      ******************************************************************
      *  CPGLREC  -  GENERAL LEDGER FEED RECORD                         *
      *  QSAM FB LRECL=160, downstream of CP500GLP.                     *
      *                                                                *
      *  Convention: positive amount with DR/CR indicator.  The GL      *
      *  hub interprets DR as debit-to-account, CR as credit-to-account *
      *  regardless of sign.  Amounts are PIC S9(13)V99 COMP-3 USD.     *
      ******************************************************************
       01  CP-GL-RECORD.
           05  GL-COMPANY-NO               PIC X(04).
           05  GL-ACCT-NO                  PIC X(10).
           05  GL-COST-CTR                 PIC X(06).
           05  GL-PROD-CODE                PIC X(04).
           05  GL-EFF-DATE                 PIC 9(08).
           05  GL-DR-CR                    PIC X(02).
               88  GL-IS-DEBIT             VALUE 'DR'.
               88  GL-IS-CREDIT            VALUE 'CR'.
           05  GL-AMT                      PIC S9(13)V99 COMP-3.
           05  GL-CCY                      PIC X(03).
           05  GL-TRAN-REF                 PIC X(20).
           05  GL-CUSIP                    PIC X(09).
           05  GL-ISSUE-SEQ                PIC 9(04).
           05  GL-DESC                     PIC X(40).
           05  GL-OPER-USER                PIC X(08).
           05  GL-POST-TS                  PIC X(16).
           05  FILLER                      PIC X(20).
