# BloodLink registry

A public catalog of device manifests for [BloodLink](https://github.com/mrdulasolutions/bloodlink). Each record describes a device, its transport and the actions its adapter declares. A pinned index lets clients verify the exact files they reviewed.

[![Checks](https://github.com/mrdulasolutions/bloodlink-registry/actions/workflows/checks.yml/badge.svg)](https://github.com/mrdulasolutions/bloodlink-registry/actions/workflows/checks.yml)
[Runtime](https://github.com/mrdulasolutions/bloodlink) · [Adapter SDK](https://github.com/mrdulasolutions/bloodlink-sdk) · [Index](catalog/index.json) · [Manifest format](REGISTRY.md#format-and-limits) · [Contribute](CONTRIBUTING.md)

## Available adapters

| Device | Transport | Declared actions | Live support |
|---|---|---|---|
| [Mentra Live](catalog/mentra-live.json) | Bluetooth LE | `devices`, `inspect`, `mentra`, `status` | [Bundled Linux driver](https://github.com/mrdulasolutions/bloodlink#connect-your-glasses) |

Installing metadata never grants hardware access or loads code. Each runtime release selects a reviewed snapshot. The current main branch can contain newer submissions.

## Search from BloodLink

After the [runtime quickstart](https://github.com/mrdulasolutions/bloodlink#quickstart), run these in the runtime checkout. No registry clone or glasses required.

```sh
./bloodlink search mentra
./bloodlink update
./bloodlink install mentra-live
./bloodlink registry show mentra-live
```

`search` uses the active snapshot. `registry list` shows installed records. The Mentra driver already ships with the runtime, so installation returns its existing entry.

## Verify a checkout

Use Git and Python 3.11+ on Linux.

```sh
git clone https://github.com/mrdulasolutions/bloodlink-registry.git
cd bloodlink-registry
python3 check.py
python3 -m unittest
git rev-parse HEAD
```

The checker rebuilds the index in a temporary directory, compares its exact bytes and validates each record. It prints the index SHA-256. Validate the revision and digest through a trusted channel before supplying them to `./bloodlink update --revision COMMIT --sha256 DIGEST` in the runtime.

## Submit an adapter

Develop and test a draft using the [SDK](https://github.com/mrdulasolutions/bloodlink-sdk#start-your-own-adapter). Review each declared action and remove unsupported capabilities. Keep private identifiers, logs, credentials and personal data out of every public field.

### With the runtime

Run `./bloodlink publish path/to/manifest.json` to preview a new ID locally. Check the proposed repository, manifest and digest. Adding `--submit` explicitly authorizes a public GitHub submission. It requires Git, an authenticated GitHub CLI and push access to your fork or the upstream repo. The command creates a fork if needed, pushes a branch and opens a pull request. Add compatibility notes and evidence to the PR before review.

### With Git

Fork this repository, create a branch and add `catalog/<id>.json`. Update the index from the registry root.

```sh
stage=$(mktemp -d)
for file in catalog/*.json; do
  if [ "$file" != catalog/index.json ]; then cp "$file" "$stage/"; fi
done
python3 registry.py index "$stage"
cp "$stage/index.json" catalog/index.json
python3 check.py
python3 -m unittest
```

Submit the record and index together. Use this manual path for revisions to existing IDs. If CI reports an index mismatch, rebase onto main and repeat the index step. See [catalog operations](REGISTRY.md) for offline exchange and [security guidance](SECURITY.md) for trust boundaries.
