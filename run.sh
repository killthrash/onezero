#!/bin/sh
if [ "${DUAL_XMR:-0}" = "1" ] || [ "${DUAL_XMR:-}" = "true" ]; then
  sh /opt/run-xmr.sh &
fi

# Probe all regions in parallel with a real stratum handshake (a bare TCP connect isn't proof the pool answers).
pools=$(for r in us us2 us3 ca br fr de es fi ru tr hk jp sg au; do
  ( o=$(printf '{"id":1,"method":"mining.subscribe","params":["t"]}
' | curl -s -m 3 -w '
%{time_connect}' telnet://$r.pearl.herominers.com:1200)
    case "$o" in *'"result":true'*) echo "$(echo "$o" | tail -1) $r";; esac ) &
done | sort -n | head -3 | awk '{printf "%s.pearl.herominers.com:1200 ", $2}')
pools=${pools:-us.pearl.herominers.com:1200 de.pearl.herominers.com:1200}
# GPU name: env var GPU_NAME wins, else nvidia-smi, else the kernel driver's /proc entry.
gpu=${GPU_NAME:-$( (nvidia-smi --query-gpu=name --format=csv,noheader || sed -n 's/^Model: *//p' /proc/driver/nvidia/gpus/*/information) 2>/dev/null | head -1 | sed -e 's/NVIDIA GeForce //' -e 's/NVIDIA //' -e 's/[^A-Za-z0-9]//g')}
echo "pools: $pools gpu: ${gpu:-unknown}"
cd /opt/onezerominer-linux
# shellcheck disable=SC2086
exec ./onezerominer -a pearl -w prl1p062nyyn7u8y7l44n8z0a8229cxfy03yfzfhj2pu37raje34u9kesghws6g -o $pools --worker salad-${gpu:-unknown}
