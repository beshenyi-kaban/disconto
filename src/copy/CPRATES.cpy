      ******************************************************************
      *  CPRATES  -  RATE TABLE COPYBOOK                                *
      *                                                                *
      *  Used for SOFR overnight reference fallback when a CP rollover *
      *  is rate-reset rather than rate-locked.  Loaded from the daily *
      *  Reuters/Refinitiv RIC extract.                                *
      ******************************************************************
       01  WS-RATE-TABLE.
           05  RT-AS-OF                    PIC 9(08).
           05  RT-COUNT                    PIC S9(4) COMP VALUE 0.
           05  RT-ENTRIES OCCURS 32 TIMES INDEXED BY RT-IDX.
               10  RT-TENOR-DAYS           PIC S9(4) COMP.
               10  RT-MID-RATE             PIC S9(3)V9(5) COMP-3.
               10  RT-BID-RATE             PIC S9(3)V9(5) COMP-3.
               10  RT-OFR-RATE             PIC S9(3)V9(5) COMP-3.
       01  WS-RATE-WORK.
           05  RW-LOOKUP-TENOR             PIC S9(4) COMP.
           05  RW-FOUND-RATE               PIC S9(3)V9(5) COMP-3.
           05  RW-FOUND-FLG                PIC X(01).
               88  RW-RATE-FOUND           VALUE 'Y'.
               88  RW-RATE-NOT-FOUND       VALUE 'N'.
