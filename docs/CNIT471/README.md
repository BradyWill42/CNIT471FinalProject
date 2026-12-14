# CNIT 471 Debian VM assessment

[Read the styled PDF](CNIT471-Assessment.pdf) · [Edit the Word report](CNIT471-Assessment.docx)
**Private instructor copy · December 2026**

The Debian 13 guest completed provisioning. The final console summary shows both flags with the assigned owners and modes. A follow-up package audit reported no outstanding problems. The available evidence ends at administrative verification. It does not demonstrate a transition from an ordinary account to root.

| Review item | Document | Coverage |
|---|---|---|
| VM settings, IP and screenshots | [Evidence report](report.md) | Guest output transcribed. VMware images pending |
| Build process | [Build guide](build-guide.md) and [baseline script](build.sh) | Fresh Debian baseline only |
| Scenario and CVE age | [Path summary](summary.md) | Proposed CVE, conditional impact |
| Login context, tools and lessons | [Walkthrough](walkthrough.md) | Verification only. Exploitation procedure and evidence absent |
| Technique and evidence | [MITRE ATT&CK map](mitre.md) | Proposed mapping |
| Instructor materials | [Metadata](metadata.md) | Installer inventory and private access record |
| Flag answers | [Local](local.txt) and [root](proof.txt) | Repository copies. Compare with guest before grading |

## Before submission

1. Record the actual VMware name and attach original screenshots in the [evidence report](report.md). Confirm the guest stays on an isolated network.
2. Confirm the account roles and compare both answer files with the guest. Supply lab login details privately. Keep the answer archive separate from the learner image.
3. Confirm the assigned CVE and submission date. The graded attack walkthrough, associated scripts and proof of a privilege transition remain outstanding.

The assignment PDF defines the rubric. The final build screenshot and subsequent terminal transcript supply the observed results. No earlier failed run is counted as the final state.
