# Work with IAM time series

`iam.IAMTimeseries` stores one or more annual IAM series together with their
model, scenario, variable, region, unit, run, and version labels. Use it to
plot series directly or convert them to an [`iam.IAMFrame`](IAMFrame.md) for
table-based selection and analysis.

## Create and inspect series

`iam.IAMTimeseries(data)` accepts a struct array with these fields:
`model`, `scenario`, `variable`, `region`, `unit`, `runId`, `version`,
`years`, and `values`. `years` contains annual year numbers, and `values` is a
timetable containing the annual observations. Optional `RunInfo`,
`Metadata`, and `Provenance` tables are retained.

Each object exposes the following read-only properties:

| Property | Contents |
|---|---|
| `Model`, `Scenario`, `Variable`, `Region`, `Unit` | Series labels. |
| `RunId`, `Version` | Source run and scenario version. |
| `Years` | Annual years associated with the observations. |
| `Values` | Timetable of annual values. |
| `RunInfo` | Provider records associated with the series. |
| `Metadata` | Local scenario annotations. |
| `Provenance` | Links from derived observations to source observations. |

`summary()` returns one row per series with its array index and labels.
`getRunList()` returns a table of model, scenario, variable, region, run ID,
and version. `uniqueModels()`, `uniqueScenarios()`, `uniqueVariables()`, and
`uniqueRegions()` return distinct labels. `legendLabels()` returns the compact
labels used by the plotting methods.

```matlab
series.summary()
series.getRunList()
series.uniqueVariables()
```

## Convert to tables and frames

`toTimetable()` synchronizes the series values into a wide timetable.
`toFrame()` returns an `iam.IAMFrame`, preserving available run metadata,
local annotations, and provenance.

```matlab
wide = series.toTimetable();
frame = series.toFrame();
```

See [Work with annual IAM data](IAMFrame.md) for the frame methods.

## Plot series

`plot(series, ...)` draws line plots and `bar(series, ...)` draws bar charts.
Additional name-value options are passed to MATLAB's plotting function. Both
methods return chart handles and a legend handle. The axes are labeled with
years and the unit when the plotted series share one unit.

```matlab
[lines, legendHandle] = plot(series, LineWidth=1.5);
[bars, legendHandle] = bar(series);
```

## Convert units and calculate named results

These operations use the corresponding `iam.IAMFrame` methods and return
`iam.IAMTimeseries` results. See the [frame guide](IAMFrame.md) for conversion
rules, alignment, units, and report details.

- `convertUnit(sourceUnit, targetUnit, Factor=...)` converts matching units.
- `calculate(leftVariable, operation, rightVariable, outputVariable,
  Unit=...)` calculates `add`, `subtract`, `multiply`, or `divide` results.
- `calculateRatio(numeratorVariable, denominatorVariable, outputVariable,
  Convention=...)` calculates a same-unit ratio, optionally multiplied by
  100 for percentages. Values are not restricted to a part-to-whole share.
- `compareBaseline(targetScenario, baselineScenario, variable,
  outputVariable, Operation=...)` calculates a scenario difference or percent
  change.

These methods return `[out, report]`, except `convertUnit`, which returns only
the converted series. The calculation reports identify missing operands and
zero denominators.

```matlab
converted = series.convertUnit("EJ/yr", "PJ/yr");
[difference, report] = series.calculate( ...
    "Emissions|CO2", "subtract", "Emissions|CO2 baseline", ...
    "Emissions difference", Unit="Mt CO2/yr");
```

## Arithmetic operators

The overloaded `+`, `-`, `.*`, and `./` operators combine matching series
identities. Both inputs must contain the same unique model, scenario, version,
variable, and region identities. Addition and subtraction also require equal
known units. Timetables are synchronized by annual date; missing values remain
`NaN`, and division by zero produces `NaN`. Multiplication and division label
the result with a compound unit expression.

For example, compare two sets of values for the same series identity:

```matlab
annualYears = [2020; 2030];
data = struct("model", "Model A", "scenario", "Scenario A", ...
    "variable", "Emissions|CO2", "region", "World", ...
    "unit", "Mt CO2/yr", "runId", NaN, "version", NaN, ...
    "years", annualYears, ...
    "values", timetable(datetime(annualYears, 1, 1), [120; 100], ...
    DimensionNames=["Year", "VariableUnits"], VariableNames="Values"));
first = iam.IAMTimeseries(data);
data.values.Values = [110; 90];
second = iam.IAMTimeseries(data);

difference = first - second;
ratio = first ./ second;
```

Use `calculate` with a chosen output variable name and unit when the input
variable names differ, such as emissions minus removals or emissions divided
by GDP. The operators require matching variable names.

## Membership and method reference

`ismember(obj, candidates)` is overloaded for `iam.IAMTimeseries`. It returns
one logical flag per candidate indicating whether that series matches an
element of `obj`.

| Method | Purpose |
|---|---|
| `iam.IAMTimeseries(data)` | Construct series from a struct array. |
| `toTimetable()` | Synchronize values into a wide timetable. |
| `toFrame()` | Convert to `iam.IAMFrame`. |
| `summary()` | Summarize series labels. |
| `getRunList()` | Return a table of series and run identities. |
| `uniqueModels()`, `uniqueScenarios()`, `uniqueVariables()`, `uniqueRegions()` | Return unique identity labels. |
| `legendLabels()` | Return compact plot legend labels. |
| `convertUnit(...)` | Convert selected unit labels and values. |
| `calculate(...)` | Calculate a named result from two variables. |
| `calculateRatio(...)` | Calculate a fraction or percentage. |
| `compareBaseline(...)` | Compare a scenario with its baseline. |
| `plus`, `minus`, `times`, `rdivide` | Apply arithmetic to matching series. |
| `plot(...)`, `bar(...)` | Plot series as lines or bars. |
| `ismember(obj, candidates)` | Test candidate series for membership in an array. |

## API migration

The former names have been removed. Use `series.toTimetable()` in place of
`series.toTable()`, and `series.calculateRatio(...)` in place of
`series.share(...)`. `series.toFrame()` remains unchanged, as do the
calculation and conversion results.

See the [toolbox index](index.md) for the documentation map.
