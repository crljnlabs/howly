# Draft feature request for owly

Copy into a new issue at https://github.com/t4t5/owly/issues after a quick review.

---

**Title:** Show the sender's key fingerprint on receive (for trust-on-first-use)

**Body:**

Thanks a lot for owly — really nice work. 🙏

Small feature idea: for unattended receiving, `owly receive --accept` takes files
from anyone nearby. A wrapper only sees the device name and AWDL address, and
both can be spoofed — so there's no safe way to "trust" a device.

Since AirDrop uses mutual TLS, the sender already presents a certificate. Could
`owly receive` print a stable **fingerprint of the sender's key** per transfer
(or in `--json`)? That would let tools do trust-on-first-use like SSH
`known_hosts`: remember it once, then auto-accept only that device.

Happy to test (Arch, MT7612U). Thanks either way!

---

(Context, not for the issue: a name/address allowlist would be security theater —
the TLS key is the only spoof-proof identity, but owly doesn't expose it yet.)
