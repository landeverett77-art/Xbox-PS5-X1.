# Language Server Protocol integration

## Decision

Use the Language Server Protocol (LSP) as the editor/developer-tooling integration boundary for this repository. LSP is not a game runtime dependency and does not belong in the Android/Xbox/PS5 shipping binaries or the Ktor lobby service.

The upstream specification repository is maintained separately at:
https://github.com/landeverett77-art/language-server-protocol

The source repository identifies LSP 3.18 as Current and 3.19 as Upcoming in `_data/specifications.yml`. Pin this project's interoperability baseline to **LSP 3.18** until a deliberate compatibility update is reviewed.

## Where LSP helps this project

| Project area | Language tooling | Expected editor features |
| --- | --- | --- |
| Flutter/Dart dashboard | Dart analysis server through the editor's Dart/Flutter integration | Diagnostics, completion, go-to-definition, references, refactoring |
| C++ engine and platform adapters | clangd using the repository's CMake compilation database | Diagnostics, completion, symbol navigation, rename |
| Kotlin Ktor orchestrator and Android client | Kotlin language tooling supported by the selected IDE | Diagnostics, completion, navigation, inspections |
| JSON/YAML deployment and CI files | Editor-provided JSON/YAML language services | Schema validation, completion, diagnostics |

LSP clients and servers communicate using JSON-RPC messages over a transport such as stdio. The editor launches/connects to the language server; the server indexes source and reports diagnostics. This is a developer workstation workflow, not a service exposed to game clients.

## Repository integration rules

1. Keep each language server as a development tool. Do not add LSP libraries to the Flutter app, native game runtime, Ktor production artifact, Docker runtime image, or PlayFab game-server image.
2. For C++, generate a CMake compilation database with `CMAKE_EXPORT_COMPILE_COMMANDS=ON` for the active build directory. Point clangd at that database; do not hand-maintain divergent compiler flags.
3. Keep Dart analysis settings in the existing `analysis_options.yaml` if one is present. Do not create conflicting analyzer configurations.
4. Let the Kotlin IDE/plugin use the actual Gradle modules and wrapper once available. Do not invent source roots or pretend a language server can compensate for a missing Gradle build.
5. Use the JSON/YAML language services already supported by the developer's editor for Compose and Kubernetes manifests. Validate deployment resources with their native tools in CI as well.
6. Keep language-server processes local to the developer environment. Do not expose their stdio/TCP endpoints through the cross-play orchestrator or public ingress.
7. Treat diagnostics as advisory until the corresponding compiler, formatter, or test command confirms the issue.

## Protocol compatibility

- Baseline: LSP 3.18.
- Preserve JSON-RPC framing and request/response correlation. Do not treat a notification as a request or invent a response for a notification.
- Capability negotiation is directional: clients advertise client capabilities; servers advertise server capabilities. Use only methods and capabilities both sides support.
- Dynamic registration, cancellation, progress, document synchronization, and workspace operations must follow the negotiated capabilities.
- Keep URI handling, document versions, position encodings, and ranges consistent with the negotiated protocol. Do not assume UTF-16 positions if a different encoding was negotiated.
- Unknown optional fields and future methods should be handled according to the specification; avoid brittle assumptions about object property order.

## Source and licensing

The upstream repository contains the LSP specification site and its versioned protocol material. Its `License.txt` identifies the specification content as Creative Commons Attribution 4.0 International; `License-code.txt` identifies code as MIT. This integration document links to the upstream source rather than copying the specification wholesale. If protocol text or code is copied into this repository later, preserve the applicable attribution and license notices and verify the license for that exact file.

## Validation workflow

For a change that affects editor protocol behavior:

1. Identify the exact LSP method, notification, capability, type, and direction involved.
2. Compare the normative LSP 3.18 text with the language server's actual implementation and client capability configuration.
3. Add a focused editor/tooling test or reproducible manual test.
4. Run the language's normal compiler, formatter, and tests; LSP diagnostics alone are not a build result.
5. Keep editor tooling optional so a missing language server never prevents application builds or deployment.

For a change to the upstream LSP specification or the vscode-languageserver-node implementation itself, use the source repository's `.github/skills/lsp-node-protocol-consistency/SKILL.md` workflow. That workflow requires both repositories and compares the generated meta-model artifacts; this application repository is not itself a replacement for either upstream source.

## Current status and boundaries

This commit establishes the integration policy and protocol baseline. It does not install a language server, add an LSP server implementation, copy the full specification, or change runtime dependencies. The actual IDE language-server binaries and local editor settings should be selected based on the development environment. The cross-play lobby/WebSocket/UDP implementation remains independent.
