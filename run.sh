#!/bin/bash
# SpotFish: el lanzador.
#
#   ./run.sh            abre/conmuta el lanzador
#   ./run.sh --daemon   lo deja corriendo en segundo plano (opcional)

cd "$(dirname "$0")/build" || exit 1

if [[ "$1" == "--daemon" ]]; then
    exec ./spotfish --daemon
fi

exec ./spotfish "$@"