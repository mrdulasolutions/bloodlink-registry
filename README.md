# BloodLink Registry

[Linux downloads](https://github.com/mrdulasolutions/bloodlink-registry/releases) · [Changelog](CHANGELOG.md)

**Distribute a device integration as a small, reviewable manifest.** The registry checks each operation, builds a reproducible index and lets a BloodLink installation resolve a capability to a supported handler. The validator and CLI are written in Blood.

Run `./bloodlink-registry research "Acme Meter 42"` with a public product name. It checks the local catalog for matching names and IDs and returns web, repository and manual searches for the agent. Review candidate operations against primary sources even when the name matches. An empty result still provides a research plan for building a new adapter.

[![Checks](https://github.com/mrdulasolutions/bloodlink-registry/actions/workflows/checks.yml/badge.svg)](https://github.com/mrdulasolutions/bloodlink-registry/actions/workflows/checks.yml)
[Runtime](https://github.com/mrdulasolutions/bloodlink) · [Adapter SDK](https://github.com/mrdulasolutions/bloodlink-sdk) · [Specification](REGISTRY.md) · [Catalog](catalog) · [Submit a manifest](CONTRIBUTING.md)

## What an adapter does

A developer publishes an action such as `humidity.read`. The [room sensor example](examples/room-sensor.json) binds that action to a scale factor. A client supplies `4825` and the runtime returns `48.25`. The same definition can be exercised without hardware. It makes no claim about an actual humidity measurement.

```mermaid
flowchart LR
    A[SDK draft and fixtures] --> B[Manifest review]
    B --> C[Indexed snapshot]
    C --> D[Local registry]
    D --> E[BloodLink runtime]
    E --> F[CLI or agent]
```

A new virtual adapter can use the existing operations without runtime edits. A USB adapter can also expose one of four descriptor fields from an approved selector through `usb.field`. New physical protocols need separately reviewed transport code. Installation grants no device permissions.

The [USB label example](examples/usb-label.json) shows a physical adapter built from existing operations. Its only selectors are `product` and `vendor_id`. The host must approve the device before a live read.

## Try the registry

Already have the [BloodLink runtime](https://github.com/mrdulasolutions/bloodlink)? Use its registry commands from the runtime directory. To build this standalone validator, use Linux, [Blood 0.0.26](https://github.com/anomalyco/blood/releases/tag/v0.0.26), a compatible Clang. No Python, Bluetooth controller, cloud account or device is required.

```sh
git clone https://github.com/mrdulasolutions/bloodlink-registry.git
cd bloodlink-registry
blood check
blood test
blood build --opt 1 -o bloodlink-registry
./bloodlink-registry search temperature
./bloodlink-registry inspect examples/room-sensor.json
./bloodlink-registry install examples/room-sensor.json
./bloodlink-registry show room-sensor
```

The install writes into this checkout's ignored `.local/registry/`. To call the adapter from your agent, install the same file in your runtime checkout. The standalone validator does not invoke capabilities.

## Catalog

| Definition | Transport | Declared operations |
|---|---|---|
| [demo-sensor](catalog/demo-sensor.json) | Virtual | Convert tenths to units and report the temperature unit |
| [linux-usb](catalog/linux-usb.json) | USB | Describe the selected device through Linux |
| [mentra-live](catalog/mentra-live.json) | BLE | Read battery and readiness, inspect the device |

The catalog records contracts. Verify support on your host and firmware with the runtime. A release can pin an older, reviewed catalog than the latest GitHub branch.

## Trust a snapshot

```sh
./bloodlink-registry check
git rev-parse HEAD
```

The first command reconstructs the index and prints its SHA-256. For authenticity, compare it with a digest from an independently trusted release. Supply that digest explicitly with `./bloodlink-registry check catalog DIGEST`. Hashing a directory you just downloaded establishes consistency only.

| Task | Guide |
|---|---|
| Publish an adapter or change a version | [Contribution checklist](CONTRIBUTING.md) |
| Validate fields, IDs and operations | [Manifest v2](REGISTRY.md#manifest-v2) |
| Understand indexing and installation | [Registry commands](REGISTRY.md#commands) |
| Review permission boundaries or report a problem | [Security](SECURITY.md) |
| Understand the migration from metadata-only manifests | [Changelog](CHANGELOG.md) |
