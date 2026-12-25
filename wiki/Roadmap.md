# Roadmap

**English** | [Português](pt/Roadmap.md) | [Español](es/Roadmap.md)

Only Linux x86-64 is implemented as a native language host/output. The initial platform scope is x86-64 and AArch64; no implementation or release date is implied by a planned item.

| Item | Status | Scope |
| --- | --- | --- |
| Linux x86-64 | Implemented | Reference architecture and native bootstrap. |
| Linux AArch64 / ARM64 | Planned | Separate Assembly emission and runtime; cross-compile and test first. |
| Self-hosting on AArch64 | Planned | Build Mailman for ARM64 after target emission works. Native Assembly bootstrap considered later. |
| Additional types | Candidates | UInt, Float, Bool, Char, Byte, Void, Ptr; later structures and enumerations. Width, conversion and safety rules remain open. |
| External modules and postman | Not implemented | External imports and package management. |
| Dynamic allocation and C interop | Not implemented | Heap, pointer rules and a C calling convention still need design. |
| Documentation and interface localization | Docs implemented; CLI planned | English canonical; Portuguese pt and Spanish es. Localize diagnostics/help independently of grammar. |
| License | Open decision | License not yet selected. |

The language grammar remains common across architectures; preserve the same observable behavior and tests while changing target emission and runtime. Letter OS remains a separate project.

[Reference index](Home.md)
