      ******************************************************************
      *  CPDATES  -  COMMON DATE/CALENDAR WORKING STORAGE               *
      *                                                                *
      *  Provides scratch fields for the date routines used by the     *
      *  daily cycle.  US Federal Reserve / DTC business calendar.     *
      ******************************************************************
       01  WS-DATE-WORK.
           05  WD-RUN-DATE                 PIC 9(08).
           05  WD-PRIOR-BUS-DATE           PIC 9(08).
           05  WD-NEXT-BUS-DATE            PIC 9(08).
           05  WD-DATE-COMP.
               10  WD-CCYY                 PIC 9(04).
               10  WD-MM                   PIC 9(02).
               10  WD-DD                   PIC 9(02).
           05  WD-LILIAN                   PIC S9(7) COMP.
           05  WD-DAYS-DIFF                PIC S9(5) COMP.
           05  WD-DAY-OF-WEEK              PIC 9(01).
               88  WD-IS-WEEKEND           VALUE 6 7.
      *    Hard-coded current-year US Federal Reserve holidays.
      *    Updated annually as part of the year-end IPL package.
       01  WS-FED-HOLIDAYS.
           05  FILLER PIC 9(08) VALUE 20250101.
           05  FILLER PIC 9(08) VALUE 20250120.
           05  FILLER PIC 9(08) VALUE 20250217.
           05  FILLER PIC 9(08) VALUE 20250526.
           05  FILLER PIC 9(08) VALUE 20250619.
           05  FILLER PIC 9(08) VALUE 20250704.
           05  FILLER PIC 9(08) VALUE 20250901.
           05  FILLER PIC 9(08) VALUE 20251013.
           05  FILLER PIC 9(08) VALUE 20251111.
           05  FILLER PIC 9(08) VALUE 20251127.
           05  FILLER PIC 9(08) VALUE 20251225.
       01  FILLER REDEFINES WS-FED-HOLIDAYS.
           05  WD-HOLIDAY                  PIC 9(08) OCCURS 11 TIMES.
       01  WS-CALENDAR-CONST.
      *    ACT/360 day-count denominator for US money-market basis.
           05  WD-DAYCOUNT-DENOM           PIC 9(03) VALUE 360.
      *    Conventional year length used to convert annualised rates
      *    where the day-count is unspecified.
           05  WD-YEAR-DAYS                PIC 9(03) VALUE 365.
