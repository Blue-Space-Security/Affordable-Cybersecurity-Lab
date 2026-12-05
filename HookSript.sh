#!/bin/bash
VMID="$1"
PHASE="$2"

if [ "$PHASE" = "post-start" ]; then
    BRIDGE="vmbr1"
    TAP="tap${VMID}i1"

    for i in {1..10}; do
        if ovs-vsctl port-to-br "$TAP" >/dev/null 2>&1; then
            break
        fi
        sleep 1
    done

    ovs-vsctl clear bridge "$BRIDGE" mirrors
    ovs-vsctl -- --id=@p get port "$TAP" \
              -- --id=@m create mirror name=lab_span select-all=true output-port=@p \
              -- set bridge "$BRIDGE" mirrors=@m
fi
