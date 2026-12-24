# Runbook 08 — Submit a two-GPU (`2 x 96 GB`) PyTorch job

Use this runbook only when the Portal Account page shows **Maximum concurrent
GPUs: 2** and the workload genuinely needs two full `96 GB` GPUs working
together via NCCL / DistributedDataParallel. (To run two **independent** `48 GB`
experiments in parallel instead, submit two `--gpus=1` jobs or a `%2` job array
on the default `g48` partition; `--gpus=2` on `g48` or `gpu` is rejected because
hardware MIG slices do not support multi-slice NCCL communication.)

In `g96`, Z6 exposes its two physical RTX PRO 6000 GPUs as two logical Slurm
nodes on the same host (`tower-zeta6` for GPU 0 and `tower-zeta6-g1` for GPU
1, each offering `1 x 96 GB` GPU, up to `32`–`34` CPUs, and `118,000 MB` host
RAM). A `2 x 96 GB` job therefore requests **`--partition=g96 --nodes=2
--ntasks-per-node=1 --gpus-per-task=1`** and launches one `torchrun` worker per
logical node via `srun`.

Copy [`two-gpu-torchrun.sbatch`](two-gpu-torchrun.sbatch) and
[`ddp-smoke.py`](ddp-smoke.py) into the same project directory:

```bash
mkdir -p jobs logs
cp two-gpu-torchrun.sbatch jobs/
cp ddp-smoke.py .
sbatch jobs/two-gpu-torchrun.sbatch
```

The template requests `1 x 96 GB` GPU, `16` CPUs and `96G` host RAM on each of
the two logical nodes (`2 x 96 GB` VRAM, `32` CPUs and `192G` host RAM in
total), within the **3-day (`3-00:00:00`)** wall-time ceiling. Both physical
cards are available for `2 x 96 GB` morphing whenever no laboratory camera
capture reservation holds a slice on `tower-zeta6-g1`.

Replace `ddp-smoke.py` with a training entry point that supports PyTorch
Distributed (`RANK`, `LOCAL_RANK`, `WORLD_SIZE`). Framework-specific launchers
with native Slurm multi-node support (such as `mmengine` `--launcher slurm`)
can use the same `--partition=g96 --nodes=2 --ntasks-per-node=1
--gpus-per-task=1` directives with `srun python -u ... --launcher slurm`.

Next: [Runbook 09](../09-job-arrays/README.md).
