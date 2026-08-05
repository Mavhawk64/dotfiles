#!/usr/bin/env bash
set -Eeuo pipefail

for node_ca_bundle in \
  /etc/pki/tls/certs/ca-bundle.crt \
  /etc/ssl/certs/ca-certificates.crt \
  /var/lib/ca-certificates/ca-bundle.pem \
  /etc/ssl/ca-bundle.pem; do
  if [[ -r "$node_ca_bundle" ]]; then
    export NODE_EXTRA_CA_CERTS="$node_ca_bundle"
    export NPM_CONFIG_CAFILE="$node_ca_bundle"
    break
  fi
done

unset node_ca_bundle
