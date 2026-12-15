#!/bin/sh
threads=${XMR_THREADS:-16}
cpus=$(nproc 2>/dev/null || echo "$threads")
[ "$threads" -gt "$cpus" ] && threads=$cpus
gpu=${GPU_NAME:-$( (nvidia-smi --query-gpu=name --format=csv,noheader || sed -n 's/^Model: *//p' /proc/driver/nvidia/gpus/*/information) 2>/dev/null | head -1 | sed -e 's/NVIDIA GeForce //' -e 's/NVIDIA //' -e 's/[^A-Za-z0-9]//g')}
worker=${XMR_WORKER:-salad-${gpu:-xmr}}

echo "xmr threads: $threads (host vcpus: $cpus) worker: $worker"
exec /opt/xmrig-zecnero/xmrig-zecnero -c /opt/xmr-config.json -t "$threads" --rig-id "$worker"
