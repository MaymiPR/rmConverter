# Security

rmConverter runs as root on a reMarkable tablet and reads documents, PDFs and pages it did not write. A document or
request that makes it write outside its own folder and the tablet's documents, run something an attacker chose,
answer anything but the tablet itself, or crash in a way that loses a document, is a security bug.

Please report one privately with GitHub's **Report a vulnerability** button (Security tab > Advisories), not in a
public issue. Include the version, the tablet model and OS version, and the steps that trigger it. Leave out your own
host names, addresses, device ids, tokens and documents.

Fixes go into `main` and the next release; only the newest release is supported. Releases are published on this
repository's Releases page with a `SHA256SUMS` file; no other download location is the project's.

After a report: an answer within 7 days, and a fix or a plan within 30. A fix is released before its details are
made public; the advisory then names the fixed version and credits the reporter, if they want that. How a fix is
made is in [CONTRIBUTING.md](https://github.com/MaymiPR/rmfakecloud-rs/blob/main/CONTRIBUTING.md#security-fixes).
