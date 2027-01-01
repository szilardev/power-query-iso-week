# Power Query ISO 8601 Week Calculator

A reusable Power Query (M) function for calculating ISO 8601 week numbers from date or datetime values.

It is useful for Power BI and Excel reporting models where business weeks must follow ISO 8601 logic instead of culture-dependent or locale-specific week numbering.

## Why not just use Date.WeekOfYear?

Power Query has a built-in `Date.WeekOfYear` function, but it does not directly implement the full ISO 8601 week-numbering logic.

Even when using `Day.Monday`, year-end edge cases may not match ISO week rules. ISO week 1 is the week that contains the first Thursday of the Gregorian year, and some dates at the beginning or end of a calendar year belong to the ISO week-year of the previous or next year.

## Installation

1. Open the **Power Query Editor** in Power BI or Excel.
2. Select **New Query > Blank Query** and open the **Advanced Editor**.
3. Replace the contents with the code from [ISOWeekFunc.pq](ISOWeekFunc.pq).
4. Click **Done** and rename the query to `GetISOWeek`.

If you are upgrading, replace the code in your existing function query and keep its name. Existing one-argument calls still return a number from 1 to 53, or `null`.

## Usage

Use either expression in a custom column:

```powerquery
GetISOWeek([YourDateColumn])                   // number for calculations
GetISOWeek([YourDateColumn], "{yyyy}-W{ww}")   // text for labels and sorting
```

The optional second argument is a format string. Omit it or pass `null` or `""` for the numeric week. A nonempty format returns text. The function replaces three case-sensitive placeholders and copies all other text literally.

| Placeholder | Meaning |
| --- | --- |
| `{w}` | ISO week without a leading zero (1 to 53) |
| `{ww}` | Two-digit ISO week (01 to 53) |
| `{yyyy}` | Four-digit ISO week-year |

**The ISO week-year is the calendar year of the Thursday in that week.** For example, Friday, January 1, 2027 belongs to the last week of 2026. The first ISO week of 2027 starts on Monday, January 4.

| Expression | Result |
| --- | --- |
| `GetISOWeek(#date(2026, 1, 1))` | `1` |
| `GetISOWeek(#date(2026, 1, 1), "{ww}")` | `"01"` |
| `GetISOWeek(#date(2025, 12, 29), "{yyyy}-{w}")` | `"2026-1"` |
| `GetISOWeek(#date(2026, 1, 1), "{yyyy}-{ww}")` | `"2026-01"` |
| `GetISOWeek(#date(2026, 12, 31), "{yyyy}-{ww}")` | `"2026-53"` |
| `GetISOWeek(#date(2027, 1, 1), "Week {w}, {yyyy}")` | `"Week 53, 2026"` |
| `GetISOWeek(#date(2027, 1, 1), "{yyyy}")` | `"2026"` |
| `GetISOWeek(#date(2027, 1, 1), "{yyyy}-W{ww}")` | `"2026-W53"` |
| `GetISOWeek(#date(2027, 1, 4), "{yyyy}-W{ww}")` | `"2027-W01"` |

The input is converted with `Date.From` as before. A null input or a failed conversion returns `null` for every format. The function declares its return type as `any` to support both numbers and text. Set the column type to **Whole Number** for numeric weeks or **Text** for formatted labels.

## The Algorithm

The function calculates the week of the year (`woy`) based on the ordinal date (day of the year, `doy`) and the day of the week (`dow`). The mathematical model applied in this code is:

$$y = \text{year}(date)$$
$$w = \left\lfloor \frac{10 + \text{doy}(date) - \text{dow}(date)}{7} \right\rfloor$$
$$\text{woy}(date) = \begin{cases} \text{weeks}(y - 1), & \text{if } w < 1 \\ 1, & \text{if } w > \text{weeks}(y) \\ w, & \text{otherwise.} \end{cases}$$

Where:
* `doy` $\in [1, 366]$
* `dow` $\in [1, 7]$ (Monday = 1, Sunday = 7)
* `weeks(year)` returns the total number of ISO weeks in a given year (either 52 or 53).

Source: https://en.wikipedia.org/wiki/ISO_week_date#Calculating_the_week_number_from_an_ordinal_date

## Tests

After installing `GetISOWeek`, paste [tests/ISOWeekTests.pq](tests/ISOWeekTests.pq) into a separate blank query. Every row in the `Passed` column should be `true`.
