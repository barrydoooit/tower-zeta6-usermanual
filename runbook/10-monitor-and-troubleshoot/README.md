# Runbook 10 — Monitor, cancel and troubleshoot jobs

## Inspect and cancel

```bash
squeue -u "$USER"
gpustat
gpustat -i 2
scontrol show job JOB_ID
tail -f logs/JOB_NAME-JOB_ID.out
scancel JOB_ID
```

`gpustat` on `z6-login` (and the **GPU status** page at
`https://z6-login.tail8da8d4.ts.net/status/` in the Portal) shows live GPU
utilization, VRAM, power, temperature and active processes **only for GPUs on
which your own Slurm job is currently `RUNNING`**. Use `gpustat -i 2` for live
refresh every two seconds or `gpustat --json` for machine-readable output. When
you have no running GPU job, live GPU telemetry is hidden.

Cancel only your own job and only when it is broken or no longer needed.
Completed jobs disappear from `squeue`. Inspect a historical record with:

```bash
sacct -j JOB_ID --format=JobID,State,Elapsed,AllocTRES
```

Keep `%j` output and error logs as the durable experiment record.

## Common pending reasons

```bash
squeue -j JOB_ID -o "%.18i %.9P %.8T %.30R"
```

- `Resources`: another job (or an active laboratory camera capture lease) holds
  a requested GPU slice, CPU or memory resource.
- `Priority`: the job is queued normally behind other work.
- `JobHeldUser` / comment `z6:await-mode96` (or `z6:await-mode48`): normal
  transient state when a `g96` job is waiting for `48 GB` jobs on a physical
  GPU to finish so the system can dynamically merge two `48 GB` slices into one
  `96 GB` full card (or split back to `48 GB` slices). Do not manually cancel
  or alter features; it releases automatically as soon as morphing completes.
- `AssocGrpGRES`: your running jobs currently use your approved concurrent GPU
  allocation; the pending job starts after they release enough GPUs.
- An unrealistic request (such as `> 32` CPUs or `> 110G` host memory on a
  single logical node) can prevent a job from fitting; compare it with the
  documented Z6 per-node limits before reducing it.

## Common failures

- **CUDA unavailable:** confirm the script requests `--gpus=1` (or
  `--gpus-per-task=1` on `g96`), activates the intended environment and runs
  through Slurm.
- **Partition `g48` / `gpu` rejects `--gpus=2`, or `g96` rejects `--gpus=2` on
  one node:** `g48` and `gpu` allocate **1 isolated `48 GB` MIG slice per job**
  (`--gpus=1`). For a single `96 GB` GPU use `-p g96 --gpus=1`; for `2 x 96 GB`
  DDP across both physical GPUs use `-p g96 --nodes=2 --ntasks-per-node=1
  --gpus-per-task=1` (see [Runbook 08](../08-two-gpu-job/README.md)).
- **Time limit denied (`> 3 days`):** all partitions enforce a hard **3-day
  (`3-00:00:00` / 72-hour)** maximum job duration. Save checkpoints and submit
  follow-up runs instead of requesting longer than 72 hours.
- **GPU request denied with an account limit:** compare total requested GPUs
  with **Maximum concurrent GPUs** on the Portal Account page. A `2 x 96 GB` job
  requires an administrator-approved limit of two.
- **Host out of memory:** increase `--mem` within the per-logical-node ceiling
  (`118,000 MB` configured, keep at or below `110G`). This does not increase GPU
  VRAM.
- **CUDA out of memory:** on `g48` (`48 GB` VRAM), reduce batch/model size or
  resubmit to `--partition=g96 --gpus=1` (`96 GB` VRAM) when the model genuinely
  exceeds `48 GB`.
- **Disk quota exceeded:** inspect `du` and the Portal storage display, then
  remove disposable caches, checkpoints or duplicate data.
- **Permission denied (publickey):** check the SSH username, selected private
  key and non-revoked Portal public key; allow about one minute for key sync.

When contacting `b.y.ding@tudelft.nl`, include the job ID and relevant log path,
but never a password, private key or token.
