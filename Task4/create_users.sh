#!/bin/bash

# Исправленный скрипт для Windows + Git Bash
# Решает проблему с -subj и путями в openssl

set -e

# === НАСТРОЙКИ ===
KUBECONFIG="${KUBECONFIG:-$HOME/.kube/config}"
CLUSTER_NAME="minikube"
CONTEXT_PREFIX="user"
CA_CRT="$HOME/.minikube/ca.crt"
CA_KEY="$HOME/.minikube/ca.key"
OUTPUT_DIR="./certs"

USERS=("dev-ops" "developer" "auditor" "analyst")

# === ПРОВЕРКИ ===
if [ ! -f "$CA_CRT" ] || [ ! -f "$CA_KEY" ]; then
  echo "ОШИБКА: CA файлы Minikube не найдены: $CA_CRT или $CA_KEY"
  exit 1
fi

if ! command -v kubectl &> /dev/null; then
  echo "ОШИБКА: kubectl не найден"
  exit 1
fi

if ! command -v openssl &> /dev/null; then
  echo "ОШИБКА: openssl не найден"
  exit 1
fi

mkdir -p "$OUTPUT_DIR"

# === ГЕНЕРАЦИЯ ПОЛЬЗОВАТЕЛЕЙ ===
for USER in "${USERS[@]}"; do
  echo "Создаём пользователя: $USER"

  KEY_FILE="$OUTPUT_DIR/${USER}.key"
  CRT_FILE="$OUTPUT_DIR/${USER}.crt"
  CSR_FILE="$OUTPUT_DIR/${USER}.csr"

  # 1. Генерация ключа
  openssl genrsa -out "$KEY_FILE" 2048

  # 2. Генерация CSR БЕЗ -subj → через конфиг-файл (надёжно для Windows)
  cat > "$OUTPUT_DIR/${USER}.cnf" <<EOF
[req]
distinguished_name = dn
prompt = no
[dn]
CN = $USER
EOF

  openssl req -new -key "$KEY_FILE" -out "$CSR_FILE" -config "$OUTPUT_DIR/${USER}.cnf"

  # 3. Подпись сертификата
  openssl x509 -req -in "$CSR_FILE" -CA "$CA_CRT" -CAkey "$CA_KEY" \
    -CAcreateserial -out "$CRT_FILE" -days 365

  # Удаляем временные файлы
  rm "$CSR_FILE" "$OUTPUT_DIR/${USER}.cnf"

  # 4. Добавляем в kubeconfig
  echo "Добавляем $USER в kubeconfig..."
  kubectl config set-credentials "$USER" \
    --client-certificate="$CRT_FILE" \
    --client-key="$KEY_FILE" \
    --embed-certs=true

  # 5. Создаём контекст
  CONTEXT_NAME="${CONTEXT_PREFIX}-${USER}"
  kubectl config set-context "$CONTEXT_NAME" \
    --cluster="$CLUSTER_NAME" \
    --user="$USER"

  echo "Готово: $USER → контекст: $CONTEXT_NAME"
done

# === ИТОГ ===
echo
echo "УСПЕШНО! Создано: ${USERS[*]}"
echo "Сертификаты: $OUTPUT_DIR/"
echo
echo "Переключение:"
for USER in "${USERS[@]}"; do
  echo "  kubectl config use-context ${CONTEXT_PREFIX}-${USER}"
done