#!/bin/bash
echo "=== PodSecurity в namespace ==="
kubectl get ns audit-zone -o yaml | grep pod-security

echo -e "\n=== Gatekeeper Pods ==="
kubectl get pods -n gatekeeper-system

echo -e "\n=== Violations (должно быть 0) ==="
kubectl get constraintviolations -A