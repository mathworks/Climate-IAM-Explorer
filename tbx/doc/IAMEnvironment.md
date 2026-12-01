# Explore an IAM database

`iam.IAMEnvironment` is the MATLAB interface for browsing an active IAM
database. It loads the database catalogues and run list when constructed, then
lets you discover runs and retrieve annual observations as either
[`iam.IAMTimeseries`](IAMTimeseries.md) objects or an
[`iam.IAMFrame`](IAMFrame.md).

## Create an environment

Create an IIASA connection, then pass it to `iam.IAMEnvironment`:

```matlab
connection = iam.data.IIASAconnection("ngfs_phase_3");
environment = iam.IAMEnvironment(connection);
```

See [Connect to IIASA data](IIASAconnection.md) for environment selection and
connection options. Construction loads `Models`, `Scenarios`, `Variables`,
`Regions`, `RunList`, and `Metadata` from the selected database.

## Environment properties

| Property | Contents |
|---|---|
| `Environment` | Name of the active database environment. |
| `Models` | Model catalogue table. |
| `Scenarios` | Scenario catalogue table. |
| `Variables` | Variable catalogue table, including units. |
| `Regions` | Region catalogue table. |
| `RunList` | Available model/scenario runs and their run-level fields. |
| `Metadata` | Definitions for metadata fields available on runs. |

These properties are refreshed by `reloadEnvironment` and
`changeEnvironment`.

## Choose or refresh an environment

`viewEnvironments()` returns the environments provided by the connection.
Select a different environment with `changeEnvironment(name)`. The selection
can use an IIASA environment name, product name, or environment alias.
`reloadEnvironment()` reloads catalogues and runs for the current selection.

```matlab
available = environment.viewEnvironments();
environment.changeEnvironment("ngfs_phase_3");
environment.reloadEnvironment();
```

## Discover runs

Run selection methods share these filters:

| Name-value argument | Meaning |
|---|---|
| `models` | Model names or patterns. |
| `scenarios` | Scenario names or patterns. |
| `runs` | Numeric run IDs. |
| `metadata` | Struct of run metadata fields and values. |
| `strict` | `false` by default: case-insensitive substring matching. `true`: case-insensitive exact matching. `*` and `?` wildcards work in either mode. |

Omitting a selector leaves that dimension unrestricted. Metadata fields can be
specified by their normalized MATLAB field name or original IIASA label.
Available fields depend on the database. Inspect their definitions before
selecting metadata:

```matlab
metadataFields = string(fieldnames(environment.Metadata));
environment.Metadata
```

### `filterRuns`

`filterRuns(...)` returns the run IDs matching the supplied filters.

```matlab
runIDs = environment.filterRuns( ...
    models="GCAM*", scenarios="Current*", strict=false);

metadataFilter = struct(Category="Orderly");
runIDs = environment.filterRuns(metadata=metadataFilter, strict=true);
```

### `index`

`index(...)` returns a table with the `model`, `scenario`, and `version`
identity columns for matching runs.

```matlab
runs = environment.index(models="GCAM 5.3+ NGFS", strict=true);
```

### `meta`

`meta(...)` returns run identity columns with selected metadata fields. By
default, it projects no metadata. Use `fields="all"` for every field or pass
the field names to include. Set `run_id=true` to include each run's numeric
ID. The remaining run selectors are the same as for `filterRuns`.

```matlab
runMetadata = environment.meta( ...
    fields="Category", run_id=true, ...
    models="GCAM 5.3+ NGFS", strict=true);
```

### `runProperties`

`runProperties(...)` returns identity and audit fields for matching runs. The
table can include `is_default`, `run_id`, creation and update users/dates, and
lock users/dates and status, when those fields are supplied by the database.

```matlab
properties = environment.runProperties(models="GCAM 5.3+ NGFS", strict=true);
```

### Other run and catalogue helpers

- `getRunVariables(runID)` returns the variables available for a run.
- `filterVariables(patterns, strict)` returns matching variable names.
- `filterRegions(patterns, strict)` returns matching region names.

`filterVariables` and `filterRegions` use the same relaxed or strict matching
rules. `strict` defaults to `false` for both.

## Retrieve observations

Both retrieval methods support the following name-value arguments:

| Argument | Meaning |
|---|---|
| `models`, `scenarios` | Run identity selectors. |
| `runs` | Numeric run IDs. |
| `variables`, `regions` | Variable and region selectors. |
| `years` | Requested years; omit to retrieve all available years. Numeric and text year values are accepted. |
| `units`, `timeslices` | Optional database filters. |
| `strict` | Matching mode for model, scenario, variable, and region names. Defaults to `false`. |
| `progressMonitorFcn` | Optional progress callback supported by the IIASA bulk request. |

Relaxed matching is case-insensitive substring matching. Strict matching is
case-insensitive exact matching; wildcard patterns containing `*` or `?` are
also supported. A requested selection that matches no cached runs, variables,
or regions returns an empty result without making a bulk data request.

### `getTimeSeries`

`getTimeSeries(...)` retrieves observations as
[`iam.IAMTimeseries`](IAMTimeseries.md), which can be plotted or converted to
a frame.

```matlab
series = environment.getTimeSeries( ...
    models="GCAM 5.3+ NGFS", ...
    regions="World", ...
    variables="Primary Energy", ...
    years=[2020 2030 2050], strict=true);
plot(series)
```

### `getFrame`

`getFrame(...)` uses the same retrieval filters and returns an
[`iam.IAMFrame`](IAMFrame.md). It also accepts `meta` to select metadata fields
to attach to the frame's `RunInfo` table. Omit `meta` (or pass an empty string
array) for no projected metadata; use `meta="all"` for all available fields.

```matlab
frame = environment.getFrame( ...
    models="GCAM 5.3+ NGFS", ...
    regions="World", ...
    variables="Primary Energy", ...
    meta="Category", strict=true);

frame.RunInfo
frame.summary()
```

Provider metadata stays in `frame.RunInfo`. Use `frame.filter(metadata=...)`
to select by provider metadata and `frame.setMetadata(...)` for local annotations.
See [Work with annual IAM data](IAMFrame.md) for frame methods and metadata
rules.

## Read catalogue descriptions

These methods retrieve the description associated with a catalogue ID from
the active database:

| Method | Description |
|---|---|
| `getModelDocumentation(modelID)` | Model description. |
| `getScenarioDocumentation(scenarioID)` | Scenario description. |
| `getTimeseriesDocumentation(timeseriesID)` | Time-series description. |
| `getRegionDocumentation(regionID)` | Region description. |

## Method reference

| Method | Result |
|---|---|
| `viewEnvironments()` | Available IIASA environments. |
| `changeEnvironment(name)` | Changes the active database and refreshes its catalogues. |
| `reloadEnvironment()` | Refreshes the current database catalogues and runs. |
| `filterVariables(patterns, strict)` | Matching variable names. |
| `filterRegions(patterns, strict)` | Matching region names. |
| `filterRuns(...)` | Matching run IDs. |
| `getRunVariables(runID)` | Variables available for a run. |
| `index(...)` | Run model/scenario/version identities. |
| `meta(...)` | Run identities and selected metadata. |
| `runProperties(...)` | Run identity and audit properties. |
| `getTimeSeries(...)` | Selected data as `iam.IAMTimeseries`. |
| `getFrame(...)` | Selected data as `iam.IAMFrame`. |
| `getModelDocumentation(modelID)` | Model description. |
| `getScenarioDocumentation(scenarioID)` | Scenario description. |
| `getTimeseriesDocumentation(timeseriesID)` | Time-series description. |
| `getRegionDocumentation(regionID)` | Region description. |

See the [toolbox index](index.md) for the complete documentation map.
