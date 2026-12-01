# Climate IAM Explorer

Climate IAM Explorer lets you browse integrated assessment model (IAM)
scenarios, retrieve annual data, and work with scenario observations in MATLAB.

## Start here

Launch the graphical explorer with:

```matlab
IAMDataExplorer
```

For a guided walkthrough, open the [Getting Started live script](mfiles/GettingStarted.m).
The `IAMdoc` function opens this documentation from MATLAB.

## Toolbox API

| Task | Main entry point | What it does |
|---|---|---|
| Connect to IAM scenario data | [`iam.data.IIASAconnection`](IIASAconnection.md) | Select an IIASA database and access its catalogues, runs, metadata, and data. |
| Explore runs and retrieve data | [`iam.IAMEnvironment`](IAMEnvironment.md) | Filter models, scenarios, variables, and regions; inspect run metadata; retrieve time series or frames. |
| Select and analyze annual observations | [`iam.IAMFrame`](IAMFrame.md) | Filter, merge, convert, calculate, validate, and summarize annual data. |
| Plot and exchange individual series | [`iam.IAMTimeseries`](IAMTimeseries.md) | Plot, combine, convert, and summarize annual series. |

## Typical workflow

```matlab
connection = iam.data.IIASAconnection("ngfs_phase_3");
environment = iam.IAMEnvironment(connection);

frame = environment.getFrame( ...
    models="GCAM 5.3+ NGFS", ...
    regions="World", ...
    variables="Primary Energy");

frame.summary()
```

The [IIASA connection guide](IIASAconnection.md) explains environment
selection. The [environment guide](IAMEnvironment.md) covers discovery and
retrieval. The [frame guide](IAMFrame.md) lists every public `IAMFrame`
property and method.

## Available operations

### `iam.IAMEnvironment`

- **Manage the active database:** `viewEnvironments`, `changeEnvironment`,
  `reloadEnvironment`; inspect `Environment`, `Models`, `Scenarios`,
  `Variables`, `Regions`, `RunList`, and `Metadata`.
- **Filter catalogues and runs:** `filterVariables`, `filterRegions`,
  `filterRuns`.
- **Retrieve data:** `getTimeSeries`, `getFrame`, `getRunVariables`.
- **Inspect runs:** `index`, `meta`, `runProperties`.
- **Read catalogue descriptions:** `getModelDocumentation`,
  `getScenarioDocumentation`, `getTimeseriesDocumentation`,
  `getRegionDocumentation`.

### `iam.IAMFrame`

- **Inspect and convert:** `toTable`, `summary`, `head`, `tail`, `unstack`,
  `toTimeseries`; properties `Models`, `Scenarios`, `Variables`, `Regions`,
  `Units`, `RunIds`, `Years`, `RunInfo`, and `Provenance`.
- **Select and combine:** `filter`, `append`.
- **Attach local scenario annotations:** `getMetadata`, `setMetadata`.
- **Transform values:** `convertUnit`, `calculate`, `calculateRatio`, `compareBaseline`.
- **Check data and label scenarios:** `checkCoverage`, `checkBounds`, `categorize`.

## Data source

The data connection documented here is IIASA. See
[Connect to IIASA data](IIASAconnection.md) to choose an environment.
