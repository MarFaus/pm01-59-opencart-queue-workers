#!/bin/bash
# Серия: N воркеров, 100 заказов (200 задач), ждём опустошения очереди.
OUT="${OUT:-$(cd "$(dirname "$0")/.." && pwd)/docs/results}"
for n in 1 2 4 8; do
  oc-workers $n
  oc-bench enqueue 100 > /dev/null
  for i in $(seq 1 300); do
    left=$(redis-cli llen queue:jobs)
    done_=$(mysql -N opencart -e "SELECT COUNT(*) FROM oc_job_log WHERE finished_at IS NOT NULL")
    [ "$left" = "0" ] && [ "$done_" -ge 200 ] && break
    sleep 0.5
  done
  oc-bench report > $OUT/workers-$n.json
  echo "== $n"; cat $OUT/workers-$n.json; echo
done
