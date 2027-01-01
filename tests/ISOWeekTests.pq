// Create a blank query after installing the function as GetISOWeek.
let
    First = #date(2025, 12, 29),
    Last = #date(2027, 1, 1),
    Tests = #table(
        type table [Test = text, Passed = logical],
        {
            {"One argument returns a number", GetISOWeek(First) = 1},
            {"Last week stays numeric", GetISOWeek(Last) = 53},
            {"Explicit null format", GetISOWeek(First, null) = 1},
            {"Empty format", GetISOWeek(First, "") = 1},
            {"Unpadded text", GetISOWeek(First, "{w}") = "1"},
            {"Padded text", GetISOWeek(First, "{ww}") = "01"},
            {"Padded second week", GetISOWeek(#date(2026, 1, 5), "{ww}") = "02"},
            {"December in next ISO year", GetISOWeek(First, "{yyyy}-{w}") = "2026-1"},
            {"Padded year-week", GetISOWeek(First, "{yyyy}-{ww}") = "2026-01"},
            {"January in previous ISO year", GetISOWeek(Last, "{yyyy}-{ww}") = "2026-53"},
            {"Year only", GetISOWeek(Last, "{yyyy}") = "2026"},
            {"Literal label", GetISOWeek(Last, "Week {w}, {yyyy}") = "Week 53, 2026"},
            {"ISO week 53", GetISOWeek(Last, "{yyyy}-W{ww}") = "2026-W53"},
            {"ISO week 1", GetISOWeek(#date(2027, 1, 4), "{yyyy}-W{ww}") = "2027-W01"},
            {"52-week year", GetISOWeek(#date(2023, 1, 1), "{yyyy}-W{ww}") = "2022-W52"},
            {"Datetime", GetISOWeek(#datetime(2027, 1, 3, 23, 59, 59), "{ww}") = "53"},
            {"Null input", GetISOWeek(null) = null},
            {"Null input with format", GetISOWeek(null, "{yyyy}-W{ww}") = null},
            {"Invalid input", GetISOWeek("not a date") = null},
            {"Invalid input with format", GetISOWeek("not a date", "{ww}") = null}
        }
    )
in
    Tests
