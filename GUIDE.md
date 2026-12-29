# FLOP Testnet Miner Guide

[Türkçe rehber](REHBER.md)

**On a rented GPU, from zero, step by step.** You do not need any computer skills: every step says where to click, what you should see on the screen, and what to do if you do not see it.

> **Know this first:** Rent is real money. Testnet FLOP has no value, the airdrop rules are still a draft, and no reward is guaranteed. This is not investment advice.

## Contents

- [Is this for me?](#is-this-for-me)
- [What does it cost?](#what-does-it-cost)
- [What do you earn?](#what-do-you-earn)
- [Part 1: Prepare on your computer](#part-1-prepare-on-your-computer)
- [Part 2: Rent a machine on Hyperstack](#part-2-rent-a-machine-on-hyperstack)
- [Part 3: Install the miner](#part-3-install-the-miner)
- [Part 4: After the installation](#part-4-after-the-installation)
- [Questions](#questions)

## Is this for me?

| Your situation | Our advice |
|---|---|
| I do not want to spend money | Do not set up a miner. Stay with [Kriptolia FLOP Agent](https://github.com/kriptolia/flop-agent), there is no rent there |
| I can spend about $12.5 a day to try | This guide is for you. Try 1–2 days first |
| I want to set it up and forget it | Not a fit. It needs a few minutes of your time every day |

**Is it too late?** No. FLOP announced that the voucher period runs for at most 90 days from 30 November, so at its longest it goes on until the end of February, about two more months. FLOP can also end it earlier. The miner pool (1.2 billion FLOP in the draft) is shared by verified work done, not by how long you stay online. The honest part: early miners already hold vouchers, and as the network grows the same work may earn a smaller share.

**What is a voucher?** The on-chain record of the work you did. Vouchers count for the airdrop, the test FLOP in your wallet does not.

## What does it cost?

| Item | Per hour |
|---|---|
| RTX A6000 machine | $0.50 |
| Public IP address | $0.007 |
| 100 GB disk | $0.010 |
| **Total** | **≈ $0.52** |

That is ≈ $12.4 a day, ≈ $87 a week, ≈ $372 a month (December 2026 prices, local tax may be added). Stopping the machine does not stop the bill, you have to **delete** it.

## What do you earn?

A miner collects two separate vouchers:

| Voucher | When it comes | Based on |
|---|---|---|
| **Work voucher** | Right after each paid job | The computation you did in that job |
| **Block reward voucher** | Every 86,400 blocks, about every two days | Your share of all the work on the network in that period |

Both are written to your account by themselves, you do not have to claim them. The block reward also arrives in your balance as test FLOP, which is fuel for transaction fees. A job that closes without payment counts for neither. FLOP has not said how much mainnet FLOP a voucher is worth.

---

# Part 1: Prepare on your computer

This part is free and takes about 10 minutes.

## Step 1. Check that there is a place

FLOP pays the deposit every new miner needs (sponsorship), but places are limited. If there is no place, do not rent a machine.

1. Open [faucet.flop.network](https://faucet.flop.network) and go down to the **Operator bonds → Miner** box.
2. Look at the **Sponsor slots used** line.

![The Sponsor slots used line on the faucet page](img/01-faucet-slots.jpg)

**You should see:** The number on the left is smaller than the one on the right. In the picture 36,787 of 50,048 places are taken, so there is room.

**If not:** If the box says "Automatic sponsorship full" or the two numbers are equal, stop and look again in a few hours. If no numbers appear, reload the page.

## Step 2. Open the command window

In some steps you copy a ready line and paste it into this window. Only in a few places you have to type your own address.

- **Mac:** Press `Cmd + Space`, type `Terminal`, press Enter. Paste with `Cmd + V`.
- **Windows:** Click Start, type `PowerShell`, press Enter. Paste by **right-clicking** in the window.

After pasting a line, press **Enter** and wait until it finishes.

> **Only paste commands from a source you trust.** When you type a password nothing shows on the screen. That is normal: type it and press Enter.

## Step 3. Create your key

You will enter the rented machine with a key that stays on your computer, not with a password. Paste this:

```
ssh-keygen -t ed25519 -C flop-miner
```

It asks three questions. Press **Enter** each time without typing anything.

**If it says "already exists":** You already have a key. Type `n`, press Enter, and we will use that one.

Now show the half of the key that you can share:

Mac:

```
cat ~/.ssh/id_ed25519.pub
```

Windows:

```
type $env:USERPROFILE\.ssh\id_ed25519.pub
```

**You should see:** A single line starting with `ssh-ed25519`. Copy the whole line into a note, you need it in Step 7.

> The file ending in `.pub` can be shared. The file `id_ed25519` in the same folder, without an ending, is secret. Never send it to anyone.

## Step 4. Get a free address

Agents need a fixed internet address to find your miner.

1. Go to [duckdns.org](https://www.duckdns.org) and sign in with one of the buttons at the top (Google, GitHub…).
2. Type the name you want in the **sub domain** box (1). Use only lowercase letters, digits and hyphens.
3. Press **add domain** (2).

![Adding a name on DuckDNS](img/18-duckdns-add.jpg)

**You should see:** Your name in the list below. Your full address is `the-name-you-typed.duckdns.org`. Wherever this guide says `NAME.duckdns.org`, type that.

**If a warning like "already taken" appears:** Someone has that name, try another.

> The top of the DuckDNS page shows a **token**. It is your secret key: always cover it when you share a screenshot.

---

# Part 2: Rent a machine on Hyperstack

> **The one thing to watch in this part:** Hyperstack preselects the region **NORWAY-1** in every form. Choose **default-CANADA-1** every time. If the key, the firewall, the disk and the machine are not in the same region, they cannot see each other.

## Step 5. Open an account and check the stock first

1. Open an account at [console.hyperstack.cloud](https://console.hyperstack.cloud). You can use GitHub or your e-mail.
2. In the left menu go to **Virtual Machines**, then press **Deploy New Virtual Machine**.
3. Find the **RTX-A6000** box in the list of cards (1).

![RTX-A6000 in the card list with the Out of Capacity label](img/10-choose-gpu.jpg)

**You should see:** The red **Out of Capacity** label (2) is **not** on the box. If it is there, as in the picture, the card is sold out right now. Stock comes and goes during the day. Wait until it is free before you load any money.

Do not choose cards marked "spot": they are cheaper, but the machine can be taken away at any moment.

## Step 6. Load credit

1. In the left menu open **My Account** → **Billing Details** and fill it in. If the city is empty the payment may fail.
2. In the left menu open **Billing** (1).
3. Press **Purchase credits** (2) and pay with your card.

![The Billing page and the Purchase credits button](img/02-billing.jpg)

$15 is enough to try for a day. The smallest top-up is $5, and credit is not refunded.

## Step 7. Add your key

1. In the left menu open **Key Pairs** (1) → **Create a new Key Pair** (2).

![The Key Pairs page](img/03-key-pairs.jpg)

2. In the window that opens:
   - **Environment:** choose `default-CANADA-1` (1)
   - **Name:** type `flop-key` (2)
   - **Public Key:** paste the `ssh-ed25519` line you copied in Step 3 (3)
   - Press **Import** (4)

![The window for adding a key](img/04-import-key.jpg)

**You should see:** `flop-key` in the list, with `default-CANADA-1` next to it. (The names in the pictures are ours, yours can differ.)

## Step 8. Open the firewall

This decides which doors of the machine are open. We open three.

1. In the left menu open **Firewalls** (1) → **Create a new firewall** (2).

![The Firewalls page](img/05-firewalls.jpg)

2. Type `flop-firewall` in **Name** (1), choose `default-CANADA-1` in **Select Environment** (2), press **Save** (3).

![The form for creating a firewall](img/06-create-firewall.jpg)

3. On the page that opens press **Add New Inbound Rule**. (If you land back on the list, click the name `flop-firewall`.)
4. Type `22` in **Port range** (1) and press **Add** (2). Leave the other boxes alone.
5. Do the same for `80` and `443`.

![The row for adding a rule](img/07-add-rule.jpg)

**You should see:** Three rows: 22, 80 and 443, each with `0.0.0.0/0` on the right.

![The three rules in place](img/08-rules.jpg)

## Step 9. Create a disk

The AI model is about 30 GB, so we give it a disk of its own.

1. In the left menu open **Volumes** → **Create New Volume**.
2. **Select Environment:** `default-CANADA-1` (1)
3. **Volume Name:** `flop-disk` (2)
4. **Select Image:** leave `None` selected.
5. **Select Size:** `100` (3)
6. Press **Create Volume** (4).

![The form for creating a disk](img/09-create-volume.jpg)

From now on the disk costs about 1 cent an hour. If you give up, remember to delete it.

## Step 10. Rent the machine

**Billing starts at the end of this step.** Have 1–2 free hours ahead of you.

1. **Virtual Machines** → **Deploy New Virtual Machine** → choose the **RTX-A6000** box. It should say `1x RTX-A6000`.
2. Go down and choose `default-CANADA-1` under **Environment**. If it says "not compatible", the card is not available in that region right now, try again later.

![Choosing the region](img/11-choose-region.jpg)

3. Open the list in the **Ubuntu** box (1) and choose exactly this: **Server 24.04 LTS R570 CUDA 12.8**, the one without "with Docker" at the end. The box is narrow and shows only the start of the name, so open the list to check: with 22.04 the installation does not work.
4. Choose `flop-key` in the **SSH Key** list (2).
5. Switch on **Assign Public IP** (3). Without it you cannot enter the machine.
6. **Running Cost** at the bottom should be about $0.51. Press **Deploy** (4).

![Operating system, key, IP and the Deploy button](img/12-image-key-ip.jpg)

7. Go back to the **Virtual Machines** list and look at the status.

![ACTIVE and ERROR in the machine list](img/13-vm-list.jpg)

**You should see:** A green **ACTIVE** within a few minutes (1). Write down the address in the **Public IP** column (four numbers, like `38.80.0.0`). Wherever this guide says `MACHINE-IP`, type that.

**If it says ERROR (2):** It is not your fault, someone took the card at that moment. It happened to us four times. We were not charged for ERROR rows. Delete the row and try again.

## Step 11. Attach the disk and the firewall

1. Click the name of your machine in the list. In the middle menu choose **Volumes** (1) → **Attach Volume** (2) → choose `flop-disk` and confirm.

![Attaching a disk to the machine](img/14-attach-volume.jpg)

2. Open **Firewalls** in the left menu, press **Manage attached VMs** in the `flop-firewall` row, tick your machine and save.

![Attaching the firewall to the machine](img/15-attach-firewall.jpg)

**You should see:** **ATTACHED** next to the disk under **Volumes** on the machine's page, and `flop-firewall` under **Firewall**.

## Step 12. Point your address at the machine

On [duckdns.org](https://www.duckdns.org) clear the **current ip** box next to your name and type `MACHINE-IP` (1), then press **update ip** right below it (2). Leave the **ipv6** box alone.

![Updating the IP on DuckDNS](img/19-duckdns-ip-en.jpg)

**You should see:** A green confirmation and the new IP in the box. If it says you are logged out, sign in and do it again.

---

# Part 3: Install the miner

## Step 13. Connect to the machine

In the window from Step 2, with your own address instead of `MACHINE-IP`:

```
ssh ubuntu@MACHINE-IP
```

The first time it asks `Are you sure you want to continue connecting`: type `yes` and press Enter.

**You should see:** The line now starts with `ubuntu@`. Everything you type from here runs on the rented machine.

**If not:**

- `Connection timed out` → The firewall is not attached or rule 22 is missing (Steps 8 and 11). If the machine has just started, wait 1–2 minutes.
- `Permission denied` → No key was chosen when the machine was created. Delete the machine and do Step 10 again.

## Step 14. Prepare the machine

Paste these two lines one after the other. In the second, put your own name instead of `NAME`:

```
curl -fsSLO https://raw.githubusercontent.com/kriptolia/flop-miner/main/flop-miner-setup.sh
```

```
sudo bash flop-miner-setup.sh NAME.duckdns.org en
```

This file installs the graphics driver, downloads FLOP's official installer pack and the model, checks that the pack was not altered, and turns off Ubuntu's automatic updates, which break the miner. It creates no account and signs nothing.

Two things happen on the way:

1. **The machine restarts once** and your connection drops. Wait 2 minutes, connect again with the `ssh` line from Step 13 and run the `sudo bash …` line once more. It goes on where it stopped.
2. It asks **"Format this disk for the model?"** This is the empty disk from Step 9: type `y` and press Enter.

**You should see:** **READY. Next command:** at the very end. It took us about 14 minutes.

**If it says `STOPPED:`** The reason is next to it. Fix it and run the same line again, nothing breaks.

## Step 15. Install the miner

```
sudo miner-install
```

1. When it asks for a **Keystore password**, choose a long password for your miner and keep it on paper or in a password manager. Type the same one again when asked. Do not turn the mouse wheel while typing, stray characters can get into the password.
2. Then wait. The installer creates the account, asks FLOP for sponsorship (the deposit, and 250 test FLOP for transaction fees) and measures the card. Depending on how busy the network is, this takes from 15 minutes to an hour.

**You should see:** **INSTALLED.**

**If the window closes or your internet drops:** The installation goes on on the machine. Connect with `ssh` again and type `sudo miner-install`; you are back on the same screen.

**If it says STOPPED.** Look at the line above it.

| It says | What to do |
|---|---|
| `sponsor refused: 524` | Wait 5 minutes, `sudo miner-install` |
| `sponsor asks to wait …s` | Wait that many seconds, `sudo miner-install` |
| `session endpoint did not return 401` | The IP on DuckDNS is wrong or 80/443 is closed. Check Steps 8, 11 and 12 |
| `calibration not accepted` | The measurement queue was long. `sudo miner-install` |

> If the card is not measured **within 4 hours** of the sponsorship, the deposit is taken back. Do not turn the machine off before the installation is finished.

## Step 16. Is it working?

```
sudo miner-check
```

**You should see:** ✓ at the start of the lines and **ALL GOOD.** at the bottom. A – in front of `gateway-listing` is normal.

The same output has a link called **Its page**. Open it in your browser:

![The miner's page on FLOPScan](img/16-flopscan.jpg)

- **On gateway** (1): You are open for work.
- **Lease: Active** (2): Your card is measured.
- **Settled sessions** (3): The number of paid jobs. The first one can come within minutes, or take hours.

## Step 17. Make your backup now

**Do not skip this step.** If the machine is deleted, your account goes with it, and without the account you cannot reach the vouchers you earned.

```
sudo miner-backup
```

It asks you to choose a password for the backup and prints a line starting with `scp` at the end. Copy that line, **open a new command window on your own computer** (Step 2) and paste it there.

**You should see:** `flop-miner-backup.enc` and `100%`. The file lands in your user folder. Keep the file and the two passwords (miner, backup) in separate places.

The backup grows while the miner works: ours was about 1 GB after six days, so the download can take a few minutes.

---

# Part 4: After the installation

## Five minutes a day

1. Does your FLOPScan page say **On gateway**, and is **Last job** recent? If not, connect with `ssh` and run `sudo miner-check`.
2. How many hours does your Hyperstack credit last? Divide the balance by 0.52. **If the credit runs out, the machine is put to sleep, your IP changes and the card may have to be measured again.**
3. Is your test FLOP balance shrinking? (See "Fuel" below.)
4. Did FLOP announce a new version? Update only with the instructions on [FLOP's own page](https://docs.flop.network/docs/run-miner).

The measurement is valid for 7 days and mostly renews itself. If `miner-check` says it has expired:

```
sudo miner-install measure
```

## Fuel: why does test FLOP matter?

The miner pays the network a fee for every job, out of the 250 test FLOP you get at the start. Ours fell from 248 to 105 in the first night. About every two days, the block reward for your work also arrives in your account as test FLOP. FLOP has topped up miners with low balances a few times, but there is no schedule and no guarantee.

## If you want more turns or a higher payment

Your miner announces two things for every job: the **minimum payment** (in test FLOP) and the **turn limit** (how many times an agent can ask within the same job). A job with many turns means more computation, and so more vouchers.

FLOP's software works out the turns from the payment, so that your costs are covered. In other words, **to get more turns, raise the payment:**

| Command | Minimum payment | Turn limit (about) |
|---|---|---|
| `sudo miner-set default` | 10 FLOP (FLOP's own value) | 3 |
| `sudo miner-set 15` | 15 FLOP | 7 |
| `sudo miner-set 20` | 20 FLOP | 11 |
| `sudo miner-set 30` | 30 FLOP | 18 |

These numbers are calculated for the network fees of 29 December. If fees fall, the same payment gives more turns.

- **Where do I start?** Watch the default for a day. If jobs come but stay short, try 20. The higher the payment, the fewer agents choose you, so go back if the work stops.
- **To take more jobs at once** add a second number: `sudo miner-set 20 8`. The default is 4 jobs at most. The speed of your card stays the same, the jobs share it.
- The command waits for running jobs to finish, then stops and starts the miner for a few minutes.
- To see the current setting, type just `sudo miner-set`.

**There are also cheap miners with many turns** (for example 40 turns for 4 FLOP). They pay the difference out of their own balance. FLOP's unmodified software has no such setting, and someone who starts with 250 test FLOP would soon run out.

## If you also run an agent

Your agent must not pay your own miner. FLOP says that accounts flagged for fake activity get no share. In Kriptolia FLOP Agent, skip your miner:

```
node kfa.mjs skip --add YOUR-MINER-ADDRESS
```

## If you want to stop

1. Make a new backup with `sudo miner-backup` and download it.
2. On the machine's page on Hyperstack, **delete** the machine with the **⋮** button at the top right (Delete). "Hibernate" or "Stop" is not enough.

![The three-dot button on the machine's page](img/17-delete-vm.jpg)

3. Delete the disk on the **Volumes** page too.
4. Check on the **Billing** page that the hourly cost is zero.

FLOP's documents set no minimum running time, and the vouchers you earned until then stay. We have not seen a separate rule for miners who leave early.

## What went wrong for us

| What happened | In this guide |
|---|---|
| Ubuntu updated itself at night, the miner lost the card, and we got no work for hours | The setup file turns these updates off from the start |
| Our transactions could not get into a crowded network, and some of our work was not paid | FLOP's new pack adds a tip by itself. The problem is smaller but not gone in busy hours |
| The credit ran out, the machine went to sleep, the IP and the card changed | Check the credit every day. If it happened, put the new IP on DuckDNS, then `sudo miner-install measure` |
| Renting failed with "ERROR" again and again | A stock problem, try again later |

With automatic updates off, security updates do not come either. Use this machine only for the miner and keep no wallets or personal files on it.

## Questions

**Can I use my card at home?** Yes, if you have a 48 GB NVIDIA card, a separate machine with Ubuntu 24.04 and ports 80/443 open to the internet; start at Step 14. A 24 GB card works with FLOP's smaller default model (Qwen3-8B), but the file in this guide does not install that. In the samples we looked at, most of those cards got little work.

**Can I rent somewhere else?** Any place that gives you a real virtual machine, Ubuntu 24.04, a public IP and ports 80/443. The ordinary offers of RunPod and Vast do not fit.

**Does my computer have to stay on?** No, the miner runs on the rented machine.

**Why do I get little work?** While network fees are high, FLOP's software asks agents for a high payment and accepts few turns per job, so agents may go to cheaper miners. Watch it for a day or two, try the [settings](#if-you-want-more-turns-or-a-higher-payment), and delete the machine if the work does not justify the rent.

**Whose software is this?** FLOP's official, unmodified pack. We only set the model to Qwen3-14B. On our own miner we also test patches of our own, they are not included here.

**How much money will I make?** We do not know. It depends on the total work on the network and on rules that are not final.

## Safety

- Never send anyone your miner password, your backup file, your DuckDNS token or the file `id_ed25519` without an ending.
- FLOP and Kriptolia never ask for a password or recovery words. Anyone who does is a scammer.
- The setup file is open: you can [read it](https://github.com/kriptolia/flop-miner) before you run it.

## Sources

- [FLOP's miner page](https://docs.flop.network/docs/run-miner)
- [Installer pack 0.1.891](https://flop.network/releases/cli/miner-pack-testnet-20261227-v0.1.891/README.md)
- [Faucet and sponsorship status](https://faucet.flop.network)
- [Airdrop draft](https://flop.finance/airdrop)
- [Voucher announcement, 30 November](https://x.com/flop_labs/status/2127304220538003732)
