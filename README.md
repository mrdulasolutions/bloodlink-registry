# BloodLink Registry

[![Language Blood](https://img.shields.io/badge/language-Blood-b4233b)](https://github.com/anomalyco/blood)
[![Checks](https://github.com/mrdulasolutions/bloodlink-registry/actions/workflows/checks.yml/badge.svg)](https://github.com/mrdulasolutions/bloodlink-registry/actions/workflows/checks.yml)

**Find, review and distribute hardware adapters for BloodLink.** Each definition maps capability names to operations the runtime understands. The registry validator, index builder and upgrade tools are written in Blood. Device addresses and permissions stay with the [runtime owner](https://github.com/mrdulasolutions/bloodlink/blob/main/docs/connections.md).

[Catalog](#catalog) · [Manifest specification](REGISTRY.md) · [SDK](https://github.com/mrdulasolutions/bloodlink-sdk) · [Contribute](CONTRIBUTING.md) · [Releases](https://github.com/mrdulasolutions/bloodlink-registry/releases)

## First example · Mentra Live

Follow the [complete media example](packages/mentra-live-sample/README.md) to review one reference adapter, test three synthetic cases without hardware and request only the actions you want in chat. Start with `./bloodlink-registry replay mentra-live-sample` after building the CLI. The example includes a [manifest](catalog/mentra-live-sample.json), [permissions](packages/mentra-live-sample/permissions.json), [fixtures](packages/mentra-live-sample/fixtures.json) and a negative test you can reproduce.

**Want the agent to see and hear?** Follow [the chat walkthrough](packages/mentra-live-sample/README.md#give-the-agent-eyes-and-ears) to test native image and audio blocks, choose a Bluetooth sample or local encrypted Wi-Fi session, and stop access.

## Quickstart

Run `./bloodlink-registry research "Acme Meter 42"` with a public product name. It checks the local catalog for matching names and IDs and returns web, repository and manual searches for the agent. Review candidate operations against primary sources even when the name matches. An empty result still provides a research plan for building a new adapter.

If you already use BloodLink, run `./bloodlink registry` from the runtime checkout for catalog operations. Use the standalone registry here to validate optional review packages. Each checkout has its own private installation directory.

To build the standalone tool, use macOS or Linux, Git, Clang 16+ and [Blood 0.0.26](https://github.com/anomalyco/blood/releases/tag/v0.0.26).

```sh
git clone https://github.com/mrdulasolutions/bloodlink-registry.git
cd bloodlink-registry
blood check
blood test
blood build --opt 1 -o bloodlink-registry
./bloodlink-registry check
./bloodlink-registry replay mentra-live-sample
./bloodlink-registry search serial
./bloodlink-registry review serial-reader
./bloodlink-registry install serial-reader
./bloodlink-registry show serial-reader
```

Review the manifest and digest before installation. The standalone tool writes only to this checkout's registry. To expose an adapter to an agent, install it in the [runtime](https://github.com/mrdulasolutions/bloodlink) workspace and grant access to a named connection. The registry itself never opens a device.

## Catalog

| Adapter | Transport | Capabilities | Availability |
|---|---|---|---|
| [desk-inventory](catalog/desk-inventory.json) | USB | Product label and vendor ID | Install |
| [lamp-bridge](catalog/lamp-bridge.json) | TCP | Read and change the example bridge's brightness | Install |
| [serial-reader](catalog/serial-reader.json) | Serial | Read one line | Install |
| [tcp-instrument](catalog/tcp-instrument.json) | TCP | Send a fixed identification request | Install |
| [linux-usb](catalog/linux-usb.json) | USB | Inspect Linux descriptors | Bundled |
| [mentra-live](catalog/mentra-live.json) | BLE | Battery, readiness and service inspection on macOS and Linux | Bundled |
| [mentra-live-sample](packages/mentra-live-sample/README.md) | BLE control and Wi-Fi for live media | One photo, local WAV, or a separately approved timed RTMPS session | Offline replay on Mac and Linux, Mac driver |
| [demo-sensor](catalog/demo-sensor.json) | Virtual | Convert tenths to units and report a label | Bundled |

The [framed probe](examples/framed-probe.json), [USB label](examples/usb-label.json) and [room sensor](examples/room-sensor.json) are additional examples outside the catalog. The probe demonstrates fixed binary frames and bounded streaming. Its protocol is synthetic. Use the [SDK fixtures](https://github.com/mrdulasolutions/bloodlink-sdk/tree/main/examples/protocol) to rehearse decoding offline.

The telemetry grant never enables media. Only the exact reviewed media definition can bind the built-in driver. A separate owner decision is required for each requested action.

## Review an upgrade

```sh
./bloodlink-registry updates
./bloodlink-registry show ADAPTER_ID
./bloodlink-registry review ADAPTER_ID
./bloodlink-registry upgrade ADAPTER_ID REVIEWED_SHA256
./bloodlink-registry verify ADAPTER_ID
```

Replace the placeholders with an installed community ID and the exact digest of the reviewed candidate. Compare the capabilities, command bytes and possible effects before approving the change. Upgrades require a higher numeric version and the same ID and transport. A new manifest invalidates existing named grants in the runtime. The owner must decide which capabilities to grant again.

## Trust a snapshot

`./bloodlink-registry check` rebuilds the expected index in memory, compares it with the on-disk index and prints its SHA-256. For independent verification run `./bloodlink-registry check catalog TRUSTED_SHA256` with a digest obtained through a trusted channel. A digest alone cannot establish authorship.

### Review an optional adapter package

Each catalog definition can include a companion directory at `packages/<id>/`. The standalone `check` command looks beside the selected catalog and checks every package it finds. Catalogs without packages remain valid. The index digest still covers only the catalog, so review companion files separately.

- `README.md` explains operations, effects, and limitations.
- `permissions.json` lists the adapter ID, transport, and exact actions in catalog order. It grants no access.
- `fixtures.json` contains synthetic examples for every declared action.

The registry checks file layout, JSON structure, and action coverage. To verify expected outputs offline, run `bloodlink-sdk test-file catalog/<id>.json packages/<id>/fixtures.json` with the [SDK](https://github.com/mrdulasolutions/bloodlink-sdk), replacing `<id>` with the adapter ID. See [package review instructions](CONTRIBUTING.md#optional-review-package) for the exact format and privacy checks.

The runtime can pin a different catalog revision from the latest branch. See [command details](REGISTRY.md#commands), [security guidance](SECURITY.md), [changelog](CHANGELOG.md) and [contribution procedure](CONTRIBUTING.md).
