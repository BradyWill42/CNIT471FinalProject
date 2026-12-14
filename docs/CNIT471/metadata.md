# Private instructor metadata

## Account record

| Account | Purpose | Credential delivery |
|---|---|---|
| rasberrypi | Intended ordinary console user | [provide lab-only credential through the course’s private channel] |
| root | Administrative build and reference checks | [provide separate lab-only credential privately] |

The transcript shows a password prompt without its contents. Account privileges beyond the recorded file ownership remain unverified. Do not commit passwords or the answer archive to a shared repository.

## Source and installer inventory

| Item | Record |
|---|---|
| Guest | Debian GNU/Linux 13 trixie, amd64 |
| VMware product and version | [record from host] |
| Installer ISO and verified digest | [record from installation media] |
| Snapshot and export name | [record actual identifiers] |
| Observed project directory | /root/CNIT471FinalProject |
| Reviewed repository build.sh Git blob | c7b280873fe295fb8c7fe9e4f4980c55bf5f1055 |
| Archive build.sh | Separate supported-package baseline. Bash syntax checked only |
| Uploaded installer filename | sudo-ldap_1.9.17-1_deb12_amd64.deb |
| Uploaded installer SHA-256 | `ec093e8589c6b98b52cfb4e5ed45cd61524d91cfbc28c5eff75d57905fa5b273` |

The digest identifies the separately supplied binary. It cannot establish which file was installed in the guest. The binary, VM image and OS installation media are outside this documentation archive.

## Flag records

The local.txt and proof.txt copies came from the project repository. Both contain distinct 32-character lowercase hexadecimal values. The archive checksums cover those exact copies. Verify them against the guest using the walkthrough. If learners have access to repository history, treat the recorded answers as disclosed and arrange replacement before assessment.

## Source reconciliation

The repository README describes a hostname change and SSH activation. The reviewed script reports the existing hostname and makes SSH optional. The final console shows rasberrypi. There is no evidence that SSH was enabled. The VMware display name remains a separate field.
