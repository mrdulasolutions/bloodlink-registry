# Changelog

## 0.6.0

- Support the pinned Mentra Live media 1.0.0 manifest and synthetic JPEG, LC3 and stream status traces on macOS and Linux.
- Publish the complete reference package and add offline `replay mentra-live-sample`. Reject modified permissions or failing reference fixtures during catalog checks.

## 0.5.1 preview

- Reject community definitions using the runtime's one-time media driver ID during validation, installation and catalog indexing.
- Keep the existing telemetry manifest and catalog digest unchanged.

## 0.5.0 preview

- Added four catalog entries covering USB fields, a passive serial reader, a fixed TCP request and the sample bridge.
- Added validation for binary frames and bounded line streams. The [synthetic probe](examples/framed-probe.json) remains outside the catalog.
- Added case-insensitive search, candidate review, update discovery and digest-approved upgrades.

## 0.4.0 preview

Blood tests now cover pinned installation, export, byte preservation and rejection of tampered files in an isolated filesystem. Build directly with the Blood CLI. The v2 catalog format and index bytes are unchanged.

## 0.3.0 preview

- Introduced a Blood CLI and a reusable validation module.
- Introduced manifest v2 with explicit operation bindings, three bundled definitions and a portable virtual example.
- Added deterministic catalog checks, local installation and tamper detection to continuous integration.

The v1 metadata format is incompatible. See [migration guidance](REGISTRY.md#migrating-from-v1).
