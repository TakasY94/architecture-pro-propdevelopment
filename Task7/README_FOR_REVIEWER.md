# Задание 7: Аудит и обеспечение соответствия политике безопасности контейнеров

## Установка и проверка
```bash
# 1. Установка Gatekeeper
minikube start
kubectl apply -f https://raw.githubusercontent.com/open-policy-agent/gatekeeper/v3.21.0/deploy/gatekeeper.yaml

# Подождать немножко
kubectl apply -f 01-create-namespace.yaml
kubectl apply -f gatekeeper/constraint-templates/
# Подождать немножко
kubectl apply -f gatekeeper/constraints/

# 3. Проверка
bash verify/verify-admission.sh
bash verify/validate-security.sh