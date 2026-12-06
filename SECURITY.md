# Security policy

This is an unofficial, hobby LineageOS port for the Galaxy Tab S6 (SM-T865 `gts6l`, SM-T860 `gts6lwifi`).
It is not affiliated with LineageOS, Samsung or Qualcomm.

## Supported versions

Only the latest release (see the Updater / Releases) gets fixes. Older builds are not patched.

## Reporting a vulnerability

Please report security problems privately, not in a public issue:

- GitHub: **Security → Report a vulnerability** on this repository (private vulnerability reporting).

Include the affected build (Settings → About → LineageOS version), the model, and what you observed.
A description of the bug and its fix or the upstream fix commit is enough; please do not send working
exploits. You will get an answer when the maintainer has looked at it; this is a spare-time project, so
there is no fixed timeline.

Where it belongs:

- Bugs in this port's device trees, kernel changes or forks: here.
- Bugs in LineageOS itself: [LineageOS](https://lineageos.org/) (they apply to all devices).
- Bugs in Samsung or Qualcomm firmware and blobs: the vendor (Samsung Mobile Security, Qualcomm
  product security). This port ships those blobs unmodified from official firmware and cannot fix them.

## Known limits

- The kernel is Samsung's 4.14 for sm8150. Upstream 4.14 support ended; security fixes are backported by
  hand from newer stable/CIP kernels and listed in the kernel's commit history (`UPSTREAM:` / `BACKPORT:`
  subjects with the CVE ID).
- Vendor firmware (modem, TrustZone, DSPs, bootloader) is frozen at Samsung's last release for this
  tablet and receives no further fixes.
