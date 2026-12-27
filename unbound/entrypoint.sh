#!/bin/sh
# Copia a âncora DNSSEC da raiz (pacote dnssec-root) para o diretório gravável na primeira
# subida; depois o unbound a mantém atualizada sozinho (RFC 5011).
set -eu
anchor=/var/lib/unbound/root.key
if [ ! -s "$anchor" ]; then
    cp /usr/share/dnssec-root/trusted-key.key "$anchor"
fi
unbound-checkconf /etc/unbound/unbound.conf >/dev/null
exec unbound -d -c /etc/unbound/unbound.conf "$@"
