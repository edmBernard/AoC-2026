# AoC-2026

My solutions to [Advent of Code 2026](https://adventofcode.com/). This year, I'm going to try doing the challenges mainly in [Zig](https://ziglang.org/)

- Github : [https://github.com/edmBernard/AoC-2026](https://github.com/edmBernard/AoC-2026)

## Getting Started

```bash
git clone git@github.com:edmBernard/AoC-2026.git
cd AoC-2026
zig build --release=fast
```

## Run all days (unordered)
```
zig build days
```

## Run individual day from zig

```bash
zig build --release=fast day01 -Dfilename=data/day01.txt
```

## Run individual day from executable

```bash
./zig-out/bin/day01 data/day01.txt
./zig-out/bin/day01 --filename data/day01.txt
./zig-out/bin/day01 --help
```

## Problem

| Day   | Solution | Description                | Tips  |
|--     |--        |--                          |--     |
| Day01 <sup>[puzzle](https://adventofcode.com/2026/day/1) | [Zig](src/day01.zig) | | |
| Day02 <sup>[puzzle](https://adventofcode.com/2026/day/2) | [Zig](src/day02.zig) | | |
| Day03 <sup>[puzzle](https://adventofcode.com/2026/day/3) | [Zig](src/day03.zig) | | |
| Day04 <sup>[puzzle](https://adventofcode.com/2026/day/4) | [Zig](src/day04.zig) | | |


## Some Timing :

```
In Zig
Zig  day01 in               150.87 us : part1=125968030        part2=40129375
Zig  day02 in                55.34 us : part1=3963             part2=6427
Zig  day03 in               943.44 us : part1=285              part2=912
Zig  day04 in               996.43 us : part1=7947             part2=1759
```

## Versions

- Zig  : 0.17.0
