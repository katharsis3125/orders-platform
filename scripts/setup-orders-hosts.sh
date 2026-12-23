#!/usr/bin/env bash
# Привязывает имена UI orders-platform к kind-ноде.
# Запускать с правами root:  sudo bash scripts/setup-orders-hosts.sh
#
# После этого в браузере открывать:
#   http://orders.local:32118        - приложение (frontend)
#   http://grafana.local:32118       - Grafana
#   http://prometheus.local:32118    - Prometheus

NODE_IP="172.18.0.2"
PORTS="80:32118"
# Записи для hosts
ENTRIES=(
  "${NODE_IP} orders.local"
  "${NODE_IP} grafana.local"
  "${NODE_IP} prometheus.local"
)

echo "Проверяю доступность ноды ${NODE_IP}..."
if ! curl -s --connect-timeout 3 http://${NODE_IP}:32118/ -o /dev/null; then
  echo "ВНИМАНИЕ: kind-нода ${NODE_IP}:32118 не отвечает. Проверьте, что кластер запущен."
  echo "Текущие NodePort от ingress: 80->32118, 443->31357"
fi

echo "Добавляю записи в /etc/hosts..."
for e in "${ENTRIES[@]}"; do
  set -- $e
  ip=$1; host=$2
  if grep -q "${ip}[[:space:]]*${host}\b" /etc/hosts; then
    echo "  уже есть: ${host}"
  else
    echo "${ip} ${host}" >> /etc/hosts
    echo "  добавлено: ${ip} ${host}"
  fi
done

echo ""
echo "Готово. Открывайте в браузере:"
echo "  http://orders.local:32118        (приложение)"
echo "  http://grafana.local:32118       (Grafana, логин admin / см. вывод ниже)"
echo "  http://prometheus.local:32118    (Prometheus)"
echo ""
echo "Пароль Grafana:"
kubectl get secret -n monitoring -l app.kubernetes.io/component=admin-secret \
  -o jsonpath='{.items[0].data.admin-password}' 2>/dev/null | base64 -d 2>/dev/null
echo ""