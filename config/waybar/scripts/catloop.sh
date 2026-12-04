#!/usr/bin/env bash
set -euo pipefail

CPU_USAGE=0.0
SLEEP_AFTER=4

AWAKE_FRAMES=($(eval echo {A..E}))
SLEEP_FRAMES=($(eval echo {G..N}))

COUNT=0

read_cpu() {
  awk '/^cpu /{
    user=$2
    nice=$3
    sys=$4
    idle=$5

    active = user + nice + sys
    total = active + idle

    printf "%d %d\n", active, total
    exit
  }' /proc/stat
}

read prev_active prev_total < <(read_cpu)

while true; do

  read active total < <(read_cpu)

  delta_active=$((active - prev_active))
  delta_total=$((total - prev_total))

  if [ "$delta_total" -le 0 ] || [ "$delta_active" -lt 0 ]; then
    utilization="0.0000"
  else
    utilization=$(awk -v a="$delta_active" -v t="$delta_total" 'BEGIN {
      printf "%.4f", (a / t)
    }')
  fi

  CPU_USAGE=$utilization

  # Calcula a velocidade (com piso de 0.05) e sinaliza CPU ociosa num só awk,
  # sem depender de bc (bash só compara inteiros).
  read -r SPEED idle < <(awk -v u="$CPU_USAGE" 'BEGIN {
    s = 0.22 - (u * 0.10)
    if (s < 0.05) s = 0.05
    printf "%.2f %d\n", s, (u < 0.02)
  }')

  if [ "$idle" -eq 1 ]; then
    COUNT=$((COUNT + 1))
  else
    COUNT=0
  fi

  if [ $COUNT -ge $SLEEP_AFTER ]; then

    for s in "${SLEEP_FRAMES[@]}"; do
      echo "$s"
      sleep "$SPEED"
    done

  else

    for i in "${AWAKE_FRAMES[@]}"; do
      echo "$i"
      sleep "$SPEED"
    done

  fi

  prev_active=$active
  prev_total=$total

done
