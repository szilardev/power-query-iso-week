/**
 * Calculate the ISO week number, or format it using {w}, {ww} and {yyyy}.
 * Omit Format or pass null or "" for a numeric result.
 * Dates that Date.From cannot convert return null.
 */
let
    ISOWeekNum = (DateOrDateTime as any, optional Format as nullable text) as any =>
        let
            TargetDate = try Date.From(DateOrDateTime) otherwise null,
            // https://en.wikipedia.org/wiki/ISO_week_date#Calculating_the_week_number_from_an_ordinal_date
            WeekOfYear = (d as date) as number =>
                let
                    doy = Date.DayOfYear(d),
                    dow = Date.DayOfWeek(d, Day.Monday) + 1
                in
                    Number.RoundDown((10 + doy - dow) / 7),

            // December 28 always falls in the last ISO week of its year.
            GetWeeksInYear = (year as number) as number => WeekOfYear(#date(year, 12, 28)),
            y = Date.Year(TargetDate),
            w = WeekOfYear(TargetDate),
            ISO =
                if w < 1 then [Year = y - 1, Week = GetWeeksInYear(y - 1)]
                else if w > GetWeeksInYear(y) then [Year = y + 1, Week = 1]
                else [Year = y, Week = w],

            WithYear = Text.Replace(Format, "{yyyy}", Number.ToText(ISO[Year], "0000", "")),
            WithWeek = Text.Replace(WithYear, "{w}", Number.ToText(ISO[Week], "0", "")),
            Formatted = Text.Replace(WithWeek, "{ww}", Number.ToText(ISO[Week], "00", ""))
        in
            if TargetDate = null then null
            else if Format = null or Format = "" then ISO[Week]
            else Formatted
in
    ISOWeekNum
