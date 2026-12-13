# PacketLens roadmap

PacketLens is a packet analyzer in modern C++. The goal for 1.0 is a small, reliable tool
that understands mobile network traffic (GTP-U) and produces reports for people and scripts.

Times assume 5–7 hours a week. They are estimates, not deadlines.

| Milestone | Weeks | Result |
| --- | --- | --- |
| [0.2 Solid base](#02-solid-base) | 1–2 | Known bugs fixed, main loop tested |
| [0.3 Honest decoder](#03-honest-decoder) | 3–4 | Shortened captures decode correctly |
| [0.4 Reports](#04-reports) | 5–6 | `--summary` and `--json`, also after Ctrl+C |
| [0.5 GTP-U](#05-gtp-u) | 7–9 | User traffic visible inside mobile tunnels |
| [0.6 Parallel files](#06-parallel-files) | 10–12 | `--jobs 4` with measured results |
| [1.0 Release](#10-release) | 13 | Stable, documented version |

Each milestone ends with a working release.

## 0.2 Solid base

**Goal:** fix the known bugs and make the main loop testable.

- [ ] Add a CLI test: run `--read tests/fixtures/sample_udp.pcap`, check the output and exit code.
- [ ] Create a `packetlens_core` library in CMake, used by both the app and the tests.
- [ ] Move the main loop into `process(PacketSource&, std::ostream&, std::size_t limit)`.
- [ ] Test the loop with a fake source: no frames, a limit, end of file, an exception.
- [ ] Return an error when writing output fails (try `> /dev/full`).
- [ ] Create the raw socket with protocol 0, so nothing arrives from other interfaces before `bind`.
- [ ] Use the TCP constant, not the IPv4 one, in the TCP header length check.

**Done when** three frames with limit 2 cause exactly two reads, and the sample output is unchanged.

## 0.3 Honest decoder

**Goal:** decode as much as the captured bytes allow, and say why decoding stopped.

- [ ] Replace the separate TCP and UDP optionals with one `std::variant`.
- [ ] Add the original packet length to `RawFrame`. `PcapSource` already reads it, then drops it.
- [ ] Report why decoding stopped: complete, truncated, malformed, unsupported or later fragment.
- [ ] Decode the available headers when a capture was shortened, e.g. by `tcpdump -s 96`.
- [ ] In a separate commit, switch to C++20 and replace pointer + size with `std::span`.
      Update the README requirements.

**Done when** a shortened TCP packet shows its addresses and ports, and one result
cannot hold both TCP and UDP.

## 0.4 Reports

**Goal:** summarize a capture for people (text) and scripts (JSON).

- [ ] Add a `Statistics` class: packets, bytes, protocols and decode results.
- [ ] Add `--summary` as text, with the top 10 flows by bytes.
- [ ] Add `--summary --json` with a `schema_version` field. Errors go to `stderr`.
- [ ] Stop cleanly on Ctrl+C and print the summary. Use `poll` with a timeout,
      so a quiet interface cannot block the exit.

**Done when** text and JSON show the same numbers, and Ctrl+C on an idle interface
prints a report within a second.

Other programs will depend on the JSON report, so document its fields in the README.

## 0.5 GTP-U

**Goal:** show user traffic carried inside GTP-U tunnels.

GTP-U carries a phone's IP traffic through the mobile network, so each packet has
another IP packet inside it.

- [ ] Decode VLAN tags.
- [ ] Decode the fixed IPv6 header, and TCP/UDP directly after it.
- [ ] Decode GTP-U on UDP port 2152: message type, tunnel ID (TEID), optional fields
      and extension headers.
- [ ] Decode the inner IP packet with the same code as the outer one. Limit the nesting depth.
- [ ] Add packets and bytes per TEID to the report.
- [ ] Fuzz the decoder and the PCAP reader with libFuzzer (needs Clang).

**Done when** one line shows the outer addresses, the TEID and the inner addresses,
and ten minutes of fuzzing finds no crash.

Use synthetic or public captures only. Never use captures from work.

## 0.6 Parallel files

**Goal:** analyze many capture files faster by using several CPU cores.

```sh
packetlens --summary --jobs 4 a.pcap b.pcap c.pcap
```

- [ ] Analyze several files one after another. One broken file must not stop the rest.
- [ ] Add a thread pool with a job queue, using `std::jthread`. Each worker owns its source and statistics.
- [ ] Stop all workers cleanly on Ctrl+C, using `std::stop_token`.
- [ ] Add a ThreadSanitizer job to CI, separate from AddressSanitizer.
- [ ] Measure 1, 2 and 4 workers in a Release build. Use files with millions of packets,
      because small ones finish too quickly to compare.

**Done when** reports are identical for any number of workers, ThreadSanitizer is clean,
and the README has the measurements.

## 1.0 Release

**Goal:** publish a stable, documented version.

- [ ] Build with GCC and Clang in CI.
- [ ] Update the README: a GTP-U example, the JSON fields and the limitations.
- [ ] Tag 1.0 and publish a GitHub release.

**Done when** CI passes with both compilers and the 1.0 release is public.

## Ideas for later

Choose after 1.0:

- SCTP decoding, then NGAP or Diameter
- Comparing two reports
- Live capture from several interfaces
- PCAPNG input

## Not planned

- **Interactive console:** `--jobs`, `--json` and Ctrl+C cover the same needs and work in scripts.
- **Replacing Wireshark:** a few protocols done well are enough.
