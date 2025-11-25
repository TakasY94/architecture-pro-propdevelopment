#### Запускаем minikube
```bash
minikube start 
```

#### Копируем настройки
```bash
mkdir -p ~/.minikube/files/etc/kubernetes/audit
cp audit-policy.yaml ~/.minikube/files/etc/kubernetes/audit/audit-policy.yaml

mkdir -p C:/Program Files/Git/etc/kubernetes/audit
cp audit-policy.yaml C:/Program Files/Git/etc/kubernetes/audit/audit-policy.yaml

```
C:\Users\takasy\IdeaProjects\architecture-pro-propdevelopment\Task6\audit-policy.yaml

#### Запуск с аудитом
```bash
minikube start --extra-config=apiserver.audit-policy-file=/etc/ssl/certs/audit-policy.yaml --extra-config=apiserver.audit-log-path=/var/log/kubernetes/audit/audit.log --alsologtostderr



minikube start \
#  --mount --mount-string="D:/audit-policy.yaml:/audit/audit-policy.yaml" \
#  --extra-config=apiserver.audit-policy-file=/audit/audit-policy.yaml \
  --extra-config=apiserver.audit-log-path=/var/lib/minikube/audit.log \
  --extra-config=apiserver.audit-log-maxsize=100 \
  --extra-config=apiserver.audit-log-maxbackup=10 \
  --extra-config=apiserver.audit-log-maxage=30 \
  --alsologtostderr
```

minikube start --extra-config=apiserver.audit-policy-file=/etc/ssl/certs/audit-policy.yaml --alsologtostderr