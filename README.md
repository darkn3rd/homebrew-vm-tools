# darkn3rd/vm-tools

A [Homebrew](https://brew.sh) tap for running Linux virtual machines on Macs, without root, with
tools that are no longer packaged elsewhere, or not on their own for both Apple silicon and Intel:

| Formula | What it is | Source | Macs |
| --- | --- | --- | --- |
| `hyperkit` | A hypervisor built on macOS's Hypervisor framework | [darkn3rd/hyperkit](https://github.com/darkn3rd/hyperkit), `arm64` branch | Apple silicon, Intel |
| `xhyve` | The hypervisor HyperKit grew from, with HyperKit's VPNKit network device added | [darkn3rd/xhyve](https://github.com/darkn3rd/xhyve), `arm64` branch | Apple silicon, Intel |
| `vpnkit` | Gives a VM a network without root, by translating its traffic into the Mac's own connections | [darkn3rd/vpnkit](https://github.com/darkn3rd/vpnkit), `master` | Apple silicon, Intel |
| `datakit` | A Git-backed database that a VM can mount over 9P | [darkn3rd/datakit](https://github.com/darkn3rd/datakit), `ng` branch | Apple silicon, Intel |
| `gvproxy` | A VM network stack with port forwarding and DNS, from gvisor-tap-vsock | [containers/gvisor-tap-vsock](https://github.com/containers/gvisor-tap-vsock), `main` | Apple silicon, Intel |
| `vagrant-registry-browser` (alias `vrb`) | A terminal UI for browsing, downloading and adding Vagrant boxes from the public registry; installs `vrb` | [darkn3rd/vagrant-registry-browser](https://github.com/darkn3rd/vagrant-registry-browser), `main` | Apple silicon, Intel |
| `vagrant-rogue` | Vagrant 2.4.9 on Ruby 4.0; installs `vagrant` | [darkn3rd/rogue](https://github.com/darkn3rd/rogue), `ng-2` branch | Apple silicon, Intel |

The first four build forks of [moby/hyperkit](https://github.com/moby/hyperkit),
[machyve/xhyve](https://github.com/machyve/xhyve), [moby/vpnkit](https://github.com/moby/vpnkit)
and [moby/datakit](https://github.com/moby/datakit). The forks' `arm64` branches add an Apple
silicon backend, and xhyve's adds HyperKit's VPNKit device. DataKit's `ng` branch moves it from
OCaml 4.07 to 4.14, which Apple silicon needs, with patched copies of three 2019 packages in its
`opam-overlay` folder. None of these projects publishes binaries, and none is in Homebrew's own
repository. Each of these formulae builds a release tag of its fork.

`gvproxy` installs the prebuilt Mac binary from upstream's own release, for Apple silicon and Intel,
so it needs no compiler. To compile the latest `main` with Go instead, add `--HEAD`; on Intel that
builds Go from source first. Homebrew's own repository has no
`gvproxy` formula: its `podman` builds gvproxy only into podman's private folder, and needs Apple
silicon, as does the `gvproxy` in the libkrun/krun tap. If you install both taps' `gvproxy`,
Homebrew links only one of them.

`vagrant-registry-browser` installs the prebuilt binary from its own project's release, for Apple
silicon, Intel or x86_64 Linux, so it needs no compiler. `brew install darkn3rd/vm-tools/vrb`
installs it by its alias. To compile the latest `main` with Rust instead, add `--HEAD`; on Intel
that builds Rust and LLVM from source first, which can take three hours or more.

`vagrant-rogue` builds a release tag of [darkn3rd/rogue](https://github.com/darkn3rd/rogue), an
unofficial fork of [hashicorp/vagrant](https://github.com/hashicorp/vagrant). Like HashiCorp's
packages, it includes its own Ruby, 4.0.10, with OpenSSL 3.5. Their security fixes come with
updates of this formula, not of Homebrew's `ruby` and `openssl`. It isn't named `rogue` because Homebrew's own repository has a game by that
name. HashiCorp's `vagrant` cask also installs a `vagrant` command, and on Intel both use
`/usr/local/bin/vagrant`, so uninstall the cask there first. Its license is the
[Business Source License](https://github.com/darkn3rd/rogue/blob/ng-2/LICENSE), as Vagrant 2.4.9's
is, not an open source one.

The bottles, built by this tap's CI, are in its GitHub releases.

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
| DataKit | about 13 minutes with OCaml 4.07; under 5 minutes with the `ng` branch on Apple silicon | building OCaml and the OCaml packages DataKit needs |

## Apple silicon and Intel

The bottles are built on GitHub's `macos-26` (Apple silicon) and `macos-26-intel` runners.

On Intel, `vpnkit` and `datakit` have no bottles. They build with `dune` and `opam`, which have no
Intel bottles since Homebrew moved Intel to Tier 3, and `brew test-bot` skips a formula whose build tools would have to be compiled first. The Intel test
still passes then, without having built or tested the formula. Installing one of them on Intel builds
it from source, its build tools included; `vpnkit` and `datakit` have been built and tested that
way.

`vagrant-rogue` includes its own Ruby and OpenSSL partly for this reason: Homebrew's have no Intel
bottles either.

Homebrew moved Intel macOS to its Tier 3 support in September 2026 and plans to drop it in
September 2027. Until then, this tap keeps building Intel bottles.

## Updates and bottles

Each formula built from a fork builds a release of it: a tag named after the upstream version it
builds on, then `-ng.` and a number. `v0.6.0-ng.1` and `v0.6.0-ng.2` build on upstream's 0.6.0, and
after upstream's 0.7.0 the next is `v0.7.0-ng.1`. The formula's version is the tag without the `v`.
`rogue`'s tags leave out the last dot, and add a number for fixes: `v2.4.9-ng2`, then
`v2.4.9-ng2.1`.
Until a fork has its first such tag, its formula stays on the commit it pins now. `gvproxy` follows
upstream's own releases, `v0.9.1` and the like, and its version is the tag without the `v`.
`vagrant-registry-browser` follows its own releases the same way.

In each fork, `master` mirrors the project it was forked from, and the work is on another branch
(the formula's `head` line names it, for `brew install --HEAD`). To bring upstream's changes in,
sync `master`, merge it into that branch, and tag a release.

1. Every day, `.github/workflows/bump.yml` runs `scripts/bump --pr`. For each source with a newer
   release tag than its formula pins, it opens a pull request named `<formula> <version>`, and
   closes that formula's older update if one is still open. It skips a tag that Homebrew would
   take for a downgrade, as `brew upgrade` would never offer it.
2. The same workflow runs `scripts/upstream --issue`, which keeps an issue open for each fork
   whose `master` lacks commits from its parent's, and closes it once the fork has caught up.
3. `.github/workflows/tests.yml` builds and tests the changed formula on both runners with
   `brew test-bot`, and keeps the bottles as workflow artifacts. A pull request you open runs it
   by itself. GitHub holds the tests of a pull request that the bump workflow opens for approval,
   so the bump workflow starts `tests.yml` on its branch, naming the formula. Leave the held run:
   **brew pr-pull** takes the bottles from the newest one.
4. Once the tests pass, run the **brew pr-pull** workflow (`.github/workflows/publish.yml`) by
   hand, with the pull request's number. It uploads the bottles to a GitHub release named
   `<formula>-<version>`, adds a `bottle do` block to the formula and pushes to `main`. Don't
   merge the pull request yourself: the pushed commits end with `Closes #<number>.`, which
   closes it. `brew upgrade` then installs the new version.

The bump workflow needs **Allow GitHub Actions to create and approve pull requests** turned on,
under the repository's Settings, Actions, General, Workflow permissions. Nothing here approves a
pull request; you publish each one.

To check by hand, `make outdated` lists the formulae behind their source's newest release, and
`make upstream` the forks behind their parents; neither changes anything. `scripts/bump hyperkit`
updates `Formula/hyperkit.rb` in this checkout.

The release URL comes from the tap's name, so the repository has to be named
`homebrew-vm-tools`, as Homebrew expects of every tap.

## License

[MIT](LICENSE) for this tap's own files. Each formula's software has its own license, which the
formula names.
