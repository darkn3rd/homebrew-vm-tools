# darkn3rd/vm-tools

A [Homebrew](https://brew.sh) tap for running Linux virtual machines on Macs, without root, with
tools that are no longer packaged anywhere else:

| Formula | What it is | Source | Macs |
| --- | --- | --- | --- |
| `hyperkit` | A hypervisor built on macOS's Hypervisor framework | [darkn3rd/hyperkit](https://github.com/darkn3rd/hyperkit), `arm64` branch | Apple silicon, Intel |
| `xhyve` | The hypervisor HyperKit grew from, with HyperKit's VPNKit network device added | [darkn3rd/xhyve](https://github.com/darkn3rd/xhyve), `arm64` branch | Apple silicon, Intel |
| `vpnkit` | Gives a VM a network without root, by translating its traffic into the Mac's own connections | [darkn3rd/vpnkit](https://github.com/darkn3rd/vpnkit), `master` | Apple silicon, Intel |
| `datakit` | A Git-backed database that a VM can mount over 9P | [darkn3rd/datakit](https://github.com/darkn3rd/datakit), `master` | Intel |

The sources are forks of [moby/hyperkit](https://github.com/moby/hyperkit),
[machyve/xhyve](https://github.com/machyve/xhyve), [moby/vpnkit](https://github.com/moby/vpnkit) and
[moby/datakit](https://github.com/moby/datakit). The forks' `arm64` branches add an Apple silicon
backend, and xhyve's adds HyperKit's VPNKit device. None of these projects publishes binaries, and
none is in Homebrew's own repository. Each formula builds a pinned commit of its branch, and the
bottles, built by this tap's CI, are in its GitHub releases.

## Install

```bash
brew tap darkn3rd/vm-tools
```

```bash
brew install darkn3rd/vm-tools/hyperkit
```

The full name, `darkn3rd/vm-tools/<formula>`, makes sure you get this tap's formula. Homebrew only
loads formulae from taps you trust, and installing one by its full name trusts that formula. Where a
bottle exists for your macOS, Homebrew installs it; otherwise it builds the formula from source.

## Build times

How long each tool takes to build from source, downloads included, on a 2020 13-inch MacBook Pro
(quad-core Intel Core i5, 2.0 GHz). These are times for the same source and steps outside
Homebrew; a formula's build should take about as long. A bottle skips the build.

| Tool | Time | What takes the time |
| --- | --- | --- |
| HyperKit | under 30 seconds | compiling C |
| xhyve, with the VPNKit patch | under 30 seconds | compiling C |
| VPNKit | about 9 minutes | building OCaml 4.14 and the OCaml packages VPNKit needs, about 1.2 GB |
| DataKit | about 13 minutes | building OCaml 4.07 and the OCaml packages DataKit needs |

## Apple silicon and Intel

The bottles are built on GitHub's `macos-26` (Apple silicon) and `macos-26-intel` runners.

DataKit needs OCaml older than 4.08, which has no Apple silicon support, so `datakit` installs only
on Intel Macs. The build times above were measured on Intel; the build steps are the same on Apple
silicon.

Homebrew moved Intel macOS to its Tier 3 support in September 2026 and plans to drop it in
September 2027. Until then, this tap keeps building Intel bottles.

## Updates and bottles

Each formula's `head` line names the branch it follows, and its `url` pins a commit of it. Its
version is the last tag before that commit and the number of commits since, as `git describe`
gives them: `v0.6.0-78-g42340d10` is `0.6.0-78`, and the binaries print the same.

1. Every day, `.github/workflows/bump.yml` runs `scripts/bump --pr`. For each formula whose branch
   has new commits, it opens a pull request named `<formula> <version>` that pins the branch's tip,
   and closes that formula's older update if one is still open.
2. `.github/workflows/tests.yml` builds and tests the changed formula on both runners with
   `brew test-bot`, and keeps the bottles as workflow artifacts. A pull request you open runs it
   by itself. GitHub starts no workflow for a pull request that the bump workflow opens, so the
   bump workflow starts `tests.yml` on its branch, naming the formula.
3. Once the tests pass, run the **brew pr-pull** workflow (`.github/workflows/publish.yml`) by
   hand, with the pull request's number. It uploads the bottles to a GitHub release named
   `<formula>-<version>`, adds a `bottle do` block to the formula and pushes to `main`. Don't
   merge the pull request yourself: the pushed commits end with `Closes #<number>.`, which
   closes it. `brew upgrade` then installs the new version.

The bump workflow needs **Allow GitHub Actions to create and approve pull requests** turned on,
under the repository's Settings, Actions, General, Workflow permissions.

To check by hand, `make outdated` lists the formulae that are behind, and changes nothing.
`scripts/bump hyperkit` updates `Formula/hyperkit.rb` in this checkout.

The release URL comes from the tap's name, so the repository has to be named
`homebrew-vm-tools`, as Homebrew expects of every tap.

## License

[MIT](LICENSE) for this tap's own files. Each formula's software has its own license, which the
formula names.
