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
- **Closed — not a bug** — investigated and disproved; explanation retained.

---

# A. Correctness and data integrity

Priority: Critical / High. Address these before release packaging.

| ID | Priority | Status | Task |
|---|---|---|---|
| A-01 | Critical | Open | Fix hexadecimal SysEx parsing in `untSysExUtils.pas`. The digit table appears to omit zero; invalid input handling also appears able to return success or continue after an error. Replace or consolidate with a tested parser. |
| A-02 | Critical | Needs verification | Audit `TPSSx80VoiceContainer.GetChecksum`: review indicates the result may be 128, although SysEx data bytes must be 7-bit. Confirm the checksum convention against Yamaha/PSS documentation and known-good files, then mask/correct if required. |
| A-03 | High | Open | Fix `SameArrays` in `untUtils.pas`: compare array lengths and every element, including the final element. Add empty, unequal-length, first/middle/final mismatch tests. |
| A-04 | High | Open | Fix random detune sign generation in `untMain.pas`: `trunc(Random)` always yields zero. Use a correct two-state random choice and test both signs. |
| A-05 | High | Needs verification | Audit `Ved2Syx` and `SysExVoiceToStream` bank numbering. Review suggests passing 0 and subtracting 1 may encode bank 7 unexpectedly. Confirm intended 0-based/1-based conventions and add a fixture test. |
| A-06 | High | Needs verification | Inspect the received-voice GUI refresh condition. Review suggests an editor refresh may be gated on receiving voice 5. Confirm intended behavior for all voice slots and fix if necessary. |
| A-07 | High | Open | Harden `Load_VMEM_FromStream` bounds checks. Validate remaining bytes before every read and reject truncated or oversized input cleanly. |
| A-08 | High | Open | Make bank loading transactional at the application level: validate the complete input before modifying live bank state; report errors instead of silently suppressing exceptions; avoid partial updates. |
| A-09 | High | Open | Validate SysEx framing, payload length, 7-bit data constraints, and checksum before accepting voice/bank data. Preserve unknown/reserved VMEM bits when valid. |
| A-10 | Medium | Open | Add bounds validation to all public bank accessors and voice-index operations. |

# B. MIDI transport and monitor reliability

| ID | Priority | Status | Task |
|---|---|---|---|
| B-01 | High | Open | Bound the MIDI input event queue and unfinished SysEx buffer. Add configurable maximum SysEx size, overflow handling/reporting, and protection against endless incomplete SysEx streams. |
| B-02 | High | Open | Validate MIDI status and data-byte ranges in the shared output transport, not only in the monitor. Reject reserved/invalid statuses and malformed message lengths. |
| B-03 | High | Open | Review input reader lifecycle and cleanup under exceptions, device removal, startup timeout, and stop-during-callback conditions. Ensure callbacks cannot access a destroyed reader. |
| B-04 | Medium | Open | Improve MIDI error classification: distinguish open failure, disconnection, read failure, malformed SysEx, and queue overflow. |
| B-05 | Medium | Open | Preserve selected input/output device across refresh using backend identity/name where possible rather than relying only on list indices. |
| B-06 | Medium | Open | Improve MIDI monitor log: millisecond timestamps, clear/save controls, configurable line/byte limit, and safe rendering of large SysEx messages. |
| B-07 | Medium | Open | Migrate PortMidi output in `PSSMidiTransport` away from legacy `untPortMIDI` wrapper to the dynamic PortMidi API, after confirming API parity and device-index mapping. |
| B-08 | Medium | Needs verification | Test and document PortMidi and RtMidi behavior for real-time bytes interleaved with SysEx, running status, one-byte/two-byte messages, and fragmented SysEx. |
| B-09 | Medium | Needs verification | Verify backend DLL loading, error reporting, architecture matching, and the GitHub Actions artifact/storage workflow on clean Win32 and x64 runners. |

# C. Database and resource safety

| ID | Priority | Status | Task |
|---|---|---|---|
| C-01 | High | Open | Parameterize the SQL in `GUIGridRefreshFiltered`; current filter text is concatenated into a LIKE expression and can break on quotes or SQL syntax. |
| C-02 | High | Open | Parameterize the ID in `DeleteVoice`; do not concatenate user/data values into SQL. |
| C-03 | Medium | Open | Add exception-safe transaction handling and `try/finally` cleanup to database methods, including stream allocation in `Commit`. |
| C-04 | Medium | Open | Make `Vacuum` exception-safe: restore the previous connection state in a finally block and remove the busy-wait loop. |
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

# E. File handling and conversion

| ID | Priority | Status | Task |
|---|---|---|---|
| E-01 | High | Open | Make SysEx loading identify individual voices, banks, concatenated messages, malformed messages, and unrelated SysEx robustly. |
| E-02 | High | Open | Validate complete VED/BW input before writing converted output; report precise errors and avoid partial output files. |
| E-03 | Medium | Open | Review filename sanitization, duplicate naming, and extension handling across supported operating systems. |
| E-04 | Medium | Open | Verify bank export message count, ordering, payload lengths, and checksums against known-good Yamaha files. |
| E-05 | Medium | Open | Fix file discovery to use true extension matching and exclude directories; avoid matching names that merely contain strings such as `.syx`. |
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

# G. Dependency cleanup

| ID | Priority | Status | Task |
|---|---|---|---|
| G-01 | High | Blocked | Do not remove `ext_units` yet. `src/prPSS_Revive.lpi` still references `../ext_units/versionsupport.pas` and includes `../ext_units` in the unit search path. First identify/migrate that dependency, update the project, and compile. |
| G-02 | Medium | Open | Audit all remaining legacy MIDI units and project registrations after the output migration; remove only units proven unused. |

---

# H. Existing work already completed

These are recorded as completed based on repository work documented before this review. They should not be reimplemented unless a regression is found.

| ID | Status | Completed work |
|---|---|---|
| H-01 | Done — source change | Added unified MIDI output facade `PSSMidiTransport` for PortMidi/RtMidi. |
| H-02 | Done — source change | Routed editor MIDI output through the unified transport. |
| H-03 | Done — source change | Added dynamic PortMidi API loader, including native error-text resolution. |
| H-04 | Done — source change | Added dynamic RtMidi API loader. |
| H-05 | Done — source change | Added MIDI input worker with PortMidi polling and RtMidi callback handling; GUI delivery uses queued callbacks. |
| H-06 | Done — source change | Added backend-neutral MIDI device enumeration and integrated it into the main form. |
| H-07 | Done — source change | Preserved PortMidi device labels/order compatibility for existing settings. |
| H-08 | Done — source cleanup | Removed obsolete `units/untUnPortMIDI.pas` after confirming no active references. The distinct `units/untPortMIDI.pas` remains in use and must not be confused with the removed unit. |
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

## How to continue

At the start of the next session:
1. Read this file.
2. Check the active branch and latest commit.
3. Check whether any tasks have already been completed since this file was last updated.
4. Start with A-01 and A-02, but verify A-02 against a trusted checksum reference before changing it.
5. After each implementation batch, update statuses, add commit hashes and verification results to the progress log, and commit this file with the code changes.
