---
name: nix-installer
description:
  Who, what, when and why for the Mosyle Custom Command that installs Nix on the Macs of colleagues
  who write software (currently Suna and Danny).
metadata:
  provenance: agent
  reviewers: []
  state: draft
---

# Nix Installer

|            |                                                                                                                                                                                                                                                                                                               |
| ---------- | ------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------- |
| **Script** | [cc_nix_install.sh](./cc_nix_install.sh), Mosyle profile name `CMN - Install Nix`                                                                                                                                                                                                                             |
| **What**   | Installs Nix, the tool that downloads all other software a CMN code project needs, plus devenv and git for every user on the Mac. The colleague notices nothing during the install; afterwards Finder shows an extra disk called **Nix Store**, which is expected. Log on the Mac: `/Library/Logs/cmn-nix-install.log`.                                    |
| **Who**    | Device group **CMN Vibecoders**: the Macs of Suna and Danny. Add the Mac of anyone else who starts working on code with Claude.                                                                                                                                                                              |
| **When**   | Execute command: **Only based on schedule or events**. Event: **Every user sign-in**. Schedule: **Only once (Event Required)**. The install takes a few minutes and needs internet, so it runs right after sign-in, when the Mac is awake and online. Once Nix is there it stays, so one run is enough.      |
| **Why**    | Nix needs administrator rights, which the colleague doesn't have. Once it's there, Claude sets up the rest of the computer for software development without administrator rights, following the [software development bootstrap](https://github.com/cmn-community-code/weetwinkel/blob/main/docs/01_software_development/software_development_bootstrap.md). |
