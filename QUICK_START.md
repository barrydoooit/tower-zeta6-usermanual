# Tower Zeta6 Quick Start Guide

Use this guide after the administrator has shared the `z6-login` Tailscale
machine with you. The [complete PDF manual](manual/Tower-Zeta6-User-Manual.pdf)
explains policies and alternatives; the linked runbooks provide copyable files.

## 1. Apply and activate

1. Follow [Runbook 01: apply for an account](runbook/01-account-application/README.md).
2. Follow [Runbook 02: activate the Portal account](runbook/02-portal-activation/README.md).
3. Wait until the Portal reports **Provisioned**.

## 2. Register a key and connect

Follow [Runbook 03: SSH key and access](runbook/03-ssh-key-and-access/README.md).
Create a dedicated Ed25519 key, add only its `.pub` content to the Portal and
connect with:

```bash
ssh z6
```

You should land on `z6-login`. It intentionally has no GPU.

## 3. Prepare storage and Python

1. Locate your project directory using
   [Runbook 04](runbook/04-storage-and-transfer/README.md).
2. Create a virtual environment using
   [Runbook 05](runbook/05-python-environment/README.md).

Keep environments and code in your home directory. Keep datasets, checkpoints
and large outputs in your project directory.

## 4. Verify Slurm, then run on a GPU

Z6 splits its two 96 GB RTX PRO 6000 Blackwell GPUs by default into **four
isolated `48 GB` hardware slices** (`g48` default partition; `gpu` remains a
compatible alias), and dynamically merges a card to **full `96 GB`** (`g96`
partition) without rebooting when requested. Every partition enforces a **3-day
(`3-00:00:00` / 72-hour)** maximum job wall time.

Run the short allocation in [Runbook 06](runbook/06-interactive-allocation/README.md),
then clone these public examples and submit the
[single-GPU template](runbook/07-single-gpu-job/single-gpu.sbatch) (`1 x 48 GB`
slice by default):

```bash
git clone https://github.com/barrydoooit/tower-zeta6-usermanual.git ~/tower-zeta6-usermanual
cd ~/tower-zeta6-usermanual
mkdir -p jobs logs
cp runbook/07-single-gpu-job/single-gpu.sbatch jobs/
cp runbook/07-single-gpu-job/gpu-smoke.py .
sbatch jobs/single-gpu.sbatch
```

When a single-GPU model genuinely requires more than `48 GB` VRAM (up to
`96 GB`), submit to `g96` instead:

```bash
sbatch --partition=g96 jobs/single-gpu.sbatch
```

Note that `g48` (and `gpu`) allocates **1 isolated `48 GB` slice per job**
(`--gpus=2` on `g48` or `gpu` is rejected). For `2 x 96 GB` distributed
PyTorch across both physical GPUs, use
[Runbook 08 and its two-GPU `g96` template](runbook/08-two-gpu-job/README.md)
only if the Portal shows a maximum concurrent GPU allocation of two. New
accounts normally receive one.

## 5. Watch or cancel the job

Follow [Runbook 10](runbook/10-monitor-and-troubleshoot/README.md):

```bash
squeue -u "$USER"
gpustat
gpustat -i 2
tail -f logs/JOB_NAME-JOB_ID.out
scancel JOB_ID
```

`gpustat` on `z6-login` (and **GPU status** at `/status/` in the Portal) shows
live utilization, VRAM, power and temperature for GPUs on which your own Slurm
job is currently `RUNNING`.

All substantial CPU, memory and GPU work must run through Slurm.
