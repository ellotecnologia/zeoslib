# Testing

All tests are built into a single DUnit program, `ZTestAll`. This guide covers
Delphi 7 on Windows.

## Requirements

- Delphi 7, with `dcc32` on the `PATH` (or set `DCC32` to its full path)
- DUnit sources, by default in `C:\dev\lib\dunit\src` (override with `DUNIT_DIR`)
- A database server, only for the suites that need one

## Quick start

From the project root:

```bat
test.cmd
```

This compiles `ZTestAll` and runs the `core` and `parsesql` suites, which need
no database.

Any arguments are passed to `ZTestAll`, replacing the defaults:

```bat
test.cmd -b -s dbc
```

In PowerShell, use `.\test.cmd`, and quote suite lists: `-s '"core,parsesql"'`.

## Building manually

```bat
cd packages\delphi7
mkdir build\testdcu
dcc32 -B ZTestAll.dpr -N"build\testdcu" -U"C:\dev\lib\dunit\src;..\..\src;..\..\src\core;..\..\src\plain;..\..\src\parsesql;..\..\src\dbc;..\..\src\component" -I"..\..\src;C:\dev\lib\dunit\src"
```

The executable is written to `packages\delphi7\build\ZTestAll.exe`. It must stay
inside the project tree, because it walks up its parent directories looking for
the `database` folder.

## Configuration

`ZTestAll` reads `database\test.properties`. `test.cmd` creates it from
`database\test_template.properties` if it does not exist. The template points to
MySQL connections, so edit it before running any database suite.

Example for Firebird 2.5:

```ini
[common]
common.connections=firebird25

[firebird25]
firebird25.liblocation=C:\bin\Firebird25\bin\fbclient.dll
firebird25.database=C:\path\to\ZeosLib.fdb
firebird25.user=SYSDBA
firebird25.password=masterkey
```

Keep the other `firebird25` keys from the template. Create the empty database
before the first run.

> **Warning:** with `rebuild=yes`, database objects are dropped and recreated on
> each run. Only use a database dedicated to testing.

The file holds credentials, so do not commit it.

## Command line options

| Option | Description |
|---|---|
| `-b` | Run in the console. Without it (and without `-x`) the DUnit GUI opens |
| `-s <suites>` | Suites to run: `core`, `parsesql`, `dbc`, `component`, `bugreport`, `performance` |
| `-n` | Do not rebuild the test databases |
| `-c <file>` | Use another configuration file |
| `-x <file>` | Write the results as XML |
| `-m <file>` | Log the executed SQL |

## Reading the results

The console runner ends with `OK: <n> tests` or with a list of failures and
errors. Check that output: the exit code is `0` even when tests fail.
