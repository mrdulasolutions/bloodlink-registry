# BloodLink community registry

This GitHub repository hosts the versioned [adapter index](catalog/index.json) for [BloodLink](https://github.com/mrdulasolutions/bloodlink). The first record is [Mentra Live](catalog/mentra-live.json), already bundled with the runtime. The index distributes metadata. Executable drivers require separate review.

## Check this snapshot

Use Python 3.11+ on Linux in a reviewed checkout.

```sh
python3 check.py
python3 -m unittest
```

Use a trusted index SHA-256 from the runtime release with the [catalog search and import commands](REGISTRY.md). The bundled Mentra record can be searched but cannot overwrite the built-in handler.

## Submit an adapter

1. Develop and test your adapter with the [SDK](https://github.com/mrdulasolutions/bloodlink-sdk).
2. Fork this repository. Add a single validated public manifest under `catalog/<id>.json`. Include only the fields in the [manifest format](REGISTRY.md#format-and-limits).
3. Rebuild and check the index from the repository root.

```sh
stage=$(mktemp -d)
for file in catalog/*.json; do
  if [ "$file" != catalog/index.json ]; then cp "$file" "$stage/"; fi
done
python3 registry.py index "$stage"
cp "$stage/index.json" catalog/index.json
python3 check.py
```

4. Open a pull request with the manifest and updated index. Describe the model, supported firmware, reviewed source, permissions and tests. Exclude personal identifiers, secrets, raw captures and device logs.

Maintainers should compare the declared actions with the reviewed driver and validate the catalog with trusted tooling before merging.
