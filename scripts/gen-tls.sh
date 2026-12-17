#!/usr/bin/env bash
# Генерация самоподписанного сертификата для notes.lab (365 дней).
set -euo pipefail

OUT="${1:-deploy/tls}"
mkdir -p "$OUT"

openssl req -x509 -newkey rsa:2048 -nodes -days 365 \
  -subj "/CN=notes.lab" \
  -addext "subjectAltName=DNS:notes.lab" \
  -keyout "$OUT/notes.key" -out "$OUT/notes.crt"

# ключ читает только владелец, сертификат публичный
chmod 600 "$OUT/notes.key"
chmod 644 "$OUT/notes.crt"
echo "готово: $OUT/notes.crt"
