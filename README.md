# Tower Zeta6 user documentation

This public repository is the user-facing documentation for the Tower Zeta6
Slurm service. It contains no administrator credentials, private network
configuration or runtime secrets.

## Start here

- [Complete user manual (PDF)](manual/Tower-Zeta6-User-Manual.pdf)
- [Quick Start Guide](QUICK_START.md)
- [Ordered practical runbooks](runbook/README.md)
- [Acceptable-use policy](ACCEPTABLE_USE.md)

The PDF is the complete reference. The Quick Start is the shortest supported
path from application to a first job. Runbooks contain commands and files that
can be copied and adapted.

## GPU partitions at a glance

Z6 houses two NVIDIA RTX PRO 6000 Blackwell Max-Q GPUs (`2 x 96 GB`), exposed
through two logical Slurm nodes (`tower-zeta6` and `tower-zeta6-g1`) with a
**3-day (`3-00:00:00` / 72-hour)** maximum job wall time:

| Partition | Default | Hardware per job | Typical submission |
|---|---|---|---|
| `g48` (alias `gpu`) | Yes | `1 x 48 GB` isolated MIG slice (`48,512 MiB`, 94 SMs) from the 4-slice pool | `sbatch --gpus=1 job.sbatch` |
| `g96` (single card) | No | `1 x 96 GB` full RTX PRO 6000 (`97,251 MiB`, 188 SMs; auto-merged, no reboot) | `sbatch -p g96 --gpus=1 job.sbatch` |
| `g96` (two-card DDP) | No | `2 x 96 GB` across both physical GPUs (requires approved 2-GPU account limit) | `sbatch -p g96 --nodes=2 --ntasks-per-node=1 --gpus-per-task=1 job.sbatch` |

## Current software status

Z6 currently provides the `2026` Lmod entry point and system Python 3.12. A
centrally maintained Python/CUDA/cuDNN module stack has not yet been published.
The Python runbook therefore uses a user-owned virtual environment and a pinned
official PyTorch wheel. Re-check this notice before creating a new environment.

For access or service problems, contact `b.y.ding@tudelft.nl`. Never include a
password, private SSH key or access token in a support message.
