# Базовый образ: официальный Python 3.12 без лишних пакетов (slim).
FROM python:3.12-slim

# Не создавать .pyc-файлы и сразу выводить логи в stdout контейнера.
ENV PYTHONDONTWRITEBYTECODE=1 \
    PYTHONUNBUFFERED=1

# Рабочая директория внутри контейнера.
WORKDIR /app

# Сначала копируем только зависимости — слой кешируется и ускоряет пересборку.
COPY requirement.txt .
RUN pip install --no-cache-dir -r requirement.txt

# Затем копируем исходный код приложения.
COPY . .

# Gunicorn слушает порт 5000 внутри контейнера.
# Наружу порт не публикуется: запросы идут через Caddy.
EXPOSE 5000

# Production-запуск: 2 worker-процесса, 2 потока, модуль app, объект app.
CMD ["gunicorn", "--bind", "0.0.0.0:5000", "--workers", "2", "--threads", "2", "--timeout", "60", "app:app"]
