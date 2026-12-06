# База закреплена по минорной версии, latest не используем
FROM python:3.13-slim

# Рабочий каталог: инструкции ниже выполняются в нём, каталог создаётся сам
WORKDIR /app

# Пользователь и каталог данных создаются до USER, пока мы ещё root.
# Слой стоит выше кода: он не меняется, значит живёт в кэше.
RUN groupadd --gid 10001 notes \
 && useradd --uid 10001 --gid 10001 --no-create-home --shell /usr/sbin/nologin notes \
 && mkdir /data && chown 10001:10001 /data

# Сначала зависимости: этот слой меняется редко и живёт в кэше.
# COPY кладёт файл в текущий каталог образа (точка в конце, это /app).
# pip ставит пакеты из списка (-r), --no-cache-dir не оставляет в образе кэш скачанного
COPY requirements.txt .
RUN pip install --no-cache-dir -r requirements.txt

# Потом код: меняется часто, пересобирается только он
COPY app.py .

# Конфигурация по умолчанию, её читает приложение: слушаем все интерфейсы контейнера,
# заметки пишем в файл внутри каталога /data
ENV HOST=0.0.0.0 PORT=8080 NOTES_DATA=/data/notes.txt

# Запись «слушаем 8080»: документация для человека, порт не публикует
# Дальше и сам контейнер работает не от root
USER 10001:10001
	
EXPOSE 8080

# команда запуска в exec-форме: python получает PID 1 и сигналы
HEALTHCHECK --interval=10s --timeout=3s --start-period=5s --retries=3 \
  CMD python -c "import urllib.request;urllib.request.urlopen('http://127.0.0.1:8080/healthz')"

CMD ["python", "app.py"]
