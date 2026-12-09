# sphr2k skills

A Claude Code plugin marketplace containing reusable skills.

## Install

```bash
claude plugin marketplace add sphr2k/skills
claude plugin install sphr2k-skills@sphr2k
```

## Invoke

```text
/sphr2k-skills:grill-me
/sphr2k-skills:openspec-apply-strict <change-name>
```

## Update

```bash
claude plugin marketplace update sphr2k
claude plugin update sphr2k-skills@sphr2k
```

## OCI releases

Protected main publishes each skill as `ghcr.io/sphr2k/skills/<skill>:<version>`.
The immutable GitHub release records source revision and artifact digests. OCI
artifacts are signed by the release workflow and should be consumed by digest.
Versions use the shared SemVer policy: initial v0.1.0; before v1, features and
breaking changes advance the minor version and other shipped changes the patch.
