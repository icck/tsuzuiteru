# Contributing

Issues and pull requests are welcome, in English or Japanese.

## Reporting a bug

Open an [issue](https://github.com/icck/tsuzuiteru/issues) with:

- your macOS version and the app version (shown at the top of the menu)
- what you expected, and what the menu bar showed instead
- whether `gh auth status` says you are logged in (never paste a token)

## Changing the code

You need macOS 13 or later and Xcode or the Command Line Tools.

```sh
./test.sh    # run the tests
./build.sh   # build Tsuzuiteru.app
```

- Stages and lines live in the table in `Sources/Grass.swift`.
- If you change how streaks are counted, add a case to `Tests/main.swift`.
- If you change `Icon/art.png`, run `./Icon/draw.sh` before building.
- Keep it Swift only, with no external libraries.
- If you change behavior, update both `README.md` and `README.ja.md`.

Check "What it won't do" in the [README](README.md#what-it-wont-do) before proposing a feature.

By contributing, you agree that your work is released under the [MIT License](LICENSE).
