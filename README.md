# schema-change-ops

`schema-ops` applies reviewed SQL migrations to MySQL and MariaDB clusters. Every
change starts in **DEV**, is promoted to **UAT**, and only then to **PROD**. Each run is
checked before it starts, recorded on the cluster it touched, and safe to run again.

It replaces the interactive `schema-migrate.sh` script. The workflow, the
`percona.SCHEMA_CHANGELOG` audit table, the pt-online-schema-change limits and the menu
driven experience (`schema-ops guide`) are all preserved.

## Quick start

DBAs run the tool from the gateway machine, in an up-to-date checkout of `main`, with their
own database login. In UAT and PROD the tool refuses to run from uncommitted files or from a
commit that is not on `origin/main`.

```bash
git switch main && git pull     # the reviewed, merged migrations
uv sync                         # once, and after upgrades
source .venv/bin/activate       # or prefix every command with `uv run`

# Your login; anything not set is prompted for. Per environment: SCHEMA_OPS_PROD_USER, ...
export SCHEMA_OPS_USER=jdoe
```

| Task | Command |
| --- | --- |
| Check files against lint and governance rules | `schema-ops policy check` (or `lint -t INFDBA-1234 -e dev`) |
| See the rules per environment | `schema-ops policy show` |
| What has run where | `schema-ops status -t INFDBA-1234 -e uat` |
| Dry run: every check, nothing changed | `schema-ops plan -t INFDBA-1234 -e uat` |
| Apply | `schema-ops apply -t INFDBA-1234 -e dev` |
| Apply in PROD | `schema-ops apply -t INFDBA-1234 -e prod --confirm prod` |
| Promote to the next environment | `schema-ops promote INFDBA-1234 --to uat` |
| Menus instead of options | `schema-ops guide` |

Options of `plan` and `apply` used most often:

| Option | Effect |
| --- | --- |
| `-c dba-accounts-db`, `-g <group>`, `-l tier=critical` | Only these clusters, groups or labels |
| `-f <file>.sql` | Only one file of the ticket |
| `--allow-destructive` | Permit drops, truncates and renames; recorded as a waiver |
| `--override-gate "reason"` | Emergency only: run without proof of the lower environment; recorded |
| `--alter-strategy auto\|pt-osc\|direct` | How `ALTER TABLE` runs; UAT and PROD allow `auto` and `pt-osc` |
| `--json` | Machine-readable output |

Every command accepts `--help`. The full workflow, from a developer's `schema-ops new`
to PROD, is in [The workflow](#the-workflow).

## Install

You need [uv](https://docs.astral.sh/uv/) and Python 3.12 or later.

```bash
uv sync
uv run schema-ops --help
```

Applying `ALTER TABLE` online also needs `pt-online-schema-change` (Percona Toolkit) on
the `PATH`. The Docker image ships with it:

```bash
docker compose build
docker compose run --rm schemamig guide
```

## The workflow

One Jira ticket and one merge request carry a change through all three environments. The
examples use the DBA team's `INFDBA` project key; see [Ticket keys](#ticket-keys) to use
another.

| Step | Who | Command |
| --- | --- | --- |
| 1. Create the migration in DEV | Developer | `schema-ops new` |
| 2. Check it | Developer | `schema-ops lint -t INFDBA-1234 -e dev --fix` |
| 3. Open the pull request | Developer | push; CI comments the migration summary on it |
| 4. Apply in DEV | DBA | `schema-ops apply -t INFDBA-1234 -e dev` |
| 5. Promote to UAT and commit the new folder | DBA | `schema-ops promote INFDBA-1234 --to uat` |
| 6. Apply in UAT | DBA | `schema-ops apply -t INFDBA-1234 -e uat` |
| 7. Promote to PROD and commit the new folder | DBA | `schema-ops promote INFDBA-1234 --to prod` |
| 8. Apply in PROD, then merge | DBA | `schema-ops apply -t INFDBA-1234 -e prod --confirm prod` |

Run `schema-ops plan` with the same options as `apply` at any point. It runs every
safety check and prints the statements that would execute, and changes nothing.

Prefer menus? `schema-ops guide` walks through the same actions with numbered prompts.

## Commands

| Command | Purpose |
| --- | --- |
| `new` | Create a migration file in DEV and open it in `$EDITOR` |
| `list`, `show`, `edit`, `delete` | Browse and maintain migration files |
| `lint` | Check syntax, one schema per file, idempotency and the governance rules; `--fix` adds guards |
| `policy show`, `policy check` | Show the governance rules per environment; check migration files against them (CI runs it on pull requests) |
| `status` | Show executed and pending files per cluster |
| `plan` | Dry run of `apply` |
| `apply` | Execute pending migrations |
| `promote` | Copy a ticket to the next environment |
| `check-promotions` | Fail if a UAT or PROD migration was not promoted from the environment below; CI runs it on pull requests |
| `summary` | Describe migration files for a reviewer; `--markdown` prints the PR comment |
| `inventory list`, `inventory validate` | Inspect and validate configuration |
| `guide` | Interactive, menu driven mode |

Every command accepts `--help`. `plan`, `apply` and `status` accept `--json`.

## Migration files

Files live at `migrations/<env>/<cluster or group>/<ticket>/<timestamp>__<schema>__<change>.sql`.

- A file changes a single schema. Create one file per schema.
- Do not qualify table names with the schema. `USE <schema>;` at the top is enough.
- `new` checks whether the schema exists on the target cluster in DEV. If it does, the file
  starts with `USE <schema>;` only. If it does not, `new` says so and asks before adding
  `CREATE DATABASE IF NOT EXISTS <schema>;`, so a mistyped name never quietly becomes a new
  database. Declining asks for the name again in `guide`, and stops `new`. Without a
  terminal, pass `--create-schema` or `--no-create-schema`. A `create_database` migration
  always creates the schema. The check connects with the DEV credentials, which are read
  from `SCHEMA_OPS_DEV_USER`/`_PASSWORD` or asked for.
- `DELIMITER` and stored routines are not supported.
- Never edit a file after it has been applied. Add a new migration instead. An edited file
  is refused.

### Idempotency

`lint --fix` adds `IF NOT EXISTS` and `IF EXISTS` guards. MariaDB accepts guards inside
`ALTER TABLE` (`ADD COLUMN IF NOT EXISTS`); MySQL does not, so for MySQL clusters only
`CREATE`/`DROP` of databases and tables are guarded, and the MariaDB-only forms are
reported as errors. On both engines a failed run resumes from the statement that failed,
because the changelog records how many statements completed.

## Promotion: DEV, then UAT, then PROD

Every migration goes through DEV, then UAT, then PROD, in that order and without skipping a
step. Never create or copy files under `migrations/uat/` or `migrations/prod/` by hand; use
`promote`. The tool refuses to run a migration that skipped a step, and
[a CI check](#promotion-order-check-on-pull-requests) fails the pull request that adds one.

The order is set by `promotion_order` in `config/settings.yaml`.

- `new` only writes to the first environment.
- `promote` moves a ticket exactly one step, and refuses if the copy already exists.
- Before promoting, the tool connects to the lower environment and requires every file of
  the ticket to be recorded as `Executed` on every cluster. If the lower environment
  cannot be reached from where you are, pass `--attest "reason"`; the reason is recorded.
- Schema names are the same in DEV, UAT and PROD, so promotion copies the SQL unchanged.
  If your schemas do carry an environment suffix (for example `app_test` in UAT), set
  `schema_suffix` per environment in `config/settings.yaml`. Promotion then renames schema
  identifiers only, leaving column and table names alone.
- Each promoted folder contains `promotion.yaml`: source environment, checksums, who
  promoted it and how it was verified. Commit it with the SQL.
- `plan` and `apply` in UAT and PROD refuse files that have no promotion record, were added
  directly in that environment, or were edited after promotion.

Emergency change that cannot go through the lower environments? Use
`apply --override-gate "reason"`. The reason is printed and stored in the run report. The CI
check has no override: merging such a file takes someone who may bypass the required check.

## Safety checks

| Check | Behaviour |
| --- | --- |
| File validation | Lint errors stop the run before any cluster is contacted |
| Governance | The rules in [Governance](#governance) are checked again right before the run |
| Destructive SQL | `DROP`, `TRUNCATE`, `DELETE`/`UPDATE` without an effective `WHERE`, column drops, renames, `DROP USER` and `REVOKE` need `--allow-destructive` |
| Metadata locks | Every DDL waits at most `ddl_lock_wait_timeout_seconds` (10 by default) for a table's metadata lock |
| Promotion gate | UAT and PROD only run SQL that came through the environment below |
| Connectivity | An unreachable primary fails that cluster with a clear message |
| Engine | The server must match the engine recorded in the inventory |
| Writable primary | A node with `read_only` (or `super_read_only` on MySQL) is refused |
| One run at a time | A `GET_LOCK` advisory lock per cluster stops concurrent migrations |
| Already executed | Files recorded as `Executed` are skipped |
| Drift | A file whose content changed after it was executed is refused, by `apply` and by `promote` |
| Replica lag | In UAT and PROD, a replica more than 3 seconds behind fails the check |
| Table size | When an ALTER may go to pt-osc, reports each table's size and the free disk it needs; warns at 10 GiB or more, never blocks (see [Disk space for pt-osc](#disk-space-for-pt-osc)) |
| PROD confirmation | `apply` in PROD needs `--confirm prod`, or typing `prod` at the prompt |

### Online schema changes

Each `ALTER TABLE` is routed one statement at a time. In UAT and PROD the strategy is
`auto`:

1. The tool first runs the ALTER directly with `ALGORITHM=INSTANT` added. MySQL and MariaDB
   accept that only when the change is a metadata-only edit, such as adding a column or
   changing a default, so it finishes in milliseconds whatever the table size.
2. If the server refuses INSTANT for that change (errors 1845 and 1846, and MySQL's 4092 and
   4170), the same statement runs through pt-online-schema-change instead. Nothing was
   changed by the refused attempt.
3. The INSTANT attempt waits at most `instant_lock_wait_timeout_seconds` (3 by default) for
   the table's metadata lock, because new queries on the table queue behind it while it
   waits. If a long transaction holds the lock, the statement goes to pt-osc instead of
   stalling the application.

If you write `ALGORITHM=INSTANT` yourself the statement is treated the same way. Any other
`ALGORITHM` (`INPLACE`, `COPY`) goes straight to pt-osc. A table rename always runs directly,
because pt-osc cannot rebuild a table into a new name. A few ALTER forms, such as partition
maintenance, take no `ALGORITHM` clause at all; when adding it causes a syntax error, the
statement also goes to pt-osc. Every other error from the INSTANT attempt fails the step, as
it would have under pt-osc.

`plan` shows each ALTER as `[instant-or-pt-osc]`, and the result of `apply` and the JSON
report show which path each one took, for example `[instant] ALTER TABLE orders ...` or
`[pt-osc] ALTER TABLE orders ... (INSTANT refused: 1846 ...)`.

`CREATE INDEX` and `DROP INDEX` do the same work as `ALTER TABLE ... ADD INDEX` and
`... DROP INDEX`, so the tool rewrites them into that form and they follow the same
strategy. When an index-only ALTER runs directly, the tool adds `ALGORITHM=INPLACE,
LOCK=NONE` (unless the file sets them, and except for FULLTEXT and SPATIAL indexes), so the
server refuses instead of silently blocking writes. `ALGORITHM` and `LOCK` clauses are
removed from the specification handed to pt-osc, which rebuilds the table its own way.

DEV runs every ALTER directly. Override per run with `--alter-strategy auto`, `direct` or
`pt-osc`. In interactive use `apply` asks which strategy to use, with the environment's
setting as the default.

The pt-osc limits are in `config/settings.yaml` under `pt_osc` and default to the values
the script used: `--max-load` and `--critical-load` of `Threads_running=1500`,
`lock_wait_timeout=1`, `--max-lag 3s`, replica lag checking, the `percona.dsns` recursion
table and `--no-drop-old-table`. The old table is left in place for you to drop.

### Disk space for pt-osc

pt-osc builds a full copy of the table next to the original. With row-based binary logging,
every copied row is also written to the binlog, on the primary and on every replica. Because
`--no-drop-old-table` keeps the old table, that space is not given back until someone drops
`_<table>_old`. Plan for free disk of at least twice the table's size on each server.

Before any ALTER that may go to pt-osc (`pt-osc`, or `auto` in case INSTANT is refused),
`plan` and `apply` read the table's data and index size from `information_schema.TABLES`
and show it as the `table-size` check:

```text
  check table-size: WARNING - pt-osc may rebuild app.orders 42.0 GiB (needs ~84.0 GiB free).
  app.orders is at or above the 10.0 GiB warning size: make sure the primary and every
  replica have at least 2x the table size free on the data and binlog disks before you apply
```

The check is advisory: it never stops a run. The tool connects with your database login only,
and MySQL has no SQL view of free disk, so it cannot see how much space a server has. Run
`plan` first and check free disk on the servers (or in your monitoring) before `apply` when
the warning appears. On MySQL 8 the tool sets `information_schema_stats_expiry = 0` for its
own session so the size is current rather than up to a day old.

Two settings under `pt_osc` in `config/settings.yaml` control it:

| Setting | Default | Meaning |
| --- | --- | --- |
| `table_size_warning_gb` | `10` | Warn when a table is at least this many GiB; `null` turns the check off |
| `free_space_factor` | `2.0` | Free disk to ask for, as a multiple of the table size |

## Governance

Every rule is defined once, in `schema_change_ops/governance`, with a severity per
environment. The same rules run in three places:

1. `schema-ops lint` and `schema-ops policy check`, while the migration is written;
2. the **Migration policy** check on every pull request;
3. `plan` and `apply`, right before anything runs. Nothing changes if a rule blocks.

`schema-ops policy show` prints the effective rules:

| Rule | Default | What it catches |
| --- | --- | --- |
| `syntax` | error | A typo in the leading keywords (`CRATE TABLE`, `ALTR TABLE`) or a CREATE TABLE/INSERT/UPDATE/DELETE that does not parse |
| `set-global` | error | `SET GLOBAL`, `SET PERSIST`, `@@global.` |
| `binlog-disabled` | error | Any change to `sql_log_bin`; replicas would miss the change |
| `session-variable` | warning | `SET` of a session variable outside `allowed_session_variables` |
| `literal-password` | error | `IDENTIFIED BY '...'`, `PASSWORD('...')`: a plaintext password in git |
| `account-change` | warning | `CREATE/ALTER/DROP USER`, roles, `GRANT`, `REVOKE` |
| `destructive` | error, waived by `--allow-destructive` | Drops, truncates, renames, unfiltered or `WHERE 1=1` DML, `DROP USER`, `REVOKE` |
| `unclassified-statement` | warning in DEV, error in UAT/PROD | Statements the tool does not recognise, outside `allowed_other_statements` |
| `blocking-alter` | warning in DEV, error in UAT/PROD | `ALGORITHM=COPY`, `LOCK=SHARED`, `LOCK=EXCLUSIVE` |
| `column-type-change` | warning | `MODIFY`/`CHANGE COLUMN`: a table rebuild that can truncate data |
| `primary-key` | error | A new table without a `PRIMARY KEY` |
| `storage-engine` | error | `ENGINE=` outside `allowed_engines` (default `InnoDB`) |
| `character-set` | warning in DEV, error in UAT/PROD | A schema, table or column charset/collation outside `allowed_charsets` (default `utf8mb4`) |
| `naming` | warning | Table, column or index names that break `naming_pattern` (default lower snake case), and unnamed indexes |
| `float-type` | warning | `FLOAT`/`DOUBLE` columns; use `DECIMAL` for exact values |
| `timestamp-type` | info | `TIMESTAMP` columns, which end in 2038; consider `DATETIME` |
| `auto-increment-type` | warning | `AUTO_INCREMENT` on a signed or small integer |
| `foreign-key` | warning | `FOREIGN KEY` constraints, which pt-online-schema-change handles poorly |
| `check-constraint` | warning | `CHECK` constraints; validate in the application |
| `wide-varchar` | warning | `VARCHAR` wider than `max_varchar_length` (default 255) |
| `enum-type` | warning | `ENUM`/`SET` columns: changing the list needs an `ALTER` |
| `uuid-primary-key` | warning | A primary key of type `UUID`, `CHAR(32/36)`, or with `DEFAULT UUID()`: random keys fragment InnoDB |
| `generated-column` | warning | Virtual or stored (`PERSISTENT`) generated columns |
| `stored-program` | warning in DEV, error in UAT/PROD | `CREATE`/`ALTER` of a trigger, function, procedure or event; triggers clash with pt-osc |
| `view` | warning | `CREATE`/`ALTER VIEW`: check its `DEFINER` and `ALGORITHM` |
| `column-comment` | off (opt in) | A new column without `COMMENT` |
| `not-null-default` | warning | A column added `NOT NULL` without a `DEFAULT` |
| `insert-column-list` | warning | `INSERT` without a column list |
| `alter-strategy` | error | An ALTER strategy outside the environment's `allowed_alter_strategies` |
| `clean-checkout` | error | `apply` from uncommitted files, or from a commit not on `origin/main`, where `require_clean_checkout` is set |

A rule with a waiver never fails lint or the pull request check: it only stops an
accidental apply, and the run report records the waiver. Teams tune everything in the
`governance` block of `config/settings.yaml`, for all environments or for one, without code
changes. A rule name the tool does not know is a configuration error.

The schema design rules read `naming_pattern`, `allowed_engines`, `allowed_charsets` and
`max_varchar_length` from the same block. The `syntax` rule catches typos and statements
that do not parse, but the database stays the final judge of syntax: always apply to DEV
first.

The shipped configuration allows only `auto` and `pt-osc` in UAT and PROD, and requires a
clean checkout of `origin/main` there. Run `git fetch` before applying a freshly merged
change. The Docker image has no `.git` folder: CI builds it with
`SCHEMA_OPS_BUILD_SHA` set to the commit, and that stands in for the git checks.

Run reports now record the operator (`SCHEMA_OPS_OPERATOR`, or the login name), the git
commit, and every governance warning and waiver.

## Many clusters

Clusters are declared in `config/inventory/*.yaml`. A **group** names several clusters, and
a migration created with `new --cluster <group>` rolls out to all of them.

```bash
schema-ops plan  -t INFDBA-1234 -e prod                      # every cluster of the ticket
schema-ops apply -t INFDBA-1234 -e prod --label tier=low     # filter by label
schema-ops apply -t INFDBA-1234 -e prod -c dba-main-db       # one cluster
schema-ops apply -t INFDBA-1234 -e prod --concurrency 20 --max-failures 2
```

A rollout migrates the canary cluster first and stops if it fails. The remaining clusters
run in batches with bounded concurrency, and the rollout stops once failures exceed
`max_failures`. Clusters that were not attempted are reported as `aborted`.

State lives in each cluster's own changelog, so running the same command again continues
where the rollout stopped. `apply` writes a JSON run report under `reports/` and exits
non-zero if any cluster failed.

## Ticket keys

Migration folders are named after the Jira ticket that requested the change, for example
`migrations/dev/dba-main-db/INFDBA-1234/`. `INFDBA` is the DBA team's Jira project key and
is only the default. Set your own team's key in `config/settings.yaml`:

```yaml
ticket_prefix: DBAOPS      # tickets are then DBAOPS-1234
```

Tickets must look like `<ticket_prefix>-<number>`. For anything else, such as accepting two
Jira projects, set `ticket_pattern` to a full regular expression:

```yaml
ticket_pattern: "^(INFDBA|DBAOPS)-[0-9]+$"
```

Ticket keys are upper-cased, and only letters, digits, `_` and `-` are ever accepted,
because they become folder names. The changelog column that stores the ticket is still
called `infdba`, so existing tables keep working.

## Configuration

| File | Content |
| --- | --- |
| `config/settings.yaml` | Promotion order, per-environment host templates, optional schema suffix, pt-osc limits, rollout policy |
| `config/inventory/*.yaml` | Clusters (engine, labels, optional explicit hosts) and groups |

Credentials are never passed on a command line. Set them in the environment, or leave
them unset to be prompted:

| Variable | Meaning |
| --- | --- |
| `SCHEMA_OPS_USER`, `SCHEMA_OPS_PASSWORD` | Used for every environment |
| `SCHEMA_OPS_<ENV>_USER`, `SCHEMA_OPS_<ENV>_PASSWORD` | Override for one environment, e.g. `SCHEMA_OPS_PROD_USER` |
| `SCHEMA_OPS_ROOT` | Checkout that holds `config/` and `migrations/` (default: current directory) |
| `EDITOR` | Editor used by `new` and `edit` (default: `vi`) |

Inside the `dba-tools-db` Nomad namespace the environment is taken from
`NOMAD_META_ENVIRONMENT`, so `--env` can be omitted.

## The changelog table

Every environment has its own `percona` schema, so each changelog records what ran in
that environment. DBAs apply from the gateway machine with their own database login, so
`executed_by` names the person.

`percona.SCHEMA_CHANGELOG` keeps its original columns and unique key, so rows written by
the script still count. It holds one row per file, with the latest attempt. The tool adds
these columns the first time it runs on a cluster; nobody fills them in by hand:

| Column | Filled with |
| --- | --- |
| `checksum` | SHA-256 of the file, to refuse files edited after they ran |
| `statements_done` | Statements completed, so a failed run resumes where it stopped |
| `duration_ms`, `error` | How long the file took, and why it failed |
| `run_id` | The run, matching the run report in `reports/` |
| `git_sha` | The commit the run came from (always merged `main` in UAT and PROD); `NULL` outside a git checkout |
| `override_reason` | The `--override-gate` reason, when the promotion gate was overridden |
| `waived_rules` | Governance rules waived for the file, for example `destructive` for `--allow-destructive` |

`status` is `Started`, `Executed` or `Failed`.

`percona.SCHEMA_CHANGELOG_HISTORY` is append-only: one row per attempt at a file, with
the same audit fields, the statement it resumed from, and `started_at` and `finished_at`.
A retry overwrites the changelog row but adds a history row, so failed attempts and
granted exceptions stay on record:

```sql
SELECT started_at, executed_by, status, resumed_at_statement, statements_done, error
FROM percona.SCHEMA_CHANGELOG_HISTORY
WHERE infdba = 'INFDBA-1234' AND migration_file = '20261210180614__employee__create_table.sql'
ORDER BY id;
```

## CI/CD

GitHub Actions runs `.github/workflows/ci.yml` on every push:

| Job | What it does |
| --- | --- |
| Lint, types and security | Ruff format and lint, strict mypy, Bandit, inventory validation |
| Unit tests | pytest with an 85% coverage floor, on Python 3.12 and 3.13 |
| Integration | Testcontainers against MySQL 8.0 and 8.4 and MariaDB 10.11 and 11.4, with pt-online-schema-change installed |
| Docker image | Builds the image on every push; pushes it to `ghcr.io/<owner>/schema-change-ops` from `main` and from version tags such as `2.1.0` |

### Promotion order check on pull requests

`.github/workflows/promotion-order.yml` runs on every pull request and fails when a UAT or
PROD migration was not promoted from the environment below. For every ticket the pull
request touches, `schema-ops check-promotions` requires that each UAT and PROD file:

- has a `promotion.yaml` written by `promote`, from DEV to UAT or from UAT to PROD;
- is listed in that record and was not edited after it was promoted;
- still has its source file in the environment below, unchanged since the promotion.

The reason also appears with a ❌ in the migration summary comment. To fix a failure, create
the migration in DEV with `schema-ops new`, apply it, and `promote` it one step at a time.

CI has no database access, so it cannot tell whether the migration was executed in the
environment below. `promote` checks that, unless it was run with `--attest`.

A failing check only warns until it is required. To block the merge, add a rule for `main`
under Settings > Rules > Rulesets (or Settings > Branches) that requires a pull request and the
status check **Promotion order**. GitHub offers these rules on public repositories, and on
private ones with a paid plan (Pro, Team or Enterprise).

Only tickets the pull request touches are checked, so older files do not block new work. Run
`schema-ops check-promotions` without arguments to check every ticket in the repository.

### Migration policy check on pull requests

`.github/workflows/migration-policy.yml` runs `schema-ops policy check` on every added
or changed migration file, at the severities of that file's environment. When
`config/` changes, every migration file is checked again. Make **Migration policy** a
required check the same way as **Promotion order**. For DBA review of UAT and PROD files,
add a `CODEOWNERS` entry such as `/migrations/uat/ @your-org/dba` and
`/migrations/prod/ @your-org/dba`, and require code owner review in the ruleset.

### Migration summary on pull requests

`.github/workflows/migration-summary.yml` runs on every pull request that touches
`migrations/`. It lists the `.sql` files the pull request adds or changes, runs
`schema-ops summary --markdown` on them and posts the result as one comment: environment,
cluster, schema (marked "new" when the file creates it), ticket, file name, lint and
destructive-change results, and the SQL itself. Each push edits the same comment instead of
adding another. Pull requests from forks are skipped, because their token cannot comment.

The summary is built in CI from the files in the pull request, not from the developer's
machine. That way it is always there, needs no GitHub CLI or token on laptops, matches what
will be merged, and stays correct when files are edited after `new`. To see it locally, run
`schema-ops summary --markdown <files>`, or `schema-ops summary -t INFDBA-1234 -e dev`.

### Using GitLab instead

The repository also carries an equivalent GitLab pipeline at `docs/ci/gitlab-ci.yml`. It
is not run on GitHub. To move the project to GitLab:

1. Copy `docs/ci/gitlab-ci.yml` to `.gitlab-ci.yml` at the repository root.
2. Delete `.github/workflows/`, so only one pipeline is maintained.
3. Make sure the GitLab runner can run Docker in Docker. The integration job uses the
   `docker:dind` service and sets `TESTCONTAINERS_HOST_OVERRIDE`.
4. For the merge request comment, create a project access token with the `api` scope and
   the Reporter role, and store it as a masked CI/CD variable named
   `SCHEMA_OPS_GITLAB_TOKEN`. The `migration-summary` job posts and updates one note on
   the merge request, as the GitHub workflow does.
5. The `promotion-order` job fails merge requests that skip an environment. Turn on
   "Pipelines must succeed" in the merge request settings to block the merge.
6. The image is pushed to the project's GitLab container registry
   (`$CI_REGISTRY_IMAGE`) instead of GHCR. `docker-compose.yml` already reads
   `CI_REGISTRY_IMAGE` and `CI_REGISTRY_IMAGE_TAG`.

Keep the two files in step if you change one while both still exist.

## Development

```bash
uv sync
uv run pre-commit install

uv run ruff format .           # format
uv run ruff check .            # lint
uv run mypy                    # strict type check
uv run bandit -c pyproject.toml -r src
uv run pytest --cov            # unit tests, no database needed
uv run pytest -m integration   # real MySQL and MariaDB via Testcontainers; needs Docker
```

The integration matrix is MySQL 8.0 and 8.4 and MariaDB 10.11 and 11.4. Narrow it with
`SCHEMA_OPS_TEST_IMAGES=mariadb:11.4`.

```
src/schema_change_ops/
  cli/            Typer commands and the guided mode
  config/         Pydantic models for settings, inventory and credentials
  domain/         Environment, Engine, Migration
  store/          Migration files on disk, promotion and lineage
  sql/            Statement splitting, lint rules, idempotency guards, schema renaming
  db/             Connections and the changelog repository
  safety/         Preflight checks and the advisory lock
  execution/      Planning, direct execution, pt-osc, per-cluster orchestration
  fleet/          Canary and batched rollout across clusters
  service.py      Use cases shared by the commands
```
