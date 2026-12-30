#!/bin/sh
# reset-lab.sh <namespace>
# Deletes lab artifacts by label kvat-lab=true. Dry run first.
# Never uses --all, never deletes a namespace, never deletes the baseline
# (quota, LimitRange, NetworkPolicy, RBAC).
#
# For objects Argo CD manages, prefer Git revert plus a manual Sync with
# Prune. Use this script for leftover lab artifacts and the GitOps-sign-in
# fallback, after the Application is gone or paused.
#
# Night before: set RESET_LAB_ALLOWED_CONTEXT to the output of
# kubectl config current-context on the training cluster.
set -eu

NS="${1:?usage: reset-lab.sh <namespace>}"
CTX="$(kubectl config current-context)"
echo "context: $CTX  namespace: $NS"

ALLOWED_CONTEXT="${RESET_LAB_ALLOWED_CONTEXT:-}"

if [ -z "$ALLOWED_CONTEXT" ]; then
  echo "Set RESET_LAB_ALLOWED_CONTEXT to the training cluster context. Stop."
  exit 1
fi

case "$CTX/$NS" in
  "$ALLOWED_CONTEXT/training-b"|"$ALLOWED_CONTEXT/training-a") ;;
  *)
    echo "Not on the allow-list. Stop."
    exit 1
    ;;
esac

# PodDisruptionBudgets are lab artifacts. The teacher's guide list is
# all,pvc,cm,ingress; pdb is added so the sample PDB is removed with the rest.
kubectl delete all,pvc,cm,ingress,pdb -l kvat-lab=true -n "$NS" --dry-run=server
printf 'Delete the objects listed above? Type yes: '
read ANSWER
[ "$ANSWER" = "yes" ] || { echo "Stopped."; exit 1; }

kubectl delete all,pvc,cm,ingress,pdb -l kvat-lab=true -n "$NS"
kubectl get all,pvc,cm,ingress,netpol,resourcequota,limitrange,pdb -n "$NS"
