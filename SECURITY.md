# Security and privacy

Use [GitHub private vulnerability reporting](https://github.com/mrdulasolutions/bloodlink-registry/security/advisories/new). Include a commit ID, a synthetic manifest, expected behavior and the observed failure. Keep credentials, device addresses and private readings out of reports.

## Boundaries

- Manifests are untrusted data. The Blood validator recognizes a fixed operation vocabulary. Driver code and device permissions belong to the runtime.
- Trust a reviewed validator and an independent snapshot digest. No publisher signatures, ownership checks or source attestations are implied by a valid hash.
- Keep the working directory private. A process with write access can alter manifests and pins, replace a binary or change files during validation. Use an isolated checkout on shared systems.
- Static symlink checks and size limits assume a stable filesystem. The registry is a local single-writer tool. Do not use a directory controlled by another user as a live installation root.
- Local installation supports declarative operations. Review fixed binary and text commands, bridge input validation and potential side effects before granting runtime access. Compare every new version with the installed definition before approving its digest.
