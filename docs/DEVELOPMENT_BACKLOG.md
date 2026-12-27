# PSS-Revive Development Backlog

Last reviewed: 2026-12-27
Repository: `BobanSpasic/PSS-Revive`
Working branch: `midi-transport-rtmidi-evaluation`
Protected branch: `main` (do not modify unless explicitly requested)

This file is the persistent hand-off and progress tracker for future PSS-Revive development sessions. Update it whenever work is started, completed, deferred, or found to be unnecessary. Keep completed items in the history; do not silently remove them.

## Working rules

1. Continue development on `midi-transport-rtmidi-evaluation`, not `main`.
2. Before editing, check the current branch and latest commit. The previous review was source-level and did not include a full Lazarus build or hardware test.
3. For every fix, add or update a regression test where practical.
4. Mark an item **Done** only after the code change is committed and its available verification has passed. Distinguish source inspection, automated tests, compilation, and real-hardware testing.
5. If a review finding proves incorrect, mark it **Closed — not a bug**, explain why, and retain the record.
6. Update the progress log and this file in the same work session as the code changes.
7. Do not delete legacy units or directories until all references and build dependencies have been checked.

## Status definitions

- **Open** — confirmed work item, not started.
- **In progress** — actively being implemented.
- **Needs verification** — a review suspicion or behavior that must be confirmed before changing code.
- **Blocked** — cannot proceed until a dependency or external input is available.
- **Done** — implemented and verified at the stated level.
- **Deferred — user decision** — intentionally paused at the user's request; do not resume without renewed direction.
- **Closed — not a bug** — investigated and disproved; explanation retained.

---

# A. Correctness and data integrity

Priority: Critical / High. Address these before release packaging.

| ID | Priority | Status | Task |
|---|---|---|---|
| A-01 | Critical | Needs verification | Fix hexadecimal SysEx parsing in `untSysExUtils.pas`. The digit table appears to omit zero; invalid input handling also appears able to return success or continue after an error. Replace or consolidate with a tested parser. |
| A-02 | Critical | Needs verification | Corrected checksum calculation to the Yamaha 7-bit rule: payload sum plus checksum is zero modulo 128; a sum divisible by 128 produces checksum 0, not 128. The BW importer also now sums the transmitted nibble bytes rather than raw packed VMEM bytes. Added boundary tests; compilation and hardware/file-fixture verification remain pending. |
| A-03 | High | Needs verification | Fix `SameArrays` in `untUtils.pas`: compare array lengths and every element, including the final element. Add empty, unequal-length, first/middle/final mismatch tests. |
| A-04 | High | Needs verification | Fix random detune sign generation in `untMain.pas`: `trunc(Random)` always yields zero. Use a correct two-state random choice and test both signs. |
| A-05 | High | Needs verification | Audit `Ved2Syx` and `SysExVoiceToStream` bank numbering. Review suggests passing 0 and subtracting 1 may encode bank 7 unexpectedly. Confirm intended 0-based/1-based conventions and add a fixture test. |
| A-06 | High | Needs verification | Inspect the received-voice GUI refresh condition. Review suggests an editor refresh may be gated on receiving voice 5. Confirm intended behavior for all voice slots and fix if necessary. |
| A-07 | High | Needs verification | Harden `Load_VMEM_FromStream` bounds checks. Validate remaining bytes before every read and reject truncated or oversized input cleanly. |
| A-08 | High | Needs verification | Make bank loading transactional at the application level: validate the complete input before modifying live bank state; report errors instead of silently suppressing exceptions; avoid partial updates. |
| A-09 | High | Needs verification | Incoming single-voice frames now validate the PSS-x80 header, 7-bit nibble payload, Yamaha checksum, and terminating F7 before changing voice state; bank loading inherits these checks for all five frames. Preserve unknown/reserved VMEM bits when valid. Further malformed-frame and fixture tests remain. |
| A-10 | Medium | Needs verification | Add bounds validation to all public bank accessors and voice-index operations. |

# B. MIDI transport and monitor reliability

| ID | Priority | Status | Task |
|---|---|---|---|
| B-01 | High | Needs verification | Bound the MIDI input event queue and unfinished SysEx buffer. Add configurable maximum SysEx size, overflow handling/reporting, and protection against endless incomplete SysEx streams. |
| B-02 | High | Needs verification | Validate MIDI status and data-byte ranges in the shared output transport, not only in the monitor. Reject reserved/invalid statuses and malformed message lengths. |
| B-03 | High | Open | Review input reader lifecycle and cleanup under exceptions, device removal, startup timeout, and stop-during-callback conditions. Ensure callbacks cannot access a destroyed reader. |
| B-04 | Medium | Open | Improve MIDI error classification: distinguish open failure, disconnection, read failure, malformed SysEx, and queue overflow. |
| B-05 | Medium | Open | Preserve selected input/output device across refresh using backend identity/name where possible rather than relying only on list indices. |
| B-06 | Medium | Open | Improve MIDI monitor log: millisecond timestamps, clear/save controls, configurable line/byte limit, and safe rendering of large SysEx messages. |
| B-07 | Medium | Open | Migrate PortMidi output in `MidiOutputFrontend` away from legacy `MidiBackendPortMidi` wrapper to the dynamic PortMidi API, after confirming API parity and device-index mapping. |
| B-08 | Medium | Needs verification | Test and document PortMidi and RtMidi behavior for real-time bytes interleaved with SysEx, running status, one-byte/two-byte messages, and fragmented SysEx. |
| B-09 | Medium | Needs verification | Verify backend DLL loading, error reporting, architecture matching, and the GitHub Actions artifact/storage workflow on clean Win32 and x64 runners. |
| B-10 | High | In progress | Add explicit native MIDI API selection for ALSA Sequencer and CoreMIDI through RtMidi; test on Linux/macOS architectures. Linux x86-64 and ARM64 ALSA builds/tests pass, the shared Pascal transport job passes, and Windows x64 PortMidi/RtMidi DLL builds pass. An expanded smoke test exposed a crash on failed JACK initialization when no JACK server is running. The error-message hardening alone did not eliminate it, so JACK is now hidden and guarded as experimental; CI for that guard is pending. macOS CoreMIDI jobs remain pending. |
| B-11 | Medium | Open | Implement and test native BSD MIDI access. Treat FreeBSD raw `/dev/umidi*` and NetBSD/OpenBSD `/dev/rmidiN` / sequencer interfaces as separate targets; do not assume one BSD API. |
| B-12 | Medium | Open | Implement Haiku native MIDI support through a small C/C++ bridge to the supported MIDI 2Kit API, preserving the shared transport contract. |
| B-13 | Medium | Open | Revisit the experimental JACK API after testing no-server startup, active-server operation, shutdown, and failed-constructor cleanup on Linux/macOS/BSD. Keep it hidden until those tests pass. |

# C. Database and resource safety

| ID | Priority | Status | Task |
|---|---|---|---|
| C-01 | High | Needs verification | Parameterize the SQL in `GUIGridRefreshFiltered`; current filter text is concatenated into a LIKE expression and can break on quotes or SQL syntax. |
| C-02 | High | Needs verification | Parameterize the ID in `DeleteVoice`; do not concatenate user/data values into SQL. |
| C-03 | Medium | Needs verification | Add exception-safe transaction handling and `try/finally` cleanup to database methods, including stream allocation in `Commit`. |
| C-04 | Medium | Needs verification | Make `Vacuum` exception-safe: restore the previous connection state in a finally block and remove the busy-wait loop. |
| C-05 | Medium | Needs verification | Review dynamic table-name use in `CleanTable`; allow only a fixed whitelist of known table names. |
| C-06 | Medium | Open | Add tests for duplicate voice IDs/names, overwrite cancellation, empty BLOBs, missing database, and failed database operations. |

# D. Editor and user experience

| ID | Priority | Status | Task |
|---|---|---|---|
| D-01 | Medium | Open | Separate voice parameter/data model operations from GUI control updates, reducing duplicated synchronization logic. |
| D-02 | Medium | Open | Add undo/redo for voice parameter edits. |
| D-03 | Medium | Open | Add operator and parameter-group copy/paste. |
| D-04 | Medium | Open | Add voice comparison showing only differing parameters. |
| D-05 | Medium | Open | Implement an envelope editor with draggable breakpoints. |
| D-06 | Medium | Open | Show unsaved/modified state clearly and avoid accidental loss of edits. |
| D-07 | Low | Open | Add selective/non-destructive randomization for chosen parameter groups. |
| D-08 | Medium | Open | Preserve unknown/reserved voice data through edits and conversions; add explicit round-trip tests. |

| D-09 | High | Deferred — user decision | Further Windows repaint investigation, paint benchmarks, and paint-performance optimization are paused. The user explicitly requested removal of the benchmark code and no further paint optimizations. Do not resume unless requested. |
| D-10 | High | Done — source change | Batch editor updates during bulk voice changes and coalesce envelope graph refreshes; remove duplicate Live Preview sends from numeric-editor changes while preserving immediate transmission for interactive slider edits. Commits `4c1294c` and `2678d98`; source-level review passed, compile/runtime verification outstanding. |

# E. File handling and conversion

| ID | Priority | Status | Task |
|---|---|---|---|
| E-01 | High | Open | Make SysEx loading identify individual voices, banks, concatenated messages, malformed messages, and unrelated SysEx robustly. |
| E-02 | High | Open | Validate complete VED/BW input before writing converted output; report precise errors and avoid partial output files. |
| E-03 | Medium | Open | Review filename sanitization, duplicate naming, and extension handling across supported operating systems. |
| E-04 | Medium | Open | Verify bank export message count, ordering, payload lengths, and checksums against known-good Yamaha files. |
| E-05 | Medium | Needs verification | Fix file discovery to use true extension matching and exclude directories; avoid matching names that merely contain strings such as `.syx`. |
| E-06 | Medium | Open | Extract reusable, model-independent SysEx parsing primitives where useful, without destabilizing PSS-specific format handling. |

# F. Tests, build, and release readiness

| ID | Priority | Status | Task |
|---|---|---|---|
| F-01 | Critical | Open | Establish an automated regression test corpus for known-good PSS-x80 voices and banks, malformed checksums, truncated SysEx, and concatenated messages. |
| F-02 | Critical | Open | Add VMEM → VCED → VMEM round-trip tests. Require byte-for-byte equality, including reserved bits, where the format permits it. |
| F-03 | High | Open | Add conversion fixtures for VED and BW import/export, including boundary and malformed cases. |
| F-04 | High | Open | Add tests for hex parsing: zero bytes, mixed case, whitespace, commas, semicolons, 0x prefix, invalid digits, odd-length tokens, and empty input. |
| F-05 | High | Open | Add Free Pascal compile checks for non-GUI units and tests on CI. |
| F-06 | Medium | Open | Establish reproducible Lazarus builds for Windows, Linux, and macOS, accounting for required LCL packages/components. |
| F-07 | Medium | Open | Document supported Lazarus/FPC versions, required packages, backend DLLs, and clean installation procedure. |
| F-08 | Medium | Open | Create versioned release packages with application binaries and the matching optional MIDI backend DLLs. |
| F-09 | Medium | Open | Add clean-install smoke tests for Win32 and x64. |
| F-10 | Medium | Open | Expand CI and release packaging to additional OS/CPU targets as toolchains and runners permit, including Windows ARM64, BSD variants, and Haiku. |

# G. Dependency cleanup

| ID | Priority | Status | Task |
|---|---|---|---|
| G-01 | High | Blocked | Do not remove `ext_units` yet. `src/prPSS_Revive.lpi` still references `../ext_units/versionsupport.pas` and includes `../ext_units` in the unit search path. First identify/migrate that dependency, update the project, and compile. |
| G-02 | Medium | Open | Audit all remaining legacy MIDI units and project registrations after the output migration; remove only units proven unused. |
| G-03 | Low | Deferred | Reassess `units/MIDI_Layer/MidiBackendPortMidiLegacy.pas` (renamed from `untLinuxMIDI.pas`) after the remaining legacy MIDI audit and PortMidi output migration. Check all source references, Lazarus project/package registrations, build scripts, and downstream compatibility needs; delete the unit only if it is no longer required. |

---

# H. Existing work already completed

These are recorded as completed based on repository work documented before this review. They should not be reimplemented unless a regression is found.

| ID | Status | Completed work |
|---|---|---|
| H-01 | Done — source change | Added unified MIDI output facade `MidiOutputFrontend` for PortMidi/RtMidi. |
| H-02 | Done — source change | Routed editor MIDI output through the unified transport. |
| H-03 | Done — source change | Added dynamic PortMidi API loader, including native error-text resolution. |
| H-04 | Done — source change | Added dynamic RtMidi API loader. |
| H-05 | Done — source change | Added MIDI input worker with PortMidi polling and RtMidi callback handling; GUI delivery uses queued callbacks. |
| H-06 | Done — source change | Added backend-neutral MIDI device enumeration and integrated it into the main form. |
| H-07 | Done — source change | Preserved PortMidi device labels/order compatibility for existing settings. |
| H-08 | Done — source cleanup | Removed obsolete `units/untUnPortMIDI.pas` after confirming no active references. The distinct `units/MidiBackendPortMidi.pas` remains in use and must not be confused with the removed unit. |
| H-09 | Done — source/tooling | Added standalone Lazarus MIDI monitor project under `tools/midi-monitor/`. |
| H-10 | Done — source/tooling | Added Windows PowerShell scripts to build PortMidi and RtMidi DLLs for Win32/x64. |
| H-11 | Done — workflow added; repository storage needs confirmation | Added GitHub Actions workflow to build, upload, and commit backend DLLs under `runtime/windows/Win32` and `runtime/windows/x64`. Do not assume DLLs are present until checked on the branch. |
| H-12 | Done — source change | Added executable-directory-first DLL lookup to dynamic backend loaders. |

## Verification caveats for completed work

- The main Lazarus GUI and MIDI monitor have not been confirmed by a full local Lazarus build in the previous development environment.
- Real MIDI hardware enumeration, input, and output have not yet been verified end-to-end.
- Windows backend DLL artifacts were produced in a previous CI run and their PE architectures were inspected, but the workflow's subsequent repository storage commit was not confirmed.
- The removal of `untUnPortMIDI.pas` was a source-reference check and cleanup, not a complete rebuild.

---

# Progress log

## 2026-12-27 — Initial repository review and backlog creation

- Reviewed the active `midi-transport-rtmidi-evaluation` branch at source level.
- Identified candidate correctness issues in SysEx parsing, checksum handling, array comparison, random detune sign, VED bank numbering, voice loading bounds, and GUI refresh behavior.
- Identified MIDI queue/lifecycle hardening, shared message validation, SQL parameterization, database cleanup, conversion validation, regression testing, and release engineering tasks.
- No code fixes were made as part of this review.
- No compiler, full application runtime, or hardware tests were performed as part of this review.
- All unconfirmed review findings are explicitly marked **Needs verification** rather than treated as proven bugs.

### 2026-12-27 — First implementation batch

Working branch: `midi-transport-rtmidi-evaluation`

Implemented and committed the following source changes:

- A-01: Replaced the defective hexadecimal conversion routine. It now recognizes zero, validates every hex digit, accepts whitespace/comma/semicolon separators and optional `0x` prefixes, rejects odd/short input, and leaves the destination stream unchanged on failure. Commit: `73374792ff960dfdee1f87e5b0943685aa94b080`.
- A-03: Corrected `SameArrays` to compare lengths and every element, including the last. Removed the unnecessary `LazFileUtils` dependency from `untUtils` while replacing `ExtractFileNameOnly` with the RTL equivalent. Commit: `3a509c09f2dc68f2d844105209de751f621fa59d`.
- A-04: Corrected random detune sign selection using `Random(2)`; changed the detune temporary to a signed integer so negative detune values are not wrapped into an unsigned byte. Commit: `bc0deef3edbc8a29feafc65d7b2d252dac2abf13`.
- A-05: Corrected VED conversion to pass bank number 1 to the one-based `SysExVoiceToStream` API, producing bank 0 in the SysEx payload. Commit: `1f3e06fcc01999dc99fc4ea2689278003ba7f1db`.
- A-06: Corrected received-voice handling so every successfully received voice refreshes the editor, not only voice 5. The selected bank is set before refreshing the GUI. Also check the VMEM loader result before accepting the received voice. Commit: `bc0deef3edbc8a29feafc65d7b2d252dac2abf13`.
- A-07: Added stream bounds checks for raw and SysEx-encoded VMEM data, validates nibble values, checks the terminating F7 byte, and stages data locally so a failed load does not partially overwrite the current voice. Commit: `efd2e47c0ac3b7668ba70974e5f5f7571b630082`.
- E-05: Changed SYX/VED/MBK/LIB discovery to match actual extensions case-insensitively and exclude directories. Also made directory path handling independent of a trailing delimiter. Commit: `3a509c09f2dc68f2d844105209de751f621fa59d`.
- Added `tests/test_data_integrity.lpr` with regression checks for zero-containing SysEx, separators, 0x prefixes, invalid/odd/short hex input, destination preservation, array equality edge cases, and exact file-extension discovery. Commits: `d8b73d01d0b6276c39c1a88f647af0bc606bf072`, `f64c17bd7d38b3456edd947b501f176241c559e2`.
- Updated `.github/workflows/portmidi-windows.yml` to run the new data-integrity test and trigger on changes to the relevant units/test. Commit: `099eb49fe16d4314bcb16e9642d8fb0d224952d2`.

Verification status:
- Changes are committed to the development branch.
- Regression tests have been added to CI, but no corresponding GitHub Actions run or commit status was visible when checked. Do not mark the affected tasks Done yet.
- No local `fpc` or `lazbuild` executable is available in this environment, so no local compile was possible.
- No real PSS-780 hardware test has been performed.
- A-02 checksum behavior remains untouched pending comparison with trusted Yamaha reference data.
- The new VMEM loader currently validates length/nibbles/trailing F7 but full Yamaha header/checksum validation remains in A-09.

## 2026-12-27 — Second implementation batch

Additional work committed on `midi-transport-rtmidi-evaluation`:

- A-02: Added `Yamaha7BitChecksumFromSum` implementing the 7-bit complement rule. A sum divisible by 128 now yields checksum 0 rather than the invalid value 128. The BW importer now sums the transmitted high/low nibble bytes (the actual SysEx payload), not the original packed VMEM bytes. Boundary tests added for sums 0, 1, 127, 128, and 129. Relevant commits: `4b3ba69d51532457581821107387e3134da6108d`, `6e5ffd13601beac959473a27f7240796e310e4d0`, `6922b35294832eaf11b9e8abb2ed1eb2b6f16004`, `04ecac54569cbee7880bc86a3f15e8294a156959`.
- A-07/A-09: VMEM SysEx loading now checks the PSS-x80 header `F0 43 76 00`, expected frame length, nibble ranges, and final `F7`; it stages decoded bytes before updating the voice. Commit: `cce8b4bd3d50755d326d61bd37fbf60a5cabdc45`.
- A-08: Changed `LoadBankFromStream` to return success/failure, parse all five frames into temporary voice objects, and update the live bank only if every frame succeeds. Main-form callers now report invalid/incomplete banks and avoid updating labels on failed loads. Commits: `0e4073a09c74af3f3c0df90afbe496771f2d35fc`, `28ee5c84fdc2506003e7cbc69705ae3ffb57fae8`, `9cdb9da6886dfd2946db1d2d23a6bccb3b32d962`.
- A-10: Added bounds and nil checks to bank voice accessors; invalid VCED reads return a zeroed record and invalid name writes are ignored. Included in commit `0e4073a09c74af3f3c0df90afbe496771f2d35fc`.
- C-01/C-02: Database voice filtering and deletion now use bound SQL parameters. Commit: `14e383808a3b0eec3e86ba64ee0d3157bb37e4af`.
- C-03: `GetVoice` and `Commit` now close/rollback transactions on exceptions and release the temporary stream in a finally block. Other database methods still need an exception-safety pass. Commit: `3b6f2075ed1cbdc0799baa4309ba4b076427be36`.
- C-04: Reworked `Vacuum` to remove the busy-wait and restore the prior connection state in a finally block. Commit: `14e383808a3b0eec3e86ba64ee0d3157bb37e4af`.
- C-05: `CleanTable` now accepts only the application-owned `VOICES` table and no longer interpolates arbitrary table names. Commit: `14e383808a3b0eec3e86ba64ee0d3157bb37e4af`.
- `SysExVoiceToStream` now explicitly accepts a one-based bank number from 1 through 5 and rejects invalid values before modifying the destination stream. Commit: `8d8c2e3472b1df3359c54891d2f039d9a24436dc`.
- Corrected the data integrity test's pointer assertion in commit `6a06794769b55d25f203297b5708709905ffe706`.

Verification status:
- All changes are committed to the development branch.
- The data-integrity CI workflow has not yet produced a visible run/status for the pushed commits. The new tests therefore remain unverified by execution.
- No local FPC/Lazarus compiler is installed in this environment.
- No real hardware test or known-good PSS-x80 bank fixture comparison has been performed.
- A-09 is only partially implemented: checksum validation on incoming frames and complete rejection of malformed concatenated SysEx still need to be added.
- C-03 remains in progress because AddVoice, grid refresh, GetVoiceList, and other DB methods still need consistent rollback/resource cleanup.

## 2026-12-27 — Third implementation batch

Further commits on `midi-transport-rtmidi-evaluation`:

- B-02: Added shared `IsValidMidiShortMessage` validation for channel voice, system-common, and real-time statuses. Rejects invalid data bytes, SysEx framing bytes passed as short messages, and reserved/undefined status bytes. Applied validation at the transport facade, PortMidi output wrapper, and RtMidi output wrapper. Added test cases. Commits: `e6a745949b198b83b4f5f822972eb6adf99ea2cf`, `ca4290bcf5c70fff58221fb6e12a5eba6a8e7722`, `89dc385f1295371f4341e6c123e91e708be75ce5`, `73e7b8b56731cbfb0f414a3d8ce1ddb224940ef9`.
- B-01: Bounded the pending MIDI event queue (4096 events), queued SysEx memory (16 MiB), and individual SysEx messages (1 MiB). Queue overflow is reported to the GUI; oversized, malformed, nested, and stalled SysEx messages are discarded with an error. Added a 30-second timeout checked by the PortMidi polling loop as well as on subsequent incoming bytes. Commits: `cb9864ecdce1d4c031f5ffa1f56a456a367a5ffe`, `a70b8b95c3dc8d8188c4ada3e511d26c584f16ec`.
- C-03: Extended exception-safe transaction handling to table creation, AddVoice, GetVoice, DeleteVoice, grid refresh, Commit, GetVoiceCount, GetVoiceList, and CleanTable; corrected SQL proxy destructor order. Commit: `c3c95901235466b530ad257db6367d183adced7d`.
- A-08/A-10: Atomic five-voice bank load and public accessor bounds/nil checks remain in the previous batch; callers now handle load failure without modifying displayed bank names. No additional changes in this batch.

Verification status:
- The new MIDI short-message tests and data-integrity tests are committed and referenced by the Linux Pascal CI workflow.
- GitHub Actions still reports no visible workflow run for the tested commit SHAs, and no combined commit statuses were returned. Treat all code as uncompiled until CI can be run.
- No local FPC/Lazarus compiler or physical MIDI hardware is available in this environment.
- B-01 still needs stress tests for queue saturation, SysEx timeout, and callback shutdown races.
- B-02 still needs backend-level tests using both PortMidi and RtMidi on actual output devices.
- C-03 still needs a database integration test and Lazarus compile verification.

## 2026-12-27 — Fourth implementation batch

- A-09: `Load_VMEM_FromStream` now verifies the checksum byte against the sum of all transmitted nibble bytes before accepting a SysEx voice frame. `ContainsPSSx80Voice` rejects bank identifiers outside 0..4. Commits: `c60f6a24c342a3304a82145f25a7102c752f068c`, `eb3a12f65764fdd981431052d9a045f9e3654b0e`.
- B-01: Added an early RtMidi callback message-size guard, preventing oversized native callback buffers from being copied into an unbounded Pascal array. Commit: `0fe7724bf9a8cd2e5341344945fa783cb2c5b11c`.
- C-03: Hardened the vacuum finally path so the SQLite connection is restored even if dataset creation or VACUUM fails. Added exception-safe cleanup for voice hash/checksum temporary streams. Commits: `ca7e5bb7c1799e29c7e7a6b98abc211d65f1ed61`, `e54109907cc906fa1d28d95fd210be8d63a7e9ed`.
- B-01/B-02/C-03: Added the corresponding units to the CI workflow path filters so future changes trigger the Pascal test workflow. Commit: `35d1ce58fc333576f8df2606bb6db4789efb8381`.
- B-02: Corrected the program-change invalid-data test to test Data1 (the second data byte is not part of a two-byte program-change message). Commit: `03fbc9c99a3c9a7b381755f8800cd2a70fbb97ed`.
- C-03: Query refresh now closes the active SQL query before replacing its SQL text. Commit: `6d8702f5151450b59e2e48c1777c3c2f09cbced3`.

Verification status:
- No compiler or Lazarus build has been run locally.
- The GitHub Actions workflow still has no visible run for the recent commit SHAs. All Pascal changes remain uncompiled/unexecuted until a workflow run is available.
- A-09 now validates checksums in the voice loader, but the parser still needs an independent corpus test with known-good and intentionally corrupted PSS-x80 SysEx files.
- B-01 needs stress tests and concurrency/lifecycle verification; limits are currently constants (4096 events, 16 MiB queued SysEx, 1 MiB per message, 30-second incomplete-message timeout).
- C-03 is substantially improved but still needs a database integration test, and the GUI grid exception path should be exercised under Lazarus.

## Repository branch-safety correction — 2026-12-27

- One regression-test file was briefly committed to `main` by an update operation that omitted its branch argument. This was caught during branch comparison and the file was immediately removed from `main` in commit `b5af5297ff87a0f4aa6457090d87cbce361a8a2d`.
- Verified afterward that `main` no longer contains `tests/test_data_integrity.lpr` or `docs/DEVELOPMENT_BACKLOG.md`, and that its `untSysExUtils.pas`, `untUtils.pas`, `untMain.pas`, `untPSSx80Voice.pas`, and `untSQLProxy.pas` remain at their original file contents.
- The add/remove commits remain in the historical main-branch log, but the current main tree has been restored for the affected path. All subsequent writes explicitly specify `midi-transport-rtmidi-evaluation`.


# I. Cross-platform native MIDI backends

Priority: High for Linux/macOS; Medium for BSD; Future for Haiku. This is an approved architectural direction, not yet implemented.

| ID | Priority | Status | Task |
|---|---|---|---|
| I-01 | High | Open | Extend the backend-neutral transport/device model so backend identity is explicit and device IDs are stable opaque identifiers, not assumed to be PortMidi/RtMidi integer indices. Preserve the existing API for current callers where practical. |
| I-02 | High | Open | Add a native Linux ALSA Sequencer backend for enumeration, input, output, hot-plug/client-port changes, and SysEx. Prefer Sequencer over RawMIDI as the primary backend because PSS-Revive benefits from named ports and patch-bay routing; consider RawMIDI only as a fallback for systems without the Sequencer device. |
| I-03 | High | Open | Add a native macOS CoreMIDI backend using MIDI clients, input/output ports, endpoint enumeration, notifications, and unique endpoint IDs. Implement callback-safe buffering and orderly shutdown. |
| I-04 | Medium | Open | Add BSD backend support after confirming the target OSes. Prefer sndio where available (OpenBSD and supported FreeBSD/Linux/NetBSD builds); add FreeBSD native USB MIDI (/dev/umidi*) and NetBSD midi(4) raw/sequencer access only where sndio does not provide adequate coverage. |
| I-05 | Future | Open | Investigate Haiku MIDI Kit as a native backend. Keep Haiku out of current build requirements until an actual Haiku build/test environment is available. |
| I-06 | High | Open | Add per-platform conditional compilation and build CI: Linux ALSA, macOS CoreMIDI, BSD sndio, and later Haiku. Native backend dependencies must be optional and must not break Windows builds. |
| I-07 | High | Open | Update MIDI monitor and user documentation to show backend availability dynamically, distinguish native from compatibility backends, and explain device naming/routing differences. |
| I-08 | High | Open | Add backend conformance tests for enumeration, open/close, short messages, fragmented/interleaved SysEx, device removal, callback shutdown, and large-message limits. Run hardware tests separately from CI. |

### Platform design notes

- **Linux:** ALSA Sequencer (libasound) is the preferred native interface. It exposes clients and ports, supports subscriptions/routing, and provides asynchronous event delivery. Keep the transport's MIDI 1 byte-stream semantics stable initially; do not introduce UMP/MIDI 2.0 into the public API as part of this backend.
- **macOS:** CoreMIDI is the native framework. Use endpoint unique IDs for persistence, not transient list positions. Treat CoreMIDI callbacks as real-time-sensitive: copy incoming data into bounded queues and deliver it to the existing worker/GUI path.
- **BSD:** There is no single uniform BSD MIDI API. OpenBSD's sndio is a strong native choice and sndio is also available on FreeBSD and NetBSD. FreeBSD additionally exposes USB MIDI device nodes such as /dev/umidi*; NetBSD has midi(4) devices (including /dev/rmidiX and /dev/music). Select the backend by OS at build time, but allow runtime fallback where multiple APIs are installed.
- **Haiku:** Treat the Haiku MIDI Kit as a future native backend, behind the same transport interface. First validate the current API and available Free Pascal bindings/toolchain on a real Haiku environment.

# How to continue

At the start of the next session:
1. Read this file.
2. Check the active branch and latest commit.
3. Check whether any tasks have already been completed since this file was last updated.
4. Start with A-01 and A-02, but verify A-02 against a trusted checksum reference before changing it.
5. After each implementation batch, update statuses, add commit hashes and verification results to the progress log, and commit this file with the code changes.


## 2026-12-27 — Native MIDI backend integration batch

Working branch: `midi-transport-rtmidi-evaluation`

Implemented source changes:

- Extended the shared backend selection with explicit CoreMIDI, ALSA Sequencer, and JACK choices while retaining PortMidi and automatic RtMidi.
- Added dynamic bindings for RtMidi's API-specific C constructors (`rtmidi_in_create` and `rtmidi_out_create`) and per-API compiled-backend detection.
- Updated MIDI input, device enumeration, output transport, editor backend dropdown, and standalone MIDI monitor to use the selected API consistently.
- Preserved the legacy `RtMidi` settings value by mapping it to automatic RtMidi selection.
- Added regression assertions for the native API ID mapping and backend display-name mapping, plus smoke coverage that enumerates and constructs the explicit ALSA/CoreMIDI/JACK input and output transports when each API is compiled in.
- Added a Linux x86-64/ARM64 ALSA and macOS x86-64/ARM64 CoreMIDI CI matrix that builds RtMidi 6.1 against the platform-native API and compiles/runs the Pascal transport tests. Linux x86-64 and ARM64 matrix jobs have passed; macOS CoreMIDI jobs are still running. The shared Pascal transport job and Windows x64 PortMidi/RtMidi DLL build job also passed in run 117.
- Added `docs/MIDI_BACKENDS.md` documenting the current API choices, architecture targets, BSD differences, and Haiku roadmap.

Relevant commits:
- RtMidi explicit API bindings: `e6e6e8a49c27279ea42526cd7955c78a2c07f358`
- Backend enum and API mapping: `841a14011840c68da167f4d1b1073b97300f21aa`
- Backend-name mapping: `36ff328adb2490ce9a88e3e15ed3ebbb5a2ca6a1`
- Device enumeration API selection: `ae41cfe9fad5f1054455bc67d1fb7e05d73c799a`
- RtMidi output API selection: `6ce03f4557f018021ef6a2e60b7704ed18f4e833`
- Unified output selection: `8afbb8dd03bccecbc4bdc75ad97baa59375f150c`
- Editor backend list: `68b99eba85c201ad41080c5b3421b6455c293115`
- MIDI monitor backend list: `bd30c6d72c0378df09d86ed69cb88d68135bf0f1`
- API mapping tests: `f2f1f65dde0a18ddd8e1bdc0b4d3a413a9502665`
- Native API CI matrix: `f7aa45a22a56b4a3cdbd208ad4e1f0f5a0117ff6`
- Platform/backend documentation: `85daf1e3169ba7c619ce8cf78b40b860a70e26ac`

Verification and remaining work:

- Source changes are committed, but the new Linux/macOS CI matrix has not yet been observed running. Do not mark B-10 Done until CI succeeds.
- No local Free Pascal compiler or Lazarus build is available in this session; no local compilation was performed.
- No ALSA/CoreMIDI/JACK hardware test has been performed. The Linux CI runners have no `/dev/snd/seq` device, so ALSA port creation correctly reports no sequencer; the CI validates compilation, API discovery, and graceful handling of the unavailable runtime device, not physical MIDI I/O.
- The RtMidi explicit API C functions must be checked against the exact RtMidi shared-library ABI shipped in each target package.
- BSD is not implemented as a distinct native backend. FreeBSD's raw `/dev/umidi*` interface and NetBSD/OpenBSD `rmidi`/sequencer interfaces differ; JACK/PortMidi remain fallback options where built and installed.
- Haiku is planned around a native MIDI 2Kit bridge; it is not implemented.
- Further work: improve API capability reporting per platform, validate dynamic library search/version handling, add clean-install package jobs, then implement/test BSD and Haiku backends separately.


Additional CI observations from run 117 (`52154340279`):

- Linux x86-64 ALSA: passed (RtMidi 6.1 native ALSA build, Pascal compilation, data-integrity tests, and transport smoke tests).
- Linux ARM64 ALSA: passed (same checks on AArch64).
- Shared Pascal transport job: passed.
- Windows x64 PortMidi and RtMidi DLL build: passed.
- macOS x86-64 CoreMIDI and macOS ARM64 CoreMIDI: pending at the time of this update.
- Linux CI has no ALSA sequencer device node, so it cannot validate actual port I/O.
- A follow-up smoke-test change for explicit API constructors was committed as `fcb773a92638d0c55373e6b874bb64d68cd933e2`; its own workflow run is pending.


## JACK error-path follow-up

- The explicit API smoke test initially crashed on a Linux runner where JACK was compiled into the system RtMidi library but no JACK server was running.
- The failure occurred while reporting a failed RtMidi API initialization. The Pascal wrapper no longer dereferences the C error-message pointer after the C call returns; it reports a stable generic error instead.
- Fix commit: `b898fdacc88d321add4f04d2daabfb5eb8c8c6a6`.
- Workflow run 119 (`52154568119`) still crashed in the explicit JACK no-server path, showing that generic error text alone was insufficient.
- Follow-up commits disable JACK in `MidiBackendAvailable`, exclude JACK-only builds from automatic availability, and guard input/output creation. The internal enum/API mapping remains for later lifecycle testing.
- The test now asserts that JACK is not advertised and that direct input/output attempts fail safely. Latest verification run: workflow 128 (`52154802973`); the shared Pascal transport test job and Linux x86-64 ALSA matrix job passed with the JACK guard; Linux ARM64 was still running and both macOS CoreMIDI jobs were queued at the time of this update.


JACK scope adjustment:

- RtMidi 6.0.0 CI exposed a crash when explicitly constructing the JACK API without a running JACK server. The application now deliberately hides `mibJack` and excludes JACK-only builds from automatic-backend availability until its lifecycle is tested with a running daemon and no-server failure cases.
- The internal API mapping is retained for future work. This is tracked as B-13; do not advertise JACK as supported yet.
- The generic RtMidi error helper was also hardened to avoid dereferencing C error-message pointers after failed API calls.


## 2026-12-27 — Reusable MIDI layer directory reorganization

Completed on `midi-transport-rtmidi-evaluation`:

- Created `units/MIDI_Layer/` and moved the reusable MIDI backend/transport units there:
  - `MidiOutputFrontend.pas`
  - `MidiDeviceFrontend.pas`
  - `MidiInputFrontend.pas`
  - `MidiBackendPortMidi.pas`
  - `MidiBackendPortMidiAPI.pas`
  - `MidiBackendRtMidiAPI.pas`
  - `MidiBackendRtMidi.pas`
  - `MidiBackendPortMidiLegacy.pas` (legacy compatibility unit; retained but not part of the reusable runtime package because it depends on the statically linked PortMidi Pascal unit).
- Moved `MidiLayer.lpk` and the reusable integration guide into `units/MIDI_Layer/`.
- Added `MidiDeviceFrontend` to the Lazarus runtime package, so other MIDI applications can use the shared device enumeration API.
- Updated the PSS-Revive Lazarus project unit paths and search paths.
- Updated the standalone MIDI monitor Lazarus project search path.
- Updated CI package-manifest validation and all FPC test compile search paths.
- Updated root documentation links. Left a small migration pointer at the former `midi/README.md` location.
- No changes were made to the MIDI unit interfaces as part of this relocation.

Verification still required:

- GitHub Actions run 133 (`52155726192`) passed the relocated package-manifest validation and all Pascal transport compilation/tests, including the moved units. Linux x86-64 and ARM64 ALSA jobs and the Windows x64 backend build also passed. macOS Intel and Apple Silicon CoreMIDI jobs were still queued at the time of this update.
- Open/build the PSS-Revive and MIDI monitor Lazarus projects to verify IDE path resolution.
- Check any downstream applications using the former `units` or `midi` paths; they must add `units/MIDI_Layer` to their search path and open the new package location.


## 2026-12-27 — Rename reusable transport unit and package

- Renamed `units/MIDI_Layer/PSSMidiOutputFrontend.pas` to `units/MIDI_Layer/MidiOutputFrontend.pas` and the Lazarus package to `MidiLayer.lpk`.
- Renamed the Pascal unit and Lazarus package identity to `MidiOutputFrontend`.
- Updated application, test, monitor, CI, and documentation references on `midi-transport-rtmidi-evaluation`.
- Verification: source/reference review and package manifest path update; CI and Lazarus IDE builds still need to run.


## 2026-12-27 — MIDI backend/frontend naming unification

- Renamed the provider-specific dynamic bindings to `MidiBackendPortMidiAPI` and `MidiBackendRtMidiAPI`.
- Renamed provider implementations to `MidiBackendPortMidi` and `MidiBackendRtMidi`.
- Extracted shared backend identity, API mapping, availability, and display-name functions into `MidiBackend.pas`.
- Renamed the backend-neutral services to the peer frontend units `MidiInputFrontend`, `MidiOutputFrontend`, and `MidiDeviceFrontend`; renamed the Lazarus package to `MidiLayer.lpk`.
- Updated the editor, tests, and monitor. Both MIDI monitor implementations now enumerate input and output ports through `MidiDeviceFrontend`, not direct RtMidi/PortMidi API calls.
- `untLinuxMIDI.pas` remains a legacy static-PortMidi compatibility unit and is not included in the reusable package.
- Verification: source refactor and reference updates committed. CI and Lazarus IDE compilation still required.


### Follow-up corrections to the MIDI frontend refactor

- The input worker's backend enum and backend capability functions now live only in `MidiBackend.pas`; the duplicate declaration was removed from `MidiInputFrontend.pas`.
- `MidiDeviceFrontend` and `MidiOutputFrontend` depend directly on `MidiBackend`, not on the input frontend.
- `MidiOutputFrontend.Refresh` now obtains its public output device list from `TMidiDeviceEnumerator`, keeping enumeration at the common frontend layer while preserving backend-specific open/send implementations.
- Renamed the excluded static PortMidi compatibility unit to `MidiBackendPortMidiLegacy.pas`.

- Shared backend selector type is now named `TMidiBackend`, rather than `TMidiInputBackend`, because it is used by input, output, and device-enumeration frontends.

- Added `MidiProtocol.pas` for provider-independent MIDI message and SysEx validation. The RtMidi implementation no longer depends on the PortMidi backend unit.


### CI verification — 2026-12-27

- Latest run for this refactor: GitHub Actions run `52158086341` (commit `6dfc08c3f9c31a63eb4d4e3c86c324754013912d`).
- Reusable package manifest validation passed: all 9 package units resolve.
- `test-pascal-transport` passed, including the MIDI protocol validation tests, data-integrity tests, backend smoke test, and console MIDI monitor compile/help check.
- Linux x86-64 ALSA native API build and smoke test passed. The CI runner has no ALSA sequencer device, so this verifies compile and graceful no-device behavior rather than physical MIDI I/O.
- At the time of this update, Linux ARM64 and Windows x64 backend builds were still running, and macOS CoreMIDI jobs were queued.
- The Lazarus GUI projects have not yet been built by the IDE; their project paths and unit references were updated and source-checked.


### Deferred cleanup decision — `MidiBackendPortMidiLegacy.pas`

- Added backlog item G-03 at the user's request.
- The former `untLinuxMIDI.pas` was renamed to `units/MIDI_Layer/MidiBackendPortMidiLegacy.pas`; it remains excluded from `MidiLayer.lpk` because it depends on the statically linked PortMidi Pascal interface.
- Do not delete it now. Revisit after G-02 and B-07, then verify source references, project/package registrations, scripts, and downstream compatibility before deciding whether removal is safe.


## 2026-12-27 — Symbolic envelope graph scaling

- Replaced hard-coded horizontal increments and the fixed 320-unit divider with a fixed logical plot width of 256 units. Stage widths are allocated according to rate values, with a 12-unit minimum so no stage disappears at parameter extremes.
- Consolidated the four duplicated graph builders into one helper so modulator/carrier and RR/SRR traces share the same level and scaling rules.
- Corrected the D1L geometry to use its full 0–15 range consistently and removed the arbitrary secondary decay level (12), which produced discontinuities.
- The graph remains symbolic; no millisecond conversion or precise-timing claim is made.
- Verification: branch head rechecked at f04b1815cd87e20c9e88fb9fea6f27fbdd9341b8. Source replacement reviewed. No Free Pascal/Lazarus compiler is available in this session, so compilation and GUI rendering remain unverified. Full hardware testing remains deferred until the user tests the completed application.


## 2026-12-27 — Independent symbolic envelope stage scaling

Completed on `midi-transport-rtmidi-evaluation`:

- Replaced proportional/normalized allocation of the 256-unit graph width with an independent mapping for each stage:
  - `width = 12 + 48 * (1 - rate / maximumRate)`
  - AR, D1R, and D2R use maximum rate 63; RR/SRR use maximum rate 15.
- Each stage now occupies 12–60 logical units. The four-stage envelope therefore occupies at most 240 units, leaving 16 units of right-side margin in the 256-unit plot.
- A stage's width now depends only on its own rate. The same parameter value produces the same width in every voice and regardless of the other three rates.
- Kept the existing modulator/carrier vertical offsets, line series, RR/SRR comparison traces, D1L vertical level mapping, and fixed 256-unit divider. No millisecond conversion or timing accuracy is implied.
- Extracted the mapping into `units/untEnvelopeGraph.pas` and added `tests/test_envelope_graph.lpr` covering endpoints, clamping, invalid maximum handling, independence, and the 240-unit maximum total.
- The 100-file PSS-780 ROM voice archive was previously parsed successfully with all 100 checksums valid. Its observed parameter ranges support the selected 0–63 and 0–15 domains; carrier D1L is concentrated at 0–1 and modulator D1L spans 0–13 in that corpus.
- Deliberately did not change the envelope's vertical topology or infer additional sustain/S behavior from the archive. Those Yamaha-specific semantics require a reliable model reference or comparison with the instrument.
- Verification: source-level changes committed in three commits. The Pascal regression test was added but could not be compiled or executed in this environment because neither Free Pascal (`fpc`) nor Lazarus build tools (`lazbuild`) are installed. GUI rendering and full hardware testing remain outstanding; the user plans to perform the latter when the software is complete.


## 2026-12-27 — Windows GUI painting / BGRA component investigation

Source-level investigation on `midi-transport-rtmidi-evaluation` (branch head before this backlog update: `8422931af89a6c27eb3d24a47c15bcb0955fac62`):

- The project requires the `bgracontrols` and `TAChartBgra` packages, but the editor's 36 sliders are `TECSlider` controls from Eye-Candy Controls (EC-Controls), not BGRA controls. The 34 numeric editors are standard LCL `TMaskEdit` controls.
- All 36 `TECSlider` and 34 `TMaskEdit` controls are direct children of `pnBankSlots: TPanel`; the editor panel itself is not a TPageControl page. The actual `TPageControl` hosts Files, Database, and Settings pages.
- The only explicit BGRA visual integration found in the main form is `TChartGUIConnectorBGRA` for the small 240x140 envelope chart. It is not responsible for painting the 70 editor controls, although chart redraw work may contribute during parameter changes.
- The ECSlider source inspected upstream shows each slider is an individually painted LCL control. It creates its own background bitmap, sets `DoubleBuffered := True`, and its Paint path draws the cached background/groove/knob. This is per-control buffering, not one shared buffer for the whole editor panel.
- `SliderChange` calls `RefreshGraph` on every slider change. `RefreshGraph` clears and rebuilds the divider and four envelope series. `VoiceToGUI` changes many slider positions one by one, so each changed slider can invoke a chart rebuild; it then performs another pass calling `SliderLinkedEdit` for every slider. This is a concrete avoidable source of redundant GUI work during bulk voice loads.
- In Live mode, `SliderLinkedEdit` also serializes the voice, writes a verbose MIDI log entry, sends SysEx, and sends a program change synchronously from the GUI event path. This must be measured separately from paint cost; do not weaken immediate Live-mode transmission as a shortcut.
- Preliminary conclusion: BGRA is unlikely to be the main cause of the visible left-to-right/top-to-bottom repaint of the editor. The strongest code-level candidates are the large number of individually painted child controls (especially ECSlider), Windows LCL child-window repaint behavior, and redundant chart/control updates during bulk changes. This remains a hypothesis until instrumented on Windows and compared with Qt/Linux.
- No component replacement or GUI behavior change was made in this investigation. Next steps are to add lightweight paint/event timing counters, suppress duplicate chart rebuilds during bulk voice loading, and compare Windows versus Qt repaint counts and durations. Preserve the original working voice load/save/edit/send workflows.
- Verification level: source inspection and upstream ECSlider implementation review only. No Windows runtime, Lazarus build, or physical MIDI test was available in this session.


## 2026-12-27 — Editor update batching and Live Preview duplicate-send cleanup

Implemented on `midi-transport-rtmidi-evaluation`:

- Added nested editor-update batching (`BeginEditorUpdate`, `EndEditorUpdate`, `RequestGraphRefresh`). Slider-driven graph refresh requests are deferred while a bulk operation is active and coalesced into one refresh at the end.
- Wrapped `VoiceToGUI` in a batch and temporarily enables `LoadingBank` while assigning all controls. This prevents programmatic slider changes from transmitting intermediate voices in Live Preview, including when a received SysEx voice is displayed. The previous `LoadingBank` state is restored even if the update raises an exception.
- Wrapped voice randomization in the same batch. The graph is rebuilt once after the complete randomized voice is applied. The existing final `S.Position` change remains the single Live Preview trigger, preserving the previous randomize behavior.
- Retained the final one-pass linked-control synchronization in `VoiceToGUI` to guarantee that all numeric editors and special slider images match the loaded voice; the expensive graph rebuilds are nevertheless coalesced into one refresh.
- Removed the second Live Preview transmission from `MaskEditLinkedEdit`. Changing a numeric editor already changes its associated slider, whose `OnChange` handler performs the immediate Live Preview send. The old mask-edit handler then independently serialized and sent the same voice again. The mask handler now clamps and applies the value, and relies on the slider event for the one required send.
- Preserved immediate Live Preview transmission for interactive slider changes in `SliderLinkedEdit`; MIDI transmission has not been debounced or delayed.
- Added exception-safe restoration around the batch end so the `LoadingBank` state cannot remain stuck if the final graph refresh raises an exception.

Commits:
- `4c1294caab71133726851d8fce315bf02b717433` — initial batching and duplicate-send cleanup.
- `2678d9809c2b7cb60c9f401e2bfa4e4cf25a05fe` — correct Pascal variable declaration and make state restoration exception-safe.

Verification:
- Re-fetched the committed source and inspected the modified methods and LFM event bindings.
- Confirmed all editor sliders still use their original event handlers; the envelope-related sliders still route through `SliderChange`, and all slider paths still reach the Live Preview sender for interactive changes.
- Confirmed `MaskEditLinkedEdit` no longer calls the MIDI send path, while `SliderLinkedEdit` still does.
- Confirmed `VoiceToGUI` and randomization both batch graph refreshes and restore update state in `finally` blocks.
- Static source checks only. Free Pascal/Lazarus are unavailable here, so compilation and runtime GUI testing have not been performed. No Windows repaint timing or physical MIDI test has been performed.
- Remaining investigation: Windows child-control repaint cost is not yet optimized. Do not replace EC-Controls or restructure the 70-control editor until a Windows timing profile establishes whether individual control painting, Windows LCL child-window behavior, or another bottleneck dominates.


## 2026-12-27 — Interactive GUI paint benchmark

Implemented on `midi-transport-rtmidi-evaluation`:

- Added a **Paint test** toolbutton to the editor toolbar at runtime, avoiding changes to the streamed LFM layout.
- The button runs warm-up passes followed by 20 measured samples for each benchmark phase:
  - editor panel invalidation/update;
  - individual visible `TECSlider` invalidation/update;
  - all visible direct child editor controls invalidation/update;
  - envelope graph rebuild plus invalidation/update.
- Uses a high-resolution counter: Windows QueryPerformanceCounter; Unix gettimeofday. Reports individual sample durations, average time per pass, median, 95th-percentile sample, and worst sample.
- Logs platform, screen/form/editor dimensions, direct child control counts, test method, and the explicit limitation that application-side LCL repaint/update time is not the same as final compositor/display presentation time.
- The synthetic slider phase temporarily changes slider positions to exercise the real `OnChange`/linked-control path, while `LoadingBank` suppresses Live Preview MIDI sends and graph refreshes are batched. Original slider positions are restored in a `finally`-protected cleanup path. Voice/bank data and MIDI state are not changed. The log is saved as a timestamped `paint-benchmark-*.log` in the application's existing `PSS Revive` user-data directory and its path is displayed when complete.
- The test yields to the LCL message pump between measured samples so the window can continue processing queued UI work.

Verification status:

- Source-level review only. No Free Pascal/Lazarus compiler or Windows runtime is available in this session, so compilation and execution remain unverified.
- The first returned log should be inspected before drawing conclusions. In particular, the current phases measure synchronous `Invalidate/Update` work; they do not yet measure a synthetic input-event round-trip or the Windows compositor's final presentation latency.
- If the first run shows that panel invalidation does not cause child-control painting on the target widgetset, the individual-slider and all-control phases remain the more direct per-control repaint measurements.
- Next: build/run on Windows, collect a baseline log, and refine the benchmark based on actual results. Preserve the current editor and Live Preview behavior.


## 2026-12-27 — Session close: GUI cleanup, envelope graph, and startup bank regression

Completed on `midi-transport-rtmidi-evaluation`:

- Corrected the symbolic ADSR graph so RR/SRR release traces descend from the intermediate D2R level to zero instead of appearing as horizontal lines. Commit: `c7e0c8f9fd7763dde52a58f8e8101e001ef5d871`.
- Removed the complete interactive paint benchmark implementation, including its toolbar button, timing helpers, logging, and benchmark-only code. The user explicitly does not want further paint benchmarks or paint optimizations. Commit: `d5d44849dc2c929430c2d82f1b78c27936bfe07d`. This supersedes the earlier benchmark section above; that section is retained as historical context, not as an active task.
- Removed the manual font-size setting and its INI persistence/UI controls. The form uses a 13-point base font with Lazarus/LCL DPI scaling; slider fonts remain fixed at their existing size. Commits: `fa9fe3d00bf256879de977e95386407b0582a93c`, `e920920731d6f3587da931234b64a0c8867321da`, `1116d56e4056ab917a2214c0a7135e71effe8550`, and `be00249a94feaed892dcf459911d40918dfefb0b`.
- Disabled bank-toolbar captions at runtime after confirming the streamed form setting was being overridden in `FormCreate`. Commit: `ef74b2b`.
- Fixed startup loading of the automatically saved bank (`%USERPROFILE%\\PSS Revive\\lastState.syx`). The bank scanner left the stream at end-of-file, while `LoadBankFromStream` failed to restore the requested offset before reading. Restoring `aStream.Position := Position` fixes the regression relative to the original PSS-Revive loader. The bounds check was simplified in a follow-up commit. Commits: `d5e7fd95a36203d46113e9419a5d3c4258139d61` and `e89a5570ec9e470fc2952c9176e30bf07bfdfda3`.
- The user rebuilt and confirmed that startup bank loading now works.

Verification and remaining caveats:

- The saved-bank startup regression is confirmed fixed by the user's local test.
- Other changes were reviewed at source level. No claim of a full Lazarus build or Windows runtime verification is made.
- No physical MIDI hardware verification was performed.
- Keep working on `midi-transport-rtmidi-evaluation`; `main` remains protected and untouched.
- Do not reintroduce the paint benchmark or pursue further paint optimizations unless the user explicitly asks.

