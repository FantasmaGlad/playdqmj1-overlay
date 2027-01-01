# Contributing

The rules are those of PlayDQMJ1: [FantasmaGlad/playdqmj1-client, CONTRIBUTING.md](https://github.com/FantasmaGlad/playdqmj1-client/blob/main/docs/CONTRIBUTING.md). Contributions are accepted under the [MIT license](../LICENSE). Vulnerabilities: [SECURITY.md](SECURITY.md).

Every ebuild is a copy of `scripts/playdqmj1-bin.ebuild`, and `Manifest` is written from the archives: a change of an ebuild is a change of this file, followed by `scripts/admit-ebuilds.sh`.

The checks a pull request must pass here, with [gh](https://cli.github.com) signed in, GnuPG, `jq` and the tools of `ci.yml` installed:

```bash
.github/scripts/admit-release-test.sh
.github/scripts/latest-release-test.sh
.github/scripts/advance-main-test.sh
.github/scripts/mirror-test.sh
scripts/write-ebuild-test.sh
scripts/check-plan-test.sh
scripts/admit-ebuilds.sh
git diff --exit-code
git ls-files -z '*.sh' | xargs -0 shellcheck --external-sources
actionlint
zizmor --persona auditor --offline .github
```

`scripts/try-ebuild.sh` adds the overlay, runs `pkgcheck`, then installs, updates and removes the package in a Gentoo container, with Docker or Podman. The two images of `containers/try.Containerfile` are pinned and updated together: their tree must stay close to the binary packages that Gentoo serves. `containers/check-plan.sh` refuses a dependency that would be built from its sources, but for the small ones that it names.

## A new version

`update.yml` runs every six hours:

| Job | Work | Rights |
| :--- | :--- | :--- |
| `decide` | Compares the newest ebuild with the latest release of playdqmj1-client, refuses an older one | Read |
| `write` | Admits both archives of each version kept, then writes the ebuilds | Read |
| `commit` | Commits them to a branch, starts `ci.yml` and `dependencies.yml` on it, waits, states their results on the commit, then advances `main` | Write |

`admit-release.sh` admits an archive only if `SHA256SUMS` is signed by the release key, its checksum is exact and its attestation names `release.yml` of playdqmj1-client at the same tag. `ci.yml` admits it again and installs it on both architectures.

`advance-main.sh` refuses any change outside `Manifest` and the ebuilds, and `main` only moves forward, to a commit whose checks all succeeded. A failure leaves `main` as it is. The three latest versions are kept.

The files of `.github/scripts/` and the release key are the same in [homebrew-playdqmj1](https://github.com/FantasmaGlad/homebrew-playdqmj1), those of the admission also in [playdqmj1-packages](https://github.com/FantasmaGlad/playdqmj1-packages).
