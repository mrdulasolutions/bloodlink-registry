# BloodLink registry specification

Revision 2 · [Catalog](catalog) · [Blood implementation](registry.blood) · [Conformance tests](registry_tests.blood) · [Runtime](https://github.com/mrdulasolutions/bloodlink) · [SDK](https://github.com/mrdulasolutions/bloodlink-sdk)

## Manifest v2

A manifest is a UTF-8 JSON object up to 16 KiB. Every listed field is required. Duplicate and unknown keys fail validation, including inside an action.

```json
{
  "schema": 2,
  "id": "room-sensor",
  "version": "1.0.0",
  "name": "Room sensor",
  "transport": "virtual",
  "actions": [
    {"id": "humidity.read", "op": "number.scale", "value": "100"},
    {"id": "unit.read", "op": "literal", "value": "% RH"}
  ]
}
```

| Field | Constraint |
|---|---|
| `schema` | Integer 2 |
| `id` | 1–63 ASCII characters. Start with a lowercase letter, then lowercase letters, digits or hyphens. The index name is reserved |
| `version` | Three decimal components, each 1–7 digits without redundant leading zeros |
| `name` | 1–80 printable ASCII characters excluding quotes and backslashes. Whitespace alone is invalid |
| `transport` | `virtual`, `usb`, `ble`, `serial` or `network`. Declaring a transport never creates a new driver |
| `actions` | 1–64 unique action IDs. Same character rules as adapter IDs, plus dots and underscores after the initial letter |
| `actions[].value` | A UTF-8 string of at most 1,024 bytes. Additional limits depend on the operation |

### Operation bindings

| `op` | `value` | Behavior |
|---|---|---|
| `literal` | Text | Return a constant |
| `text.prefix` | Prefix | Prepend text to caller input |
| `number.scale` | Integer string from 1 to 1000000000 | Divide the caller's finite numeric input by this value |
| `usb.field` | One of `vendor_id`, `product_id`, `product`, `interfaces` | Read a single descriptor from a locally approved selector. Requires transport `usb`. Arbitrary paths and serial numbers are rejected |
| `usb.describe` | Empty | Reserved for `linux-usb` with transport `usb` |
| `ble.inspect`, `ble.battery`, `ble.status` | Empty | Reserved for `mentra-live` with transport `ble` |

The trusted runtime interprets the table. A community entry cannot add arbitrary executables, scripts or writable BLE endpoints. An unknown operation is a validation failure.

## Commands

Run these after `./bloodlink-registry` in the registry checkout. All file paths are relative to the working directory unless absolute. Start with `blood build --opt 1 -o bloodlink-registry`.

| Command | Result |
|---|---|
| `list` | Installed definitions, including the three bundled IDs |
| `search [TERM]` | Case-sensitive substring search across compact JSON for every record of the active catalog |
| `inspect FILE` | Parse a single file and return its SHA-256 plus validated manifest |
| `show ID` | Resolve one definition by ID and return its manifest |
| `verify ID` | Resolve one definition and print its file digest. Run `check` to validate bundled files against the index |
| `install ID` | Import an active catalog record into this checkout |
| `install FILE.json [SHA256]` | Import a local reviewed file. Supply the digest when transferring from another source |
| `export ID FILE` | Write exact manifest bytes to a new destination and print the digest |
| `index [DIR]` | Regenerate index.json, defaulting to catalog/ |
| `check [DIR [SHA256]]` | Reconstruct the index and compare it to disk and, optionally, a trusted digest |

### Catalog integrity

Put one `<id>.json` per definition in a flat directory. The only additional file allowed is `index.json`. The validator refuses symbolic links, folders, mismatched filenames and more than 512 records. Each value of [the index](catalog/index.json) is the lowercase hex SHA-256 of the exact file bytes. Keys are sorted by ID and serialized as compact JSON with no trailing newline. The digest of those bytes identifies the snapshot.

Search uses `catalog/` unless `.local/catalog/` exists. An override requires its digest at `.local/catalog.sha256`. On mismatch, search fails rather than silently using a different source. Installation compares local records with adjacent digest files before use. Repeating an install with identical bytes succeeds. Changing bytes for an installed ID fails. Use a fresh checkout to evaluate another version.

### Failure handling

- **Invalid manifest** — check the schema, operation names, string values, duplicate keys and sizes.
- **Index mismatch** — review the changed bytes and provenance. Rebuild only if maintaining the reviewed source catalog.
- **Unknown adapter or digest mismatch** — confirm which checkout contains the install, then review the manifest and local digest. Never accept an unexpected change by simply rewriting its pin.

## Migrating from v1

The earlier format stored action names without behavior. Replace each string with an object containing its ID, operation and value. Review the operation against the published contract and test it with the SDK. Keep v1 checkouts separate from v2 until review completes. There is no automatic conversion of hardware permissions.
