# Power Query ISO 8601 Week Calculator

A reusable Power Query (M) function for calculating ISO 8601 week numbers from date or datetime values.

It is useful for Power BI and Excel reporting models where business weeks must follow ISO 8601 logic instead of culture-dependent or locale-specific week numbering.

## Why not just use Date.WeekOfYear?

Power Query has a built-in `Date.WeekOfYear` function, but it does not directly implement the full ISO 8601 week-numbering logic.

Even when using `Day.Monday`, year-end edge cases may not match ISO week rules. ISO week 1 is the week that contains the first Thursday of the Gregorian year, and some dates at the beginning or end of a calendar year belong to the ISO week-year of the previous or next year.

## Features

- Calculates ISO 8601 week numbers
- Handles year-end edge cases
- Works with `date` and `datetime` values
- Reusable in Power BI and Excel Power Query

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

## How to Use (Installation)

1. Open the **Power Query Editor** in Power BI or Excel.
2. Right-click in the Queries pane and select **New Query > Blank Query**.
3. Open the **Advanced Editor** from the Home or View tab.
4. Replace all existing text with the M code below.
5. Click **Done** and rename the query to `GetISOWeek`.

## Usage Example

Once saved, you can use this function in your datasets by adding a Custom Column with the following formula:

```powerquery
= GetISOWeek([YourDateColumn])
= GetISOWeek(#date(2025, 1, 1))
```

## Important note

This function returns the ISO week number only.  
For complete ISO week-based reporting, you should also calculate the ISO week-year.
