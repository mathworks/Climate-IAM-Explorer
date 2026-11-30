# Connect to IIASA data

`iam.data.IIASAconnection` connects the toolbox to an IIASA scenario database.
Pass the connection to [`iam.IAMEnvironment`](IAMEnvironment.md) to discover
runs and retrieve data.

## Select an environment

The constructor accepts an optional environment name, username, and password,
in that order. With no credentials, it uses the connection's guest access.

```matlab
connection = iam.data.IIASAconnection("ngfs_phase_3");
environment = iam.IAMEnvironment(connection);
```

If you do not specify an environment, use `connection.getEnvironments()` to
see the available choices, then set `connection.Environment` to an environment
name, product name, or alias before creating the `IAMEnvironment`.

```matlab
connection = iam.data.IIASAconnection();
available = connection.getEnvironments();
connection.Environment = "ngfs_phase_3";
environment = iam.IAMEnvironment(connection);
```

The selected value is available as `connection.Environment`; the resolved
service configuration is returned by `connection.getEnvironmentConfig()`.

## Account credentials

For an environment that requires an account, the constructor accepts a
username and password after the environment name. Keep the password in the
MATLAB Vault instead of writing it into a script. `setSecret` prompts for the
password once; the constructor currently accepts the retrieved value as its
third input.

```matlab 
% Run once at the MATLAB prompt. MATLAB prompts for the password. 
setSecret("IIASAPassword"); 

% In the script that creates the connection: 
connection = iam.data.IIASAconnection( ... 
    "ngfs_phase_3", "my-user", getSecret("IIASAPassword")); 
environment = iam.IAMEnvironment(connection); 
``` 

Do not commit the password or save it in a project file. See MATLAB's
`setSecret` and `getSecret` documentation for vault management.

## Connection options

| Property or method | Purpose |
|---|---|
| `Environment` | Selects or reports the active IIASA environment. |
| `DefaultRunsOnly` | When true (the default), the run catalogue contains default runs only. Set false to include non-default runs when the catalogue is loaded. |
| `getEnvironments()` | Returns the available environment table. |
| `getEnvironmentConfig()` | Returns configuration for the active environment. |
| `setConnectionOptions(name, value)` | Changes an HTTP connection option by property name. |

Set `DefaultRunsOnly` before constructing or refreshing the environment so its
`RunList` reflects that choice. To reload catalogues after changing the active
environment, use `environment.reloadEnvironment()`.

## IIASA data and catalogue methods

The connection methods used by `iam.IAMEnvironment` include:

- `getRefs()` and `getRunsList()` to load catalogues and available runs.
- `getRunDetails(runID)` to list variables for a run.
- `getCurrentData(...)` to retrieve data for the connection's current model
  and scenario selection.
- `getBulkData(...)` and `getBulkDataWithProgressMonitor(...)` to retrieve
  selected annual observations.
- `getMetadataCategories()`, `getMetadataDetails(category)`, and
  `getMetadata(...)` to inspect or retrieve run metadata.
- `getDocumentation(type, ID)` to fetch catalogue descriptions.

The connection also exposes `getAllModels()`, `getAllScenarios()`, and
`getAllTimeSeries()` for catalogue tables. In typical use, call the
corresponding `IAMEnvironment` methods instead of calling these lower-level
methods directly.

See [Explore an IAM database](IAMEnvironment.md) for filtering and retrieval
examples, and the [toolbox index](index.md) for all guide topics.
