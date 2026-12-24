# Runbook 07 — Submit a single-GPU job (`48 GB` default or `96 GB` full card)

Copy [`single-gpu.sbatch`](single-gpu.sbatch) and [`gpu-smoke.py`](gpu-smoke.py)
to the same project directory:

```bash
mkdir -p jobs logs
cp single-gpu.sbatch jobs/
cp gpu-smoke.py .
sbatch jobs/single-gpu.sbatch
squeue -u "$USER"
```

## Choosing `g48` (`48 GB` slice) vs `g96` (`96 GB` full card)

- **Default `48 GB` slice (`#SBATCH --partition=g48`, or alias `gpu`):**
  allocates **1 hardware-isolated `48 GB` MIG slice** (`2g.48gb`, `48,512 MiB`
  usable VRAM, 94 SMs) from the 4-slice pool across both RTX PRO 6000 GPUs.
  Each `g48` / `gpu` job may request at most `--gpus=1` (`1` slice per job).
- **Full-card `96 GB` (`sbatch --partition=g96 jobs/single-gpu.sbatch`):**
  use `g96` with `--gpus=1` when single-GPU VRAM exceeds `48 GB`. If both
  physical GPUs are currently serving `48 GB` slices, Slurm holds the job safely
  in `PENDING` (`z6:await-mode96`), drains one GPU, merges its two `48 GB`
  slices into a native **`96 GB` GPU** (`97,251 MiB` usable VRAM, 188 SMs)
  without rebooting, runs the job, and automatically splits the card back into
  `2 x 48 GB` slices 15 seconds after completion.

The template requests `1` GPU slice, `8` CPUs and `48G` host RAM for up to four
hours. Keep single-node requests at or below **32 CPUs**, **`110G` host RAM**
(`118,000 MB` configured per logical node), and **3 days (`3-00:00:00` / 72
hours)** wall time.

The final command is a runnable GPU smoke test. For training, replace only:

```bash
python -u gpu-smoke.py
```

with the project entry point, for example `python -u train.py --config
configs/model.yaml`. Retain the environment activation and CUDA preflight.

Next: [Runbook 08](../08-two-gpu-job/README.md).
