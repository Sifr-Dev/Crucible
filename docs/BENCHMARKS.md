# Benchmarks

The benchmark measures scheduling and cache behaviour on a synthetic graph. It
does not measure compiler throughput, disk throughput or memory use.

## Machine

| Item | Value |
|---|---|
| CPU | AMD Ryzen 7 7435HS, 8 cores, 16 threads |
| Memory | 16 GB |
| Kernel | Linux 7.3.6 x86-64 |
| JDK | OpenJDK 27.0.1.1 |
| Maven | 3.10.0 |

## Method

`bench/crucible-benchmark.sh` generates a graph of `width x levels` targets. Each
target sleeps 20 ms and writes one declared output file. A target in level `n`
depends on two targets in level `n-1`: the same index and the next index modulo
the width. The graph has 48 targets, enough to fill eight workers, and four
levels, so the critical path is four target executions.

The script measures:

- `plan` five times through the CLI, including JVM startup;
- one cold run in a fresh directory and one warm run in the same directory for
  1, 2, 4 and 8 workers;
- a failing graph with one root and 39 transitive dependents.

```sh
mkdir -p target/bench target/bench-tmp
TMPDIR="$PWD/target/bench-tmp" bench/crucible-benchmark.sh "$PWD/target/bench" 12 4
```

## Results

48 targets, 12 wide and 4 levels deep, 20 ms of work per target:

| Workers | Cold (ms) | Warm (ms) | Cache hits |
|---|---|---|---|
| 1 | 1410 | 184 | 48 |
| 2 | 767 | 150 | 48 |
| 4 | 461 | 152 | 48 |
| 8 | 312 | 147 | 48 |

Plan evaluation through the CLI: 87 ms mean over five runs, including JVM
startup.

Failure propagation: a failing root with 39 dependents exits 1 in 122 ms and
marks all 39 dependents `SKIPPED` without executing them.

A second run of the same graph produced 1349, 733, 455 and 317 ms for 1, 2, 4
and 8 workers. The cold numbers stayed within 5 percent between runs.

## Reading the numbers

- Cold time falls from 1410 ms at one worker to 312 ms at eight, a 4.5x
  reduction. The remaining floor is the four-level critical path plus process
  startup.
- Warm time is flat near 150 ms because all 48 lookups hit. That time is
  dominated by JVM startup and cache verification, not by target execution.
- Each warm run reports 48 `CACHE_HIT` lines, so the warm figure is a full
  hit rate, not a partial one.
- The failure case is bounded by scheduling and skip propagation, not by
  executing the dependents.

## Scope

These numbers describe this machine and this graph. They are not a claim about
compilation speed, a remote cache, a distributed worker or a graph with
different fan-out. The scripts emit JSON so a different graph shape can be
measured without changing the tool.
