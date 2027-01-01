# Mentra Live media 1.0.0

Try the complete adapter workflow with no hardware. The public [manifest](../../catalog/mentra-live-sample.json), [permission list](permissions.json) and [fixtures](fixtures.json) describe three separately approved operations. The [Mac driver](https://github.com/mrdulasolutions/bloodlink/blob/main/docs/mentra.md) runs in BloodLink. Installing this package never activates a sensor.

## 1. Rehearse offline

From the [registry](https://github.com/mrdulasolutions/bloodlink-registry) root with a built CLI, use these commands on macOS or Linux.

```sh
./bloodlink-registry check
./bloodlink-registry review mentra-live-sample
./bloodlink-registry replay mentra-live-sample
```

The replay must say `"live_access":false`. It runs three synthetic inputs through the Blood packet parsers used by the driver.

| Action | Input in fixtures.json | Expected observation |
|---|---|---|
| `camera.capture` | A checksummed K900 packet containing a generated 8 × 8 JPEG | `jpg framing, 155 bytes` |
| `microphone.sample` | A microphone notification with four 40-byte LC3 frames encoding a generated 440 Hz tone | `4 LC3 frames, 40 ms` |
| `av.stream` | Two JSON stream status messages with the same synthetic ID | `streaming,stopped` |

For a negative test, copy `fixtures.json` outside the package, change the final status in the input to `error` and run `bloodlink-sdk test-file catalog/mentra-live-sample.json PATH_TO_COPY`. It should fail for `av.stream`. Run it again against the original and expect three passing actions. This verifies packet framing and state transitions. No radio, camera, microphone, or media server is contacted. The Mac runtime test suite also decodes the tone to mono PCM.

## 2. Review in the runtime

Use a [BloodLink 0.9.0 or newer](https://github.com/mrdulasolutions/bloodlink#build-from-source) workspace. The reference definition is bundled on macOS. Install verifies it against the native driver. A different definition under this ID is rejected.

```sh
./bloodlink registry review mentra-live-sample
./bloodlink sdk test-file catalog/mentra-live-sample.json packages/mentra-live-sample/fixtures.json
./bloodlink registry install mentra-live-sample
./bloodlink registry verify mentra-live-sample
```

Choose a trusted MCP host with form support. Use the workspace [configuration](https://github.com/mrdulasolutions/bloodlink/blob/main/.mcp.json). The glasses must be awake and advertising, and the host needs Bluetooth permission. The Linux runtime supports the separate `mentra-live` telemetry adapter. It does not execute this media driver.

## 3. Choose one task in chat

> Connect my Mentra Live. Inspect the services, then ask what I want to do.

Approve only the matching device. Choose one of these tasks, confirm the destination and review only the named action. The agent switches to `mentra-live-sample` with `use_adapter` and requests a fresh investigation and grant. Each approved action gets one start. An attempt may consume permission even if transfer fails.

| Ask the agent | What to expect |
|---|---|
| “Take one photo and keep it on this Mac.” | `camera.capture` requests sound and the camera indicator. Look for a decodable JPEG or AVIF under `.local/samples`. No gallery copy is requested. |
| “Record up to five seconds on the glasses and save the WAV locally.” | `microphone.sample` stops the microphone, checks for late packets and decodes LC3 to 16 kHz mono PCM. Play the WAV privately before confirming. |
| “Send this agent one photo and a short sound clip.” | Ask for `camera.capture,microphone.sample` and approve `observe` after testing host support. |
| “Watch and listen while I show you a repair.” | Use `observe` with `av.stream`. Approve one encrypted local session and a single response with selected frames and sound. |
| “Stream the camera and glasses microphone to my own RTMPS receiver for up to 30 seconds.” | `av.stream` asks again at start. Enter a non-secret URL such as `rtmps://studio.example/live/glasses` in the trusted form. Replace the placeholder with your own receiver. Both tracks leave the glasses over Wi-Fi. The receiver may store or publish them. |

For external RTMPS broadcasting, first check that no other publisher is active. Starting can replace an existing stream. Use a reachable RTMPS ingest service, a trusted certificate and a dedicated route. Use lowercase DNS labels, the default port, 443 or 1936, and one to four lowercase path segments starting with letters. Never enter credentials or stream keys. The agent cannot set the URL. Cancel the tool call to request early shutdown. New host input also ends the session. Check **both tracks and the end of delivery** on your receiver. The glasses report status to BloodLink. The receiver controls playback and access by any agent. A chat host does not automatically receive a video feed.

If shutdown is uncertain or the indicator stays on, **power off the glasses immediately**. For any other failure, ask the agent to run `doctor` on the alias and action before proposing a fresh grant. Ask it to disconnect after testing. Revocation leaves local files and receiver copies in place. Delete them separately when finished.

## Give the agent eyes and ears

Use a trusted form-capable MCP host with native image and WAV support. Have the agent call `media_demo` first. This returns an 8 × 8 test JPEG and, on macOS, a synthetic tone. Check whether the agent actually receives both attachments. If the client drops either block, explain the limitation and keep that sensor off. A text-only client can still use the offline replay and local-only actions.

### One request in a prepared chat

With the Mac receiver ready and both attachment types verified, ask for one short video and audio observation. A trusted host can call BloodLink once.

```json
{"action":"quick","input":"mentra-live-sample","capability":"av.stream"}
```

Omitting `target` requires a single matching advertisement. A known local selector skips the full discovery window. The owner reviews the device, Bluetooth checks, both sensors and sharing with the named agent in one prompt. BloodLink waits up to 12 seconds for startup, requests stop after eight live seconds and delivers selected images and WAV audio after confirmed shutdown. Cancel to request an earlier stop. **Power off the glasses if the light stays on or shutdown is uncertain.** The chat provider may retain the response.

The result includes elapsed times or Doctor guidance. Access ends after the attempt. No saved alias or automatic retry follows. For a single Bluetooth sample choose `camera.capture` or `microphone.sample`. For multiple operations use the investigation and alias workflow below.

### Combined Bluetooth samples

> Let me show you my workbench. Get one photo and five seconds of sound, then tell me what you can see and hear.

After the investigation and selected grants, the agent calls the following tool with the actual alias. `observe` requires a separate, unchecked-by-default **capture and share** decision. The chat provider can process and retain the results. Do not share someone else's media without consent.

```json
{"action":"observe","target":"@glass","capability":"camera.capture,microphone.sample"}
```

For one sensor, supply just its action ID. The two Bluetooth samples are sequential. A photo failure stops the sequence. A successful result includes native MCP media blocks. Choosing `invoke` instead keeps the corresponding files local. Neither operation rereads an old recording.

### Continuous input over Wi-Fi

For motion and sound together, use `av.stream` as the goal and sole requested permission. On an Apple Silicon Mac with [Homebrew](https://brew.sh/), install the optional receiver once. Rehearse using only a generated video pattern and tone over encrypted loopback.

```sh
brew install ffmpeg-full
./bloodlink media-test
```

The glasses and Mac must share a trusted network. BloodLink uses the Mac's private IPv4 address on `en0`, a random high UDP port and a fresh SRT passphrase. Verify the glasses support encrypted SRT and can reach the Mac. Local firewalls and Wi-Fi client isolation can prevent delivery. No public ingest service or stream key is needed.

```json
{"action":"observe","target":"@glass","capability":"av.stream"}
```

The owner approves both sensors and agent sharing together. The Mac requests stop within 30 seconds and waits for the glasses to confirm. After shutdown, the tool sends **up to six time-ordered JPEGs and a mono WAV** to the chat in one response. The model sees selected moments and can miss events between frames. There is no continuous background model access. Cancellation, lost approval, missing tracks or an unconfirmed stop prevent sharing. Temporary receiver files are removed on normal exit. After a crash, delete leftover `.local/receiver-*` directories privately. If stop is uncertain, power off the glasses immediately.

For a separate external broadcast use `invoke` with `av.stream` and an owner-controlled RTMPS receiver. That mode returns status only. Never put a destination in agent arguments.

## 4. Build your own package

Use a **new ID**, list the smallest set of actions, copy their exact order into `permissions.json` and include synthetic cases for every action. Reuse an existing [operation](https://github.com/mrdulasolutions/bloodlink-registry/blob/main/REGISTRY.md) or implement a new driver with runtime checks before publishing a binding. Provide independent success and failure tests. Follow the [review checklist](https://github.com/mrdulasolutions/bloodlink-registry/blob/main/CONTRIBUTING.md#optional-review-package). Omit real addresses, recordings, endpoints, keys and local approvals.

## Evidence and limits

On one physical Mentra Live and Mac, the earlier driver delivered a JPEG over L2CAP and a short microphone recording with stop confirmation. The Mac decoder, MCP attachments and encrypted SRT receiver have synthetic coverage, including rejection of a wrong passphrase. The RTMPS control flow has offline coverage. End-to-end streaming on glasses, receiver delivery, GATT fallback and AVIF capture still need physical verification. Firmware support varies. See [Mentra streaming](https://docs.mentraglass.com/bluetooth-sdk/camera-streaming), [audio](https://docs.mentraglass.com/bluetooth-sdk/audio) and the [reviewed SDK request model](https://github.com/Mentra-Community/mentra-bluetooth-sdk-ios/blob/0c7d9c1a9f9f9a4931ec995fd2a1673ee2c2327b/ios/Source/Streaming/StreamModels.swift#L321-L452).
