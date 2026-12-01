# Work with annual IAM data

`iam.IAMFrame` stores annual IAM observations in a long-format MATLAB table.
Use it to select, combine, transform, check, and summarize data retrieved from
an [`iam.IAMEnvironment`](IAMEnvironment.md) or supplied in a local table.

## Create a frame

The constructor accepts an `iam.IAMTimeseries` array or a table with one row
per observation. Table input must include `Model`, `Scenario`, `Variable`,
`Region`, `Unit`, `Year`, and `Value`. `RunId` and `Version` are optional; when
omitted, they are set to `NaN`.

```matlab
data = table("Model A", "Scenario A", "Emissions|CO2", "World", ...
    "Mt CO2/yr", 2020, 120, ...
    VariableNames=["Model", "Scenario", "Variable", "Region", ...
    "Unit", "Year", "Value"]);
frame = iam.IAMFrame(data);
```

You can also attach source metadata, local annotations, and derivation links:

```matlab
frame = iam.IAMFrame(data, RunInfo=runInfo, Metadata=annotations, ...
    Provenance=provenance);
```

`RunInfo` holds provider records, usually keyed by run ID. `Metadata` is a
local annotation table keyed by model, scenario, and version. `Provenance`
links derived observations to their source observations.

Years must be finite integer years. Values must be real numbers; `NaN` means
the value is unavailable, while infinity is not allowed. An empty unit string
means the unit is unknown. Model, scenario, variable, and region names must be
nonempty. Extra observation-table columns and duplicate observations are
rejected. An observation is identified by model, scenario, version, variable,
region, unit, and year; `RunId` records its source and is not part of that
identity.

## Properties and basic inspection

| Property | Contents |
|---|---|
| `Models`, `Scenarios`, `Variables`, `Regions`, `Units` | Unique values present in the frame. |
| `RunIds`, `Years` | Unique source run IDs and annual years. `NaN` run IDs mean no source run is attached. |
| `RunInfo` | Provider metadata and source run records. |
| `Provenance` | Links from derived observations to original observations. |

| Method | Result |
|---|---|
| `toTable()` | Long-format observation table. |
| `summary()` | One row per model/scenario/variable/region/unit/run/version series, with a `NumYears` count. |
| `head(n)` | First `n` observation rows; default `n=8`. |
| `tail(n)` | Last `n` observation rows; default `n=8`. |

```matlab
frame.summary()
firstRows = frame.head();
observations = frame.toTable();
```

## Select and combine observations

### `filter`

`filter(...)` returns a new frame with observations matching the supplied
selectors. Omitted selectors match all values. Text matching is
case-insensitive substring matching by default; use `strict=true` for exact
matching. `*` and `?` wildcards work in both modes.

Supported selectors are `models`, `scenarios`, `variables`, `regions`,
`units`, numeric `runs`, annual `years`, and a `metadata` struct. Metadata
selectors can match local annotations and provider metadata in `RunInfo`.

```matlab
selected = frame.filter( ...
    variables="Emissions|CO2", regions="World", years=[2020 2030], ...
    strict=true);
selectedRuns = frame.filter(metadata=struct(Category="C1"));
```

### `append`

`append(other)` combines two frames. Distinct observations are retained;
repeated identities raise an error by default. Identical repeats can be
collapsed with `RepeatPolicy="deduplicate"`. Conflicting values always raise
an error. Source metadata, local annotations, and provenance are merged when
their identities are compatible.

```matlab
combined = frame.append(other, RepeatPolicy="deduplicate");
```

## Local scenario annotations

`getMetadata()` returns the frame's local annotation table, keyed by `Model`,
`Scenario`, and `Version`. Provider metadata remains in `RunInfo`.

`setMetadata(table)` returns a new frame with supplied annotation values added or
updated. The supplied keys must identify scenarios present in the frame. Use
the same `Version` for a versioned scenario; an omitted version in the table
represents `NaN` (an unversioned scenario). Missing values clear an existing
local value. Other scenarios and annotation columns are preserved.

Annotations support scalar numeric, logical, and text columns. They can be
used with `filter(metadata=...)`; text matching follows the frame's `strict`
and wildcard rules. Annotations stay attached to their scenario/version when
frames are filtered, appended, or converted to time series.

```matlab
annotations = table("Model A", "Scenario A", NaN, "Reviewed", ...
    VariableNames=["Model", "Scenario", "Version", "Review status"]);
tagged = frame.setMetadata(annotations);
reviewed = tagged.filter(metadata=struct(Review_status="Reviewed"), strict=true);
```

## Transform values

### `convertUnit`

`convertUnit(sourceUnit, targetUnit)` changes the value and unit label of all
observations whose unit exactly matches `sourceUnit`. Common conversions are
provided for these pairs; reverse conversions use the reciprocal factor.

| Source | Target | Factor |
|---|---|---:|
| `Mt CO2/yr` | `kt CO2/yr` | 1,000 |
| `Gt CO2/yr` | `Mt CO2/yr` | 1,000 |
| `Mt CO2` | `kt CO2` | 1,000 |
| `Gt CO2` | `Mt CO2` | 1,000 |
| `EJ/yr` | `PJ/yr` | 1,000 |
| `EJ` | `PJ` | 1,000 |
| `TWh/yr` | `PJ/yr` | 3.6 |
| `TWh` | `PJ` | 3.6 |
| `GWh` | `MWh` | 1,000 |
| `MWh` | `kWh` | 1,000 |
| `t CO2/yr` | `kt CO2/yr` | 0.001 |
| `kt CO2/yr` | `Mt CO2/yr` | 0.001 |

For other labels, supply a positive conversion `Factor`. The method does not
parse unit expressions or infer whether two labels are dimensionally
compatible. The input frame is unchanged.

```matlab
energy = frame.convertUnit("EJ/yr", "PJ/yr");
scaled = frame.convertUnit("index", "scaled index", Factor=100);
```

### `calculate`

`calculate(leftVariable, operation, rightVariable, outputVariable, Unit=...)`
aligns the two named variables by model, scenario, version, region, and year.
`operation` is `"add"`, `"subtract"`, `"multiply"`, or `"divide"`. The output
contains only the derived observations; the input frame is unchanged.

Addition and subtraction require both inputs and the output to use the same
known unit. Multiplication and division require known input units and an
explicit output unit label; the method does not infer compound units. Missing
operands and division by zero yield `NaN` and are listed in the returned
report. The report includes `MissingOperands` and `ZeroDenominators` tables.

```matlab
[difference, report] = frame.calculate( ...
    "Emissions|CO2", "subtract", "Emissions|CO2 baseline", ...
    "Emissions difference", Unit="Mt CO2/yr");
```

### `calculateRatio`

`calculateRatio(numeratorVariable, denominatorVariable, outputVariable)`
divides two variables with the same known unit. The default `Convention="fraction"`
returns a ratio with unit label `fraction`. Use `Convention="percent"` to
multiply the ratio by 100 and use unit `%`. Ratios can be negative or exceed
one; percentages can exceed 100. Missing inputs and zero denominators produce
`NaN` and are reported as for `calculate`.

```matlab
[ratio, report] = frame.calculateRatio("Renewables", "Primary Energy", ...
    "Renewables share", Convention="percent");
```

### `compareBaseline`

`compareBaseline(targetScenario, baselineScenario, variable, outputVariable)`
compares scenario observations aligned by model, version, region, and year.
By default it returns target minus baseline, in the source unit. Set
`Operation="percentChange"` to return 100 times the difference divided by
the baseline, with unit `%`. A zero baseline yields `NaN` and is reported.
Inputs must have matching units.

```matlab
[change, report] = frame.compareBaseline( ...
    "Policy", "Reference", "Emissions|CO2", "Change from reference", ...
    Operation="percentChange");
```

Derived results carry provenance links to contributing source observations.
Missing inputs do not create source links for invented observations.

## Check coverage and values

Both check methods return a report struct with `Status`, `CheckedCount`,
`Scenarios`, `Violations`, and `MissingRequirements`. Overall and per-scenario
statuses are `"Passed"`, `"Failed"`, or `"NotChecked"`. `checkCoverage` checks
required coordinate coverage; `checkBounds` checks the selected observations
already present in the frame.

### `checkCoverage`

`checkCoverage(...)` checks that every requested combination of variables,
regions, units, and years has a non-`NaN` observation for every scenario in
scope. Specify at least one required coordinate. These are literal values;
wildcard names are not accepted. Use `Filter` to restrict the scenario scope.
Each scenario is identified by model, scenario, and version. Supplied
coordinates form all combinations; omitted coordinates are unrestricted.
Absent rows and `NaN` values fail a requirement. Missing data is reported as
`Failed` rather than throwing an error. An empty scope is `NotChecked`.
The check cannot detect an entirely absent scenario.

```matlab
[coverage, checked] = frame.checkCoverage( ...
    variables="Emissions|CO2", regions="World", years=[2020 2030], ...
    Filter=struct(models="GCAM*"), ExcludeOnFail=true);
coverage.MissingRequirements
```

The optional second output is a new frame. When `ExcludeOnFail=true`, it
records `Excluded=1` for failed scenarios, `0` for passed scenarios, and
`NaN` for unchecked scenarios. It does not delete observations.

### `checkBounds`

`checkBounds(...)` checks selected values against inclusive `LowerBound` and
`UpperBound` limits. Bounds default to negative and positive infinity.
`Filter` selects scenario scope and observations to check; use `variables`,
`regions`, `units`, and `years` in that struct to select the checked data.
Scenarios with no selected observations or with selected `NaN` values are
reported as `NotChecked` unless an observed value already violates a bound.
Absent coordinate combinations are not detected by this bounds check. For
example, selecting `years=[2020 2030]` can return `Passed` when only a valid
2020 observation exists. Use `checkCoverage(years=[2020 2030], ...)` to check
that both years are available.

```matlab
[report, checked] = frame.checkBounds( ...
    LowerBound=0, UpperBound=150, ...
    Filter=struct(variables="Emissions|CO2", units="Mt CO2/yr", strict=true), ...
    ExcludeOnFail=true);
report.Violations
```

`ExcludeOnFail=true` returns a new frame with the same `Excluded` annotation
behavior as `checkCoverage`. Existing exclusions remain set until cleared
with `setMetadata`.

### `categorize`

`categorize(name, value, ...)` adds a local text annotation for scenarios that
pass `checkBounds` on their selected observations. Failed and unchecked
scenarios in the selected scope have that annotation cleared; scenarios
outside the scope are unchanged.
The annotation name must not duplicate a provider metadata field.
Use `checkCoverage` to check required coordinate coverage before categorizing.

```matlab
[categorized, report] = frame.categorize( ...
    "Review category", "Accepted", UpperBound=150, ...
    Filter=struct(variables="Emissions|CO2", units="Mt CO2/yr", strict=true));
```

## Convert between table shapes

`unstack()` returns a wide table with one row per series identity and
`Y<year>` columns for annual values. Missing year/series combinations are
`NaN`. This table contains only series identities and annual values; attached
metadata and provenance remain accessible on the original frame.
`toTimeseries()` returns [`iam.IAMTimeseries`](IAMTimeseries.md) objects for
plotting and series workflows, retaining provider records, local annotations,
and provenance in their `RunInfo`, `Metadata`, and `Provenance` properties.

```matlab
wide = frame.unstack();
series = frame.toTimeseries();
plot(series)
```

For an empty frame, `unstack()` returns an empty summary table and
`toTimeseries()` returns `iam.IAMTimeseries.empty()`.

## Public method reference

| Method | Purpose |
|---|---|
| `iam.IAMFrame(data, ...)` | Construct from annual table data or `iam.IAMTimeseries`; optionally attach `RunInfo`, `Metadata`, and `Provenance`. |
| `toTable()` | Return long-format observations. |
| `getMetadata()` | Return keyed local scenario annotations. |
| `setMetadata(metadata)` | Add, update, or clear local annotations. |
| `filter(...)` | Select rows by identity, year, run, or metadata. |
| `append(other, RepeatPolicy=...)` | Merge frames and their attached metadata. |
| `convertUnit(sourceUnit, targetUnit, Factor=...)` | Convert values with a known or explicit factor. |
| `calculate(left, operation, right, output, Unit=...)` | Calculate two aligned variables. |
| `calculateRatio(numerator, denominator, output, Convention=...)` | Calculate a fraction or percentage. |
| `compareBaseline(target, baseline, variable, output, Operation=...)` | Compare scenarios by annual identity. |
| `checkCoverage(...)` | Check required coordinate coverage. |
| `checkBounds(...)` | Check selected values against bounds. |
| `categorize(name, value, ...)` | Annotate scenarios whose selected observations pass validation. |
| `summary()` | List series identities and row counts. |
| `head(n)`, `tail(n)` | Inspect the first or last observation rows. |
| `unstack()` | Return a wide table with year columns. |
| `toTimeseries()` | Convert to plotting-compatible series objects. |

## API migration

The former names have been removed. Update existing calls as follows:

| Former call | Replacement |
|---|---|
| `frame.timeseries()` | `frame.unstack()` |
| `frame.meta()` | `frame.getMetadata()` |
| `frame.setMeta(...)` | `frame.setMetadata(...)` |
| `frame.share(...)` | `frame.calculateRatio(...)` |
| `frame.requireData(...)` | `frame.checkCoverage(...)` |
| `frame.validate(...)` | `frame.checkBounds(...)` |

`frame.toTable()` continues to return the long observation table, and
`frame.toTimeseries()` remains an explicit series conversion. Calculations,
report schemas, metadata updates, and error identifiers are unchanged.

See [Explore an IAM database](IAMEnvironment.md) for retrieval and the
[toolbox index](index.md) for other guides.
