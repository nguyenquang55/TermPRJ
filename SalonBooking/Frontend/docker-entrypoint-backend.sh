#!/bin/sh
set -eu

if [ -z "${BACKEND_UPSTREAM:-}" ]; then
  NS=""
  if [ -r /var/run/secrets/kubernetes.io/serviceaccount/namespace ]; then
    NS=$(cat /var/run/secrets/kubernetes.io/serviceaccount/namespace)
  fi
  case "$NS" in
    *-prod|prod)
      BACKEND_UPSTREAM="term-prj-salon-booking-backend.term-prj-salon-booking-backend-prod.svc.cluster.local:8080"
      ;;
    *)
      BACKEND_UPSTREAM="term-prj-salon-booking-backend.term-prj-salon-booking-backend-staging.svc.cluster.local:8080"
      ;;
  esac
fi

DNS_RESOLVER=$(awk '/^nameserver/{print $2; exit}' /etc/resolv.conf || true)
if [ -z "${DNS_RESOLVER:-}" ]; then
  DNS_RESOLVER="kube-dns.kube-system.svc.cluster.local"
fi

sed -e "s|__BACKEND_UPSTREAM__|${BACKEND_UPSTREAM}|g" \
    -e "s|__DNS_RESOLVER__|${DNS_RESOLVER}|g" \
    /etc/nginx/site.conf.template > /etc/nginx/conf.d/default.conf
