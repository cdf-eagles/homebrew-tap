# Contributing

Pull requests are squash merged into `main`, which accepts only signed commits. Name branches `<type>/<short-description>`, with type `feat`, `fix`, `chore`, `docs`, or `ci`.

A new py-findbig, hvac, or PyYAML release changes its formula's `url` and `sha256` through a pull request. The tap itself has no versions or releases.

## Checks

```sh
export PIP_UPLOADED_PRIOR_TO=P7D
python3 -m venv .venv
.venv/bin/pip install -r ci/requirements.txt
export PATH="$PWD/.venv/bin:$PATH"
pre-commit install
pre-commit run --all-files
yamllint --strict .
```

## Test a formula

Link the clone into Homebrew as the tap. If the tap is already installed, run `brew untap cdf-eagles/tap` first.

```sh
mkdir -p "$(brew --repository)/Library/Taps/cdf-eagles"
ln -s "$PWD" "$(brew --repository)/Library/Taps/cdf-eagles/homebrew-tap"
brew trust --tap cdf-eagles/tap
brew style cdf-eagles/tap
brew audit --strict --online --tap=cdf-eagles/tap
brew install --formula cdf-eagles/tap/findbig
brew test cdf-eagles/tap/findbig
```

For `hvac`, add `--include-test` to `brew install`, which also installs `ansible`.

## The hvac formula

- Homebrew's `ansible` runs in a virtual environment that can read the site-packages of the Homebrew Python it depends on. The formula installs hvac there, so rebuilding the environment keeps it.
- hvac is installed without `requests`, its only dependency, which Ansible's environment supplies.
- The formula must depend on the same `python@3.y` as `ansible`. Its test runs under Ansible's Python, so the weekly run fails when Homebrew moves `ansible` to a newer one.

To fix that failure, change `depends_on "python@3.y"` in `Formula/hvac.rb`, add a `revision` line, and update the Python version in the README's Licenses section. After the merge, run `brew upgrade hvac`.

## The pyyaml formula

- PyYAML goes into the site-packages of the `python@3.y` it depends on, which must be the one Homebrew's `python3` runs. The weekly run imports it with `python3`, so it fails when Homebrew moves `python3` to a newer Python. The fix is the one for `hvac`, in `Formula/pyyaml.rb`.
- `PYYAML_FORCE_LIBYAML=0` builds PyYAML without its libyaml extension, so the build needs neither Cython nor a compiler.
- Homebrew formulae that bundle their own PyYAML, such as `ansible`, keep using it: a virtual environment's own packages come first.

## Continuous integration

The continuous integration (CI) workflow, `.github/workflows/ci.yaml`, runs on pull requests to `main`, pushes to `main`, weekly, and by hand. Lint, Secret scan, Formula, and Security scan must pass before a merge.

| Job | Does |
|---|---|
| Lint | yamllint and the pre-commit hooks |
| Secret scan | gitleaks over the full history |
| Formula | On macOS 15: `brew style`, `brew audit`, and an install, test, and uninstall of each formula |
| Security scan | Scans the source code, the dependencies, and any Dockerfiles with open-source scanners. [Security scan](https://github.com/cdf-eagles/.github/blob/main/docs/security-scan.md) says what fails and how to accept a finding |
| Snyk | Weekly and by hand; fails on a high or critical issue in `ci/requirements.txt`, a scan error, or a missing `SNYK_TOKEN` |
| Weekly report | Weekly; opens an issue when the security scan or Snyk fails |
| Tool drift | Weekly; opens an issue when gitleaks, Python, or the Snyk command-line tool is behind |

SonarCloud also checks pull requests. Its quality gate is not required.

`SNYK_TOKEN` is an Actions secret.

### Where versions live

| Version | Pinned in | Updated by |
|---|---|---|
| Python tools | `ci/requirements.txt` | Dependabot |
| Pre-commit hooks | `.pre-commit-config.yaml` | Dependabot |
| Actions | `.github/workflows/ci.yaml` | Dependabot |
| gitleaks and the Snyk command-line tool, each with a checksum, and Python in CI | `env:` in `.github/workflows/ci.yaml` | Hand |
| A formula's Python | `depends_on "python@3.y"`: follows Homebrew's `python3` for `findbig` and `pyyaml`, and `ansible` for `hvac` | Hand |
| `poetry-core`, hvac's build backend | Its `resource` in `Formula/hvac.rb` | Hand |

### Package cooldown

Outside the Formula job, CI installs no Python package released less than seven
days ago (`PIP_UPLOADED_PRIOR_TO` in `ci.yaml`), and Dependabot's version updates
wait the same seven days.

Its security updates do not wait, so CI fails on one for a Python package until
the release is seven days old. To merge it sooner, push a commit to its branch
that sets `PIP_UPLOADED_PRIOR_TO` to `P0D` in `ci.yaml`, and restore `P7D` once
the release is seven days old.
