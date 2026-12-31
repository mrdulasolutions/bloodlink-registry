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
| `id` | 1–63 ASCII characters. Start with a lowercase letter, then lowercase letters, digits or hyphens. `index` is reserved. Only the exact reference manifest can use `mentra-live-sample` |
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
| `line.read` | Empty | Receive a single line from a locally selected serial port or TCP endpoint |
| `line.request` | 1–128 printable ASCII bytes, at least one non-space | Send the fixed value with LF, then receive one line. The agent cannot supply bytes |
| `binary.read` | 1–2048 bytes in decimal | Read exactly the selected number of bytes and return lowercase hex |
| `binary.request` | 1–256 bytes of hex pairs, a colon, then 1–2048 reply bytes in decimal | Send the reviewed bytes without a terminator and receive one fixed-size binary reply |
| `line.stream` | 1–16 lines in decimal | Collect LF or CRLF lines within 4096 bytes total and return an ordered JSON array |
| `bridge.call` | Empty | Send JSON with the declared capability ID and a string input. Decode one JSON string result from the `value` field |
| `usb.field` | One of `vendor_id`, `product_id`, `product`, `interfaces` | Read a single descriptor from a locally approved selector. Requires transport `usb`. Arbitrary paths and serial numbers are rejected |
| `usb.describe` | Empty | Reserved for `linux-usb` with transport `usb` |
| `ble.inspect`, `ble.battery`, `ble.status` | Empty | Reserved for `mentra-live` with transport `ble` |

All line, binary and bridge operations require transport `serial` or `network`. Each length or count is a decimal integer without leading zeros. See the [framed probe](examples/framed-probe.json) and [runtime session limits](https://github.com/mrdulasolutions/bloodlink/blob/main/docs/protocols.md). The owner binds an endpoint, reviewed manifest and capabilities in a [local connection](https://github.com/mrdulasolutions/bloodlink/blob/main/docs/connections.md). Neither endpoints nor credentials belong in the manifest. Calls can change device state. Review the fixed commands and the bridge's input validation before granting access.

The [Mentra Live reference package](https://github.com/mrdulasolutions/bloodlink-registry/tree/main/packages/mentra-live-sample) binds `ble.photo_once`, `ble.audio_once` and `ble.av_once` exclusively to the reviewed Mac driver. All three require empty values, the exact version and ordered action list, and fresh authorization for live use. The media definition may be reviewed and replayed across platforms. Community drafts cannot substitute their own operations. The separate `mentra-live` definition remains limited to telemetry and inspection.

The trusted runtime interprets the table. A community entry cannot add arbitrary executables, scripts or writable BLE endpoints. An unknown operation is a validation failure.

## Commands

Run these after `./bloodlink-registry` in the registry checkout. All file paths are relative to the working directory unless absolute. Start with `blood build --opt 1 -o bloodlink-registry`.

| Command | Result |
|---|---|
| `list` | Installed definitions, including the three bundled IDs |
| `search [TERM]` | ASCII case-insensitive substring search across compact JSON for every record of the active catalog |
| `research PUBLIC_MODEL` | Match a public model against the local catalog and prepare searches for the agent |
| `review ID` | Show an active catalog candidate and the SHA-256 of its exact bytes before installation or upgrade |
| `updates` | List installed community IDs with higher numeric versions in the active catalog and matching transports |
| `upgrade ID SHA256` | Activate the reviewed candidate after checking the exact digest, ID, transport and version |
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

Search uses `catalog/` unless `.local/catalog/` exists. An override requires its digest at `.local/catalog.sha256`. A mismatch stops catalog operations. Installation compares local records with adjacent digest files before use. Repeating an install with identical bytes succeeds. Installing changed bytes under an existing ID fails.

### Upgrade behavior

Review `updates` and compare `show ID` with `review ID`. The upgrade command accepts only the candidate's exact SHA-256, a higher numeric version, and the same ID and transport. Bundled IDs cannot be upgraded this way. The validator writes the new manifest to `.local/registry/versions/`, then switches the active digest atomically. Each load checks that digest again. The previous manifest may remain on disk.

Existing named connections pin the old manifest, so a changed version needs a new owner grant. Recheck every action, especially binary and line requests with side effects. Keep the workspace private and use one writer at a time.

### Failure handling

- **Invalid manifest** — check the schema, operation names, string values, duplicate keys and sizes.
- **Index mismatch** — review the changed bytes and provenance. Rebuild only if maintaining the reviewed source catalog.
- **Unknown adapter or digest mismatch** — confirm which checkout contains the install, then review the manifest and local digest. Never accept an unexpected change by simply rewriting its pin.

## Migrating from v1

The earlier format stored action names without behavior. Replace each string with an object containing its ID, operation and value. Review the operation against the published contract and test it with the SDK. Keep v1 checkouts separate from v2 until review completes. There is no automatic conversion of hardware permissions.
