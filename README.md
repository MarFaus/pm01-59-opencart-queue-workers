# ПР №59. Несколько Queue Workers: магазин «СпортЛиния» на OpenCart

Практическая работа по ПМ01. На OpenCart 4.1.0.4 запущен магазин спортивной одежды. Задачи заказа (письмо покупателю и нарезка картинок) уходят в очередь Redis, их разбирают несколько воркеров на PHP.

Отчёт: [docs/report/Отчет_ПР59_Несколько_Queue_Workers.docx](docs/report/Отчет_ПР59_Несколько_Queue_Workers.docx), исходник в [docs/report/report.md](docs/report/report.md).

![Главная страница](docs/screenshots/01-home.png)

## Как связаны магазин и очередь

1. Покупатель оформляет заказ. `bench/order.php?mode=async` кладёт в список Redis `queue:jobs` две задачи и сразу отвечает 202.
2. Воркеры `queue/worker.php` ждут задачи на `BRPOP`. Команда атомарная: одну задачу получает ровно один воркер.
3. Каждая выполненная задача пишется в таблицу `oc_job_log` с именем воркера. Упавшая задача повторяется до трёх раз, потом уходит в `queue:failed`.
4. По SIGTERM воркер дорабатывает текущую задачу и выходит.

## Запуск (WSL Ubuntu 22.04)

Нужны nginx, PHP 8.3 FPM с расширениями redis и pcntl, MySQL 8 и Redis. Пароли лежат в отдельных файлах вне репозитория.

```bash
sudo bash scripts/wsl-install.sh                                   # OpenCart на :8059
sudo DB_PASS_FILE=/путь/к/db_pass.txt bash scripts/wsl-setup.sh    # каталог, очередь, команды
sudo oc-workers 4            # 4 воркера (0 — остановить всех)
sudo oc-bench enqueue 100    # 100 заказов = 200 задач
sudo oc-bench report         # итог прогона в JSON
sudo bash scripts/workers-series.sh   # серия 1/2/4/8 воркеров
```

## Результат

| Воркеров | 200 задач разобраны за | Задач/с | Ускорение |
|---|---|---|---|
| 1 | 20,08 с | 10,0 | 1,00 |
| 2 | 10,50 с | 19,0 | 1,91 |
| 4 | 5,31 с | 37,7 | 3,78 |
| 8 | 2,74 с | 73,1 | 7,33 |

![Серия замеров](docs/screenshots/07-workers-series.png)

Ускорение почти линейное, потому что задача в основном ждёт: отправка письма имитируется задержкой 150 мс, настоящего SMTP на стенде нет. Сырые результаты лежат в `docs/results/`.

Первая часть, замеры витрины и сравнение sync/async: [pm01-opencart-performance](https://github.com/MarFaus/pm01-opencart-performance).

Авторы: Глущенко, Мартыненко, Сулейменов.
