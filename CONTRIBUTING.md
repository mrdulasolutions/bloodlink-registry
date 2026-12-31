# Contributing a device definition

[Runtime](https://github.com/mrdulasolutions/bloodlink) · [SDK](https://github.com/mrdulasolutions/bloodlink-sdk) · [Manifest v2](REGISTRY.md#manifest-v2)

1. Fork the registry and create a topic branch. Develop a draft with the SDK. Test each action with known inputs, malformed data and boundary cases.
2. Add `catalog/<id>.json`. Start with [room-sensor](examples/room-sensor.json) for a virtual example. Use a stable ID and bump the version when behavior changes. Include the [optional review package](#optional-review-package) if available.
3. Run the following from the root of a reviewed checkout.

```sh
blood build --opt 1 -o bloodlink-registry
./bloodlink-registry index
blood test
./bloodlink-registry check
git diff -- catalog/index.json
```

4. Review the manifest, its index entry, and any companion files. Include only those files in your pull request. If the index changed upstream, rebase before rebuilding.
5. For a version upgrade, retain the ID and transport, increment the version and describe every change in the bytes sent or capabilities exposed. Users will compare the installed manifest with `review ID` before granting access again.
6. Describe expected outputs, limitations, source references, required permissions, and how tests were run. Distinguish synthetic fixtures from observations on hardware. Never include device addresses, serial numbers, raw capture data or secrets.

## Optional review package

BloodLink can prepare a local contribution preview after the owner confirms the integration works. Review every byte before agreeing to publish. Keep private notes, agent names, device selectors, credentials, and captured replies out of all submitted files, including fixed commands and sample data.

Each directory under `packages/` must match an existing `catalog/<id>.json` by ID and contain exactly three regular UTF-8 files of at most 64 KiB each. Avoid symbolic links and extra files. A package is optional for each adapter.

| File | Review requirements |
| --- | --- |
| `README.md` | Explain each operation, side effects, compatibility limits, and offline test procedure. |
| `permissions.json` | Include only `adapter`, `transport`, and `actions`. Set `adapter` to the catalog ID and copy the transport and full ordered action list exactly. This file cannot authorize device access. |
| `fixtures.json` | Provide an array of 1–256 objects. Each has exactly three string fields, `action`, `input`, and `expected`. Cover every declared action and no others. Inputs are limited to 4,096 bytes each. |

Use synthetic values and include boundary cases where helpful. For example, a fixed line request named `scale.read` might use the following fixture.

```json
[{"action":"scale.read","input":"0.125\r\n","expected":"0.125"}]
```

Run `./bloodlink-registry check` to verify the package layout, permissions, and coverage. Then use a trusted [BloodLink SDK](https://github.com/mrdulasolutions/bloodlink-sdk) to check the decoder against the synthetic replies. Replace `ADAPTER_ID` in the following command.

```sh
bloodlink-sdk test-file catalog/ADAPTER_ID.json packages/ADAPTER_ID/fixtures.json
```

Review command bytes and effects separately. Offline tests cannot establish physical device behavior. The catalog digest excludes companion files, so review their diffs even when the digest stays the same.

## Review criteria

A maintainer reviews the declared behavior and runs a trusted validator against the proposed files. The CI workflow uses the repository's code, so edits to validation logic require independent review. Submit new hardware operations separately to the runtime, with fixtures, explicit access checks and a driver. A registry pull request alone cannot enable a new transport.

Report vulnerabilities through [the private channel](SECURITY.md).
