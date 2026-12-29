# Contributing a device definition

[Runtime](https://github.com/mrdulasolutions/bloodlink) · [SDK](https://github.com/mrdulasolutions/bloodlink-sdk) · [Manifest v2](REGISTRY.md#manifest-v2)

1. Fork the registry and create a topic branch. Develop a draft with the SDK. Test each action with known inputs, malformed data and boundary cases.
2. Add `catalog/<id>.json`. Start with [room-sensor](examples/room-sensor.json) for a virtual example. Use a stable ID and bump the version when behavior changes.
3. Run the following from the root of a reviewed checkout.

```sh
blood build --opt 1 -o bloodlink-registry
./bloodlink-registry index
blood test
./bloodlink-registry check
git diff -- catalog/index.json
```

4. Check that only your definition and its digest changed. Include the manifest and index in your pull request. If the index changed upstream, rebase before rebuilding.
5. For a version upgrade, retain the ID and transport, increment the version and describe every change in the bytes sent or capabilities exposed. Users will compare the installed manifest with `review ID` before granting access again.
6. Describe expected outputs, limitations, source references, required permissions, and how tests were run. Distinguish synthetic fixtures from observations on hardware. Never include device addresses, serial numbers, raw capture data or secrets.

## Review criteria

A maintainer reviews the declared behavior and runs a trusted validator against the proposed files. The CI workflow uses the repository's code, so edits to validation logic require independent review. Submit new hardware operations separately to the runtime, with fixtures, explicit access checks and a driver. A registry pull request alone cannot enable a new transport.

Report vulnerabilities through [the private channel](SECURITY.md).
