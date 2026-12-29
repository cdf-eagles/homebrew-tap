# Homebrew tap

[![CI](https://github.com/cdf-eagles/homebrew-tap/actions/workflows/ci.yaml/badge.svg)](https://github.com/cdf-eagles/homebrew-tap/actions/workflows/ci.yaml)
[![License](https://img.shields.io/github/license/cdf-eagles/homebrew-tap)](LICENSE)

A [Homebrew](https://brew.sh) tap for this account's command-line tools.

| Formula | Installs |
|---|---|
| `findbig` | [py-findbig](https://github.com/cdf-eagles/py-findbig), a command that lists the largest files and directories under a directory |
| `hvac` | [hvac](https://pypi.org/project/hvac/), the Python client for HashiCorp Vault and OpenBao, for Homebrew's `ansible`, so the `community.hashi_vault` lookups survive a `brew upgrade` |
| `pyyaml` | [PyYAML](https://pypi.org/project/PyYAML/), the YAML parser and emitter for Python, for Homebrew's `python3` |

[Contributing](CONTRIBUTING.md) covers testing a formula, how `hvac` and `pyyaml` work, and tool versions. The [changelog](CHANGELOG.md) lists the changes.

## Installation

```sh
brew install cdf-eagles/tap/findbig
```

If Homebrew refuses to load the formula, trust it and install again:

```sh
brew trust --formula cdf-eagles/tap/findbig
brew install cdf-eagles/tap/findbig
```

For `hvac` or `pyyaml`, trust the whole tap:

```sh
brew trust --tap cdf-eagles/tap
brew install cdf-eagles/tap/hvac
brew install cdf-eagles/tap/pyyaml
```

Only Ansible can import this hvac; Homebrew's own `python3` cannot, because the formula leaves out its dependency, `requests`.

Homebrew's `python3` imports this PyYAML; macOS's `/usr/bin/python3` and other Python versions do not. It is the pure Python build, without the faster `CLoader` and `CDumper` classes.

`brew upgrade` installs new releases.

## Licenses

The files in this repository are under the [BSD 3-Clause license](LICENSE). Each formula's software keeps its own license, named in the formula's `license` line:

| Software | License | Used by |
|---|---|---|
| findbig | BSD 3-Clause | `findbig` |
| hvac | Apache License 2.0 | `hvac` |
| PyYAML | MIT License | `pyyaml` |
| `python@3.15`, from Homebrew's own formula | Python Software Foundation License 2.0 | All |
| `poetry-core` | MIT License | `hvac`, during the build only; not installed |
| `python-setuptools`, from Homebrew's own formula | MIT License | `pyyaml`, during the build only |

The tap publishes no bottles; Homebrew installs each formula from the source archive it names.
