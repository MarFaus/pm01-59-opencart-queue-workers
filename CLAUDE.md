# ПР 59: несколько Queue Workers на OpenCart (ПМ01, Moodle 21461)

Репозиторий: https://github.com/MarFaus/pm01-59-opencart-queue-workers
Стенд общий с `../opencart-performance` (ПР 21460), подробности запуска в его CLAUDE.md.

## Запуск
- WSL Ubuntu-22.04 от root: `oc-workers N`, `oc-bench enqueue 100`, `oc-bench report`; серия 1/2/4/8 — `bash scripts/workers-series.sh`.
- Отчёт: `docs/report/report.md` → docx md2docx, титул: Глущенко, Мартыненко, Сулейменов.

## Решения
- Очередь — список Redis + BRPOP (атомарно), журнал `oc_job_log`, 3 попытки → `queue:failed`, SIGTERM через pcntl.
- Ограничение (в отчёте): BRPOP без reserved-списка, при kill -9 задача теряется.

## Подводные камни
- Строка `...killed.` в логах — от обёртки runuser при pkill, воркер выходит штатно.
