#!/usr/bin/env bash
#SBATCH --job-name=two-gpu-g96
#SBATCH --partition=g96
#SBATCH --time=08:00:00
#SBATCH --nodes=2
#SBATCH --ntasks-per-node=1
#SBATCH --gpus-per-task=1
#SBATCH --cpus-per-task=16
#SBATCH --mem=96G
#SBATCH --output=logs/%x-%j.out
#SBATCH --error=logs/%x-%j.err

set -euo pipefail
source /etc/profile.d/lmod.sh
module purge
module load 2026
source ~/venvs/z6-pytorch/bin/activate

cd "$SLURM_SUBMIT_DIR"
export PYTHONUNBUFFERED=1
export OMP_NUM_THREADS="$SLURM_CPUS_PER_TASK"

MASTER_ADDR=127.0.0.1
MASTER_PORT=$((29500 + SLURM_JOB_ID % 1000))

srun python - <<'PY'
import os
import torch
assert torch.cuda.is_available(), "CUDA is unavailable in this allocation"
assert torch.cuda.device_count() == 1, "Expected 1 dedicated 96 GB GPU per logical node"
print(
    f"proc={os.environ.get('SLURM_PROCID')} node={os.environ.get('SLURMD_NODENAME')} "
    f"torch={torch.__version__} cuda={torch.version.cuda} device={torch.cuda.get_device_name(0)}"
)
PY

# Replace ddp-smoke.py with the project's distributed training entry point.
srun torchrun \
  --nnodes=2 \
  --nproc-per-node=1 \
  --rdzv-id="$SLURM_JOB_ID" \
  --rdzv-backend=c10d \
  --rdzv-endpoint="${MASTER_ADDR}:${MASTER_PORT}" \
  ddp-smoke.py
