# Adding an app to Drip

Anyone can propose a Blood program for the catalogue: its author or a user who likes it.

## What can be listed

- A **program** (it has a `main`), not a library. Libraries belong in Blood's package registry.
- Public on GitHub, at an **exact commit** (40 characters). Tags and branches move; commits do not.
- A **permissive licence** that GitHub detects: MIT, Apache-2.0, BSD-2-Clause, BSD-3-Clause, ISC, Zlib, Unlicense or 0BSD. Copyleft licences (GPL, LGPL, MPL) are not listed.
- It builds with the Blood version the catalogue uses (currently 0.0.22).
- Nothing deceptive or harmful. Maintainers may refuse or remove an app without a long debate.

## Steps

1. Fork the catalogue repository and add `apps/<id>.toml` (see the format in [docs/how-it-works.md](docs/how-it-works.md#1-the-catalogue)). The `id` is lower case, letters, digits and `-`, and becomes the command name.
2. Set `entry` to the folder holding the program's `package.blood` if it is not the repo root.
3. Set `listed_by = "author"` only if you are the program's author; otherwise `"community"`.
4. If you have Blood installed, check and build it locally:
   ```sh
   drip-cat check apps
   drip-cat build apps <id> --out out
   ```
5. Open a pull request. The build server checks the entry and builds it for every platform; failed platforms are listed as unavailable, not blocking.

## Updating an app

Change `commit` to the new commit in a pull request. Users with automatic updates get it on their next check; if you changed the licence, they are asked first.

## Working on Drip itself

```sh
blood pkg fetch
blood check && blood test && blood lint
```

Keep changes small, with a test for each behaviour change. On Linux the window tests need wgpu-native and `BLOOD_CC=tools/wgpu-cc` (see [docs/building.md](docs/building.md)).
