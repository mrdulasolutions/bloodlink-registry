# Changelog

## 0.4.0 preview

Blood tests now cover pinned installation, export, byte preservation and rejection of tampered files in an isolated filesystem. Build directly with the Blood CLI. The v2 catalog format and index bytes are unchanged.

## 0.3.0 preview

- Replaced the Python catalog utility with a Blood CLI and reusable validation module.
- Introduced manifest v2 with explicit operation bindings, three bundled definitions and a portable virtual example.
- Added deterministic catalog checks, local installation and tamper detection to continuous integration.

The v1 metadata format is incompatible. See [migration guidance](REGISTRY.md#migrating-from-v1).
