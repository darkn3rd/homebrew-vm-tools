# darkn3rd/vm-tools

A [Homebrew](https://brew.sh) tap for running Linux virtual machines on Intel Macs with tools
that are no longer packaged anywhere else:

| Formula | What it is | Source |
| --- | --- | --- |
| `hyperkit` | A hypervisor built on macOS's Hypervisor framework | [moby/hyperkit](https://github.com/moby/hyperkit) |
| `xhyve` | The hypervisor HyperKit grew from, with HyperKit's VPNKit network device added | [machyve/xhyve](https://github.com/machyve/xhyve) |
| `vpnkit` | Gives a VM a network without root, by translating its traffic into the Mac's own connections | [moby/vpnkit](https://github.com/moby/vpnkit) |
| `datakit` | A Git-backed database that a VM can mount over 9P | [moby/datakit](https://github.com/moby/datakit) |

None of these projects publishes binaries, and none is in Homebrew's own repository. The
formulae build them from pinned commits, and the bottles, built by this tap's CI, are in its
GitHub releases. The formulae are being added one at a time; the `Formula` folder has the ones
that are here.

## Install

```bash
brew tap darkn3rd/vm-tools
```

```bash
brew install darkn3rd/vm-tools/hyperkit
```

The full name, `darkn3rd/vm-tools/<formula>`, makes sure you get this tap's formula. Where a
bottle exists for your macOS, Homebrew installs it; otherwise it builds the formula from source.

## Intel Macs only

HyperKit and xhyve use the Hypervisor framework's Intel API, so they only run on Intel Macs, and
every formula here is limited to them. VPNKit and DataKit are here to go with them.

Homebrew moved Intel macOS to its Tier 3 support in September 2026 and plans to drop it in
September 2027. Until then, this tap builds its bottles on GitHub's `macos-26-intel` runner.

## Publishing bottles

This tap uses the workflows that `brew tap-new` creates, with an Intel runner:

1. A pull request that changes a formula runs `.github/workflows/tests.yml`. `brew test-bot`
   builds and tests the formula, and keeps the bottle as a workflow artifact.
2. Once the tests pass, run the **brew pr-pull** workflow (`.github/workflows/publish.yml`) by
   hand, with the pull request's number. It uploads the bottle to a GitHub release named
   `<formula>-<version>`, adds a `bottle do` block to the formula and pushes to `main`. Don't
   merge the pull request yourself: the pushed commits end with `Closes #<number>.`, which
   closes it.

The release URL comes from the tap's name, so the repository has to be named
`homebrew-vm-tools`, as Homebrew expects of every tap.

## License

[MIT](LICENSE) for this tap's own files. Each formula's software has its own license, which the
formula names.
