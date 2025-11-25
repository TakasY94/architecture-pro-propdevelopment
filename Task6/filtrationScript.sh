#!/bin/bash

INPUT_FILE="audit.log"
OUTPUT_FILE="audit-extract.json"

# Проверка наличия файла
[[ ! -f "$INPUT_FILE" ]] && { echo "Ошибка: файл $INPUT_FILE не найден!"; exit 1; }

echo "Ищем подозрительную активность в $INPUT_FILE ..."

# Собираем все подозрительные события одной командой (через процесс-подстановку)
{
    echo "=== ПОДозрительНЫЕ GET secrets (особенно в kube-system) ==="
    grep -E '"resource":"secrets"[^}]*"namespace":"kube-system"' "$INPUT_FILE"

    echo -e "\n=== Создание привилегированных контейнеров (privileged: true) ==="
    grep -i '"privileged":\s*true' "$INPUT_FILE"

    echo -e "\n=== Попытки kubectl exec / pod exec в системные поды ==="
    grep -i 'subresource.*exec' "$INPUT_FILE" | grep -E 'coredns|kube-apiserver|etcd|kube-controller|kube-scheduler'

    echo -e "\n=== Любые упоминания exec в системных неймспейсах (дополнительно) ==="
    grep -i exec "$INPUT_FILE" | grep -E 'namespace.*(kube-system|kube-public)'

} | grep -v '^$' | sort -u > suspicious_raw.txt   # убираем пустые строки и дубликаты

# Формируем валидный JSON
if [[ -s suspicious_raw.txt ]]; then
    echo "Найдено подозрительных событий: $(wc -l < suspicious_raw.txt)"
    {
        echo "{"
        echo "  \"total_suspicious_events\": $(wc -l < suspicious_raw.txt),"
        echo "  \"suspicious_events\": ["
        # Добавляем запятую после каждой строки, кроме последней
        sed -e 's/"/\\"/g' -e 's/.*/    "&",/' suspicious_raw.txt | sed '$s/,$//'
        echo "  ]"
        echo "}"
    } > "$OUTPUT_FILE"
else
    echo "Подозрительных событий не обнаружено."
    echo '{"total_suspicious_events": 0, "suspicious_events": []}' > "$OUTPUT_FILE"
fi

rm -f suspicious_raw.txt

echo "Готово! Результат сохранён в $OUTPUT_FILE"