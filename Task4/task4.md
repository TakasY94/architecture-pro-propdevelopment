## Как запустить 4ое задание
(Протестировано на Windows, команды выполнялись в git Bash, выполнять из root директории проекта)

#### Создаём пользователей
```bash
./create_users.sh 
```

#### Добавляем роли
```bash
kubectl apply -f roles.yaml 
```

#### Назначаем роли пользователям
```bash
kubectl apply -f rolebindings.yaml
```