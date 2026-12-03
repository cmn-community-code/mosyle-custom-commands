---
name: overview
description:
  Explains what this repository is and how the IT admin sets up any of its scripts as a Mosyle
  Custom Command, step by step in the Mosyle console.
metadata:
  provenance: agent
  reviewers: []
  state: draft
---

# CMN Installer

CMN uses Mosyle to manage and distribute applications. In some cases, such as installing dev
dependencies or custom made plugins, Mosyle offers Custom Commands which is the ability to run shell
scripts on end user devices to do the installation. This repo contains those shell scripts and
descriptions for when they should be used.

Each chapter covers one script with a table of five rows:

| Row        | Tells you                                                            |
| ---------- | -------------------------------------------------------------------- |
| **Script** | The file to paste into Mosyle and the name to give the profile       |
| **What**   | What the script changes on the Mac, and where it writes its log     |
| **Who**    | The device group to assign it to, and which colleagues are in it    |
| **When**   | The Mosyle execution settings                                        |
| **Why**    | Why this runs through Mosyle instead of the colleague doing it       |

## Setting up a script in Mosyle

The steps are the same for every script. Fill them in from the chapter's table.

### 1. Create the device group

Create the device group from the **Who** row, unless it already exists, and add the listed Macs.
Assigning a command to a group instead of to single Macs means a new colleague only has to be added
to the group.

### 2. Create the Custom Command

Go to **Management > Custom Commands > Add new profile**. If Custom Commands is missing from the
menu, add it first with **+ Activate New Profile Type**.

- **Name**: the profile name from the **Script** row.
- **Code** tab: open the script from the **Script** row, copy the whole file and paste it in. Leave
  **Enable Variables for this profile** off.
- **Execution Settings** tab: the settings from the **When** row.
- **Assignment**: the device group from the **Who** row.

Save the profile.

### 3. Check the result

Open the profile and click **View Results**. For each Mac, the script's output starts with a short
summary line:

- A line starting with `ok:` means it worked, or that there was nothing to do. Mosyle shows
  **Success**.
- A line starting with `skip:` means the Mac wasn't ready, for example because nobody was signed in.
  Mosyle shows **Success**, and the next run tries again.
- A line starting with `fail:` says what went wrong. Below it follows the full log file from the
  **What** row, so the details are right there in Mosyle. Mosyle shows **Failed**.
- A Mac that hasn't run the script yet, for example because nobody signed in since you saved the
  profile, shows **Pending**.

After a failure, it's fine to run the command again on that one Mac from Mosyle: every script checks
what's already there before it does anything. If it keeps failing, or the line says to contact Max,
copy the output from View Results and send it to Max.
