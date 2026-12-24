# Runbook 06 — Test an interactive allocation

Use a short allocation for diagnostics, never an unallocated login-shell
process.

CPU-only shell:

```bash
srun --partition=g48 --time=00:30:00 --ntasks=1 \
  --cpus-per-task=4 --mem=16G --pty bash
```

One-GPU shell (`1 x 48 GB` isolated MIG slice on default partition `g48`;
`--partition=gpu` is an accepted alias):

```bash
srun --partition=g48 --time=00:30:00 --gpus=1 --ntasks=1 \
  --cpus-per-task=4 --mem=16G --pty bash
```

If an interactive diagnostic genuinely needs more than `48 GB` VRAM on a single
card, request `--partition=g96 --gpus=1` instead. Keep single-node requests at
or below `32` CPUs and `110G` host RAM so they fit either logical GPU node
(`tower-zeta6` or `tower-zeta6-g1`).

Inside the GPU allocation:

```bash
echo "$SLURM_JOB_ID"
echo "$CUDA_VISIBLE_DEVICES"
nvidia-smi -L
```

Only the allocated `48 GB` MIG slice (`MIG-...` UUID on `g48`/`gpu`) or `96 GB`
GPU (`GPU-...` UUID on `g96`) should be visible. Exit promptly when testing is
done. For long work, use `sbatch` instead of keeping an interactive terminal
open (maximum job duration is 3 days / `3-00:00:00`).

Next: [Runbook 07](../07-single-gpu-job/README.md).
