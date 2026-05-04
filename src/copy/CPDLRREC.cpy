      ******************************************************************
      *  CPDLRREC  -  DEALER MASTER RECORD                              *
      *  VSAM KSDS, KEY = DLR-ID                                        *
      ******************************************************************
       01  CP-DEALER-RECORD.
           05  DLR-ID                      PIC X(06).
           05  DLR-NAME                    PIC X(40).
           05  DLR-MPID                    PIC X(04).
           05  DLR-DTC-PARTICIPANT         PIC X(04).
           05  DLR-FED-ABA                 PIC X(09).
           05  DLR-DDA-ACCT                PIC X(17).
           05  DLR-DEFAULT-COMM-BPS        PIC S9(3)V99 COMP-3.
           05  DLR-MTD-COMM-PAID           PIC S9(11)V99 COMP-3.
           05  DLR-YTD-COMM-PAID           PIC S9(11)V99 COMP-3.
           05  DLR-1099-FLG                PIC X(01).
           05  DLR-STATUS                  PIC X(01).
               88  DLR-ACTIVE              VALUE 'A'.
               88  DLR-SUSPENDED           VALUE 'S'.
               88  DLR-TERMINATED          VALUE 'T'.
           05  DLR-NOTIONAL-LIMIT          PIC S9(13)V99 COMP-3.
      *    Running used notional today (reset by CPDAILY at SOD).
           05  DLR-USED-LIMIT              PIC S9(13)V99 COMP-3.
           05  DLR-AUDIT.
               10  DLR-CRT-USER            PIC X(08).
               10  DLR-CRT-TS              PIC X(16).
               10  DLR-UPD-USER            PIC X(08).
               10  DLR-UPD-TS              PIC X(16).
           05  FILLER                      PIC X(30).
