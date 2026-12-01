# Climate IAM Explorer

[![Open in MATLAB Online](https://www.mathworks.com/images/responsive/global/open-in-matlab-online.svg)](https://matlab.mathworks.com/open/github/v1?repo=mathworks/Climate-IAM-Explorer&project=matlab.toml)
[![View Climate IAM Explorer on File Exchange](https://www.mathworks.com/matlabcentral/images/matlab-file-exchange.svg)](https://www.mathworks.com/matlabcentral/fileexchange/82550-climate-iam-explorer)
[![MATLAB](https://github.com/mathworks/Climate-IAM-Explorer/actions/workflows/ci.yml/badge.svg)](https://mathworks.github.io/Climate-IAM-Explorer/results.html)
[![coverage](https://img.shields.io/badge/dynamic/xml?url=https://mathworks.github.io/Climate-IAM-Explorer/coverage.xml&query=round%28//coverage/@line-rate%2A100%29&suffix=%25&label=coverage)](https://mathworks.github.io/Climate-IAM-Explorer/coverage.html)

This repository contains tools for exploring integrated assessment model (IAM) results and [examples](examples/README.md) showing how to use this information in financial applications. The tools provide access to the [scenario databases](https://iiasa.ac.at/models-tools-data/search?f%5B0%5D=model_format%3A320) hosted by the IIASA Energy program and can be extended to your own custom models.

These databases contain projections of CO2 emissions, energy prices, population, and other quantities under different climate scenarios. Each scenario describes a possible trajectory based on assumptions about policy, technology, and socioeconomic development. To understand how the scenarios are built and interpret their results, consult the technical documentation for each database. In particular:

- [IAMC 1.5°C scenario resource — Huppmann et al., Nature Climate Change (2018)](https://www.nature.com/articles/s41558-018-0317-4)
- [NGFS Climate Scenarios Database — Phase V](https://www.ngfs.net/en/publications-and-statistics/publications/ngfs-climate-scenarios-central-banks-and-supervisors-phase-v)

Climate IAM Explorer complements the [IIASA Scenario Explorer](https://data.ene.iiasa.ac.at/auth/#/) by making scenario data available directly in MATLAB.

The toolbox provides two entry points: a MATLAB API to the [IIASA RESTful interface](https://documenter.getpostman.com/view/1057691/SWE6Zcmd#a361ba3a-9c0b-47f5-be21-58202dd6c804) and a MATLAB app with a graphical interface to the same data. Use the app to search and preview trajectories across models, scenarios, and regions, collect results in a workbook, and export selected data to the MATLAB workspace.

![Climate IAM Explorer main Search tab showing scenario search results and an emissions preview](tbx/doc/images/search.png)

*Main Search tab with illustrative data.*

## Install and launch

In MATLAB, open **Add-Ons**, search for **Climate IAM Explorer**, and install it. You can also find the toolbox on [MathWorks File Exchange](https://www.mathworks.com/matlabcentral/fileexchange/82550-climate-iam-explorer).

In MATLAB R2026b or later, you can install it from the Command Window:

```matlab
mpminstall("ClimateIAMExplorer")
```

Launch the app from the **Apps** tab or run:

```matlab
IAMDataExplorer
```

An internet connection is needed to browse and download online scenario data. Downloaded data can be analyzed locally in MATLAB.

## Explore data in the app

1. **Connect to a database.** Choose a database on the login page. Use guest access for public data, or sign in with your IIASA account where required. The app initially selects NGFS Phase 5.
2. **Find the data you need.** Search by model, scenario, variable, and region. Preview the results, or use the filters to inspect a particular model and scenario run.
3. **Build a workbook.** Send selected results to the workbook to collect data from multiple queries. Select models, scenarios, variables, and regions to compare their trajectories with line or bar charts.
4. **Continue in MATLAB.** Export selected data or the whole workbook to the workspace as an `iam.IAMFrame` for further analysis.

## Retrieve data with the MATLAB API

Use the API to make repeatable queries and work directly with annual observations. This example retrieves global CO2 emissions from GCAM models in the NGFS Phase 5 database:

```matlab
connection = iam.data.IIASAconnection("ngfs_phase_5");
environment = iam.IAMEnvironment(connection);

frame = environment.getFrame( ...
    models="GCAM*", ...
    variables="Emissions|CO2", ...
    regions="World", ...
    strict=true);

% Inspect the available series.
frame.summary()

% Compare the retrieved trajectories.
series = frame.toTimeseries();
if ~isempty(series)
    figure;
    plot(series, LineWidth=1.5);
end
```

`strict=true` selects exact names while still allowing wildcard patterns such as `GCAM*`. The default is case-insensitive substring matching. Available models, scenarios, and variables depend on the database; inspect `environment.Models`, `environment.Scenarios`, and `environment.Variables` to discover them. Use `connection.getEnvironments()` to list databases.

### Work with downloaded data

`iam.IAMFrame` keeps annual observations together with their model, scenario, region, variable, unit, and version labels. You can:

- Filter and combine datasets while retaining source metadata.
- Attach local scenario annotations and select data by metadata.
- Convert units, calculate ratios, and compare scenarios against a baseline.
- Check required data coverage and value bounds, with reports identifying missing data and violations.

For direct plotting, `iam.IAMTimeseries` provides line and bar charts. Convert between frames and time series to move between analysis and plotting.

## Guides and API reference

Run `IAMdoc` in MATLAB to open the installed documentation. The same guides are available in this repository:

| Guide | What it covers |
|---|---|
| [Getting started](tbx/doc/index.md) | Toolbox overview and a typical workflow. |
| [Connect to IIASA](tbx/doc/IIASAconnection.md) | Database selection, guest access, credentials, and connection options. |
| [Explore an IAM database](tbx/doc/IAMEnvironment.md) | Catalogue discovery, run metadata, filtering, and data retrieval. |
| [Work with annual IAM data](tbx/doc/IAMFrame.md) | Data selection, metadata, calculations, unit conversion, and validation. |
| [Work with IAM time series](tbx/doc/IAMTimeseries.md) | Series inspection, conversion, plotting, and calculations. |

## Financial applications

The [examples](examples/README.md) show how climate data can support financial analysis:

- [Loan portfolio climate stress testing](examples/Loan%20Portfolio%20Climate%20Stress%20Test/README.md): derive energy-sector market-share shocks from IAM scenarios and assess their effects on infrastructure loans.
- [Pricing weather derivatives](examples/Pricing%20Weather%20Derivatives/README.md): retrieve temperature data, model and simulate temperature dynamics, and calculate heating degree days for weather derivatives.

## Support and license

Report bugs and request features through [GitHub Issues](https://github.com/mathworks/Climate-IAM-Explorer/issues). See the published [test results](https://mathworks.github.io/Climate-IAM-Explorer/results.html) and [coverage report](https://mathworks.github.io/Climate-IAM-Explorer/coverage.html) for automated checks.

The toolbox is distributed under the [license](license.txt) included in this repository. Data providers' terms apply to their datasets.
