# KVAT Day 2 Track B lab

Lab files for **Day 2, Track B: Deploy (from a Git commit to a running service)** on KVAT Food Stores, Inc. (Food City) NKP.

Clone this repo:

```bash
git clone https://github.com/rich-p-ai/kvat-day2-lab.git
cd kvat-day2-lab
```

Git is the source of truth. A change lands through a branch and a reviewed pull request. Argo CD shows OutOfSync. The Sync holder runs a manual Sync. Nobody applies the app by hand.

Today's class window is **10:30 AM to 3:00 PM ET**. The lab blocks below follow that Day 2 schedule. The same files also cover the Track B modules (containerize, manifests, Git to cluster, expose, rollback, drift, troubleshooting).

Work stays in namespace `training-b`. If only Day 1 `training-a` is ready, use the fallback overlay and Application listed under Placeholders.

No credentials, tokens, or kubeconfigs belong in these files.

## Placeholders

Fill these before the first lab. Search this repo for `REPLACE_ME`, `TRAINING-REPO-URL`, `SYNC-HOLDER-SSO-GROUP`, and `ATTENDEE-SSO-GROUP`.

| Placeholder | Where it is used | What to put there |
|---|---|---|
| `<your-name>` | Branch names | Your Git user or pair name, lowercase, no spaces |
| `<training-repo-url>` | Clone URL; `TRAINING-REPO-URL` in `argocd/` | `https://github.com/rich-p-ai/kvat-day2-lab.git`, unless the consultant names another training repo |
| `<git-branch>` | Application `targetRevision` | Usually `main`. Confirm before the first Sync |
| `<namespace>` | kubectl commands | `training-b`. Fallback: `training-a` |
| `<registry>` | Image build and push | Approved registry host. Never type a real credential |
| `<team>` | Image path | Team path on that registry |
| `<ingress-host>` | `REPLACE_ME_INGRESS_HOST` in `base/app.yaml` | Hostname agreed with KVAT infrastructure |
| `<image>` | Overlay `images` | `nginxinc/nginx-unprivileged:1.27-alpine`, or the approved mirror, or `<registry>/<team>/day2-demo:1.0.0` after Module 2 |
| `<sync-holder>` | Who clicks Sync | Consultant, or the role KVAT names |
| `<attendee-group>` | `REPLACE_ME_TRAINING_GROUP` in `baseline/01-rbac.yaml` | Group from `kubectl auth whoami` on a real test login. Keep the `oidc:` prefix when whoami shows it |
| `<sync-holder-group>` | `SYNC-HOLDER-SSO-GROUP` | Argo CD SSO group that may Sync |
| `<attendee-sso-group>` | `ATTENDEE-SSO-GROUP` | Argo CD SSO group with read-only Application access |
| `<prod-namespace>` | Access check | Production namespace named for the no-go test |
| `<user>` / `<group>` | `kubectl auth can-i --as` | Strings from `kubectl auth whoami` |

Replace `REPLACE_ME_INGRESS_HOST` before the first Sync if Ingress is in use. If the hostname is not ready, keep going with the Service and come back to Ingress.

## Confirm before you apply

| Item | Value in these files | Confirm on the cluster |
|---|---|---|
| Training group | `oidc:REPLACE_ME_TRAINING_GROUP` | Copy from `kubectl auth whoami`. Do not bind `Nutanix_NKP_Devs` |
| Kubernetes minor | PSA `enforce-version=v1.36` | Pin the installed minor, or use `latest` |
| Image | `nginxinc/nginx-unprivileged:1.27-alpine` | Air-gapped clusters: retarget every `image:` to the approved mirror |
| Ingress class | `traefik` | `kubectl get ingressclass` |
| Ingress host | `REPLACE_ME_INGRESS_HOST` | Hostname agreed with KVAT infrastructure |
| Argo CD destination | `https://kubernetes.default.svc` | Confirm which cluster Argo CD targets |
| Training repo | `TRAINING-REPO-URL` | The repo Argo CD is allowed to read |
| Reset context | `RESET_LAB_ALLOWED_CONTEXT` | `kubectl config current-context` on the training cluster |

The consultant applies `argocd/` on its own. Do not change the Argo CD `default` project on the day.

## Two sets of objects

**Baseline** (consultant applies once, never deletes between labs): namespace and Pod Security labels, RoleBindings, ResourceQuota, LimitRange, default-deny NetworkPolicy and the DNS, same-namespace, and ingress allow policies. Files: `baseline/`.

**Lab artifacts** (removed at cleanup): everything the labs create. Every object in this repo carries `kvat-lab: "true"`. Attendee manifests must carry the same label.

Attendees hold `edit` in `training-b`. That role cannot write a ResourceQuota and cannot patch a Namespace.

Argo CD training apps are **manual sync only**: no automated sync, no selfHeal, and no automated prune. Prune is an explicit option on a manual Sync by the Sync holder.

## Repo layout

```
app/                      # day2-demo sample service and Dockerfile
base/app.yaml             # ConfigMap, Deployment, Service, Ingress, PDB
base/kustomization.yaml
overlay/kustomization.yaml          # training-b: one line for tag, replicas, demo-version
overlay-training-a/kustomization.yaml
argocd/appproject.yaml
argocd/application.yaml
exercises/                # planted Service faults and spare overlays
```

The overlay keeps the image tag and replica count in one place. A change touches one line.

Render without applying:

```bash
kustomize build overlay
# or
sh scripts/render.sh overlay
```

## Consultant prep (before 10:30)

Run from the repo root, on the training cluster, as the consultant.

1. Fill the placeholders in `baseline/01-rbac.yaml`, `base/app.yaml`, and `argocd/`.
2. Apply the baseline:

```bash
kubectl apply -f baseline/00-namespace.yaml
kubectl apply -f baseline/01-rbac.yaml
kubectl apply -f baseline/02-resourcequota.yaml
kubectl apply -f baseline/03-limitrange.yaml
kubectl apply -f baseline/04-networkpolicy.yaml
```

3. Access boundary, every attendee identity. Every answer must be **no**:

```bash
kubectl auth can-i get secrets -A --as=<user> --as-group=<group>
kubectl auth can-i create pods -n kube-system --as=<user> --as-group=<group>
kubectl auth can-i delete deployments -n <prod-namespace> --as=<user> --as-group=<group>
```

Repeat `--as-group` for every group. Any **yes** is a hard no-go.

4. Apply the AppProject, then create the Application (manual sync). Attendees do not create Applications.

```bash
kubectl apply -f argocd/appproject.yaml
kubectl apply -f argocd/application.yaml
```

5. Confirm `kustomize build overlay` succeeds. Confirm Argo CD can read `<training-repo-url>`.

Fallback namespace: point the Application at `argocd/application-training-a.yaml`, and add `training-a` to the AppProject destinations first. Confirm the `training-a` quota has room for three more pods.

## Schedule map (today, ET)

| Time (ET) | Block | Files |
|---|---|---|
| 10:30-10:40 | Welcome and access checks | none |
| 10:40-11:00 | Ready for Kubernetes, containerize | `app/` |
| 11:00-11:45 | Deploy and expose | `base/`, `overlay/`, `argocd/` |
| 11:45-11:55 | Break | |
| 11:55-12:35 | Kustomize, branch, pull request, manual Sync | `overlay/kustomization.yaml` |
| 12:35-1:00 | Lunch | |
| 1:00-1:35 | Drift and rollback by revert | Git history |
| 1:35-1:45 | Break | |
| 1:45-2:15 | Troubleshooting: broken Service | `exercises/` |
| 2:15-2:40 | Map the path to Argo CD | `argocd/`, `ci/pipeline-starter.yaml` |
| 2:40-3:00 | Cleanup and debrief | `scripts/reset-lab.sh` |

---

## 1. Welcome and access checks (10:30-10:40)

1. Clone this repo: `git clone https://github.com/rich-p-ai/kvat-day2-lab.git` and `cd kvat-day2-lab`.
2. Confirm Git: `git status` and `git log -1 --oneline`.
3. Confirm the cluster: `kubectl config current-context` and `kubectl get pods -n <namespace>`.
4. Confirm you can open Argo CD and see Application `day2-demo` (read-only).
5. Stay in `<namespace>`. Do not put credentials in Git, chat, or screenshots.

Check: clone, cluster read, and Argo CD view all work on your screen.

---

## 2. Ready for Kubernetes, and containerize (10:40-11:00)

1. Read `app/Dockerfile`, `app/index.html`, and `app/healthz`. Note the numeric `USER 101`, one port, and one command.
2. Build with a version tag, never `latest`:

```bash
docker build -t <registry>/<team>/day2-demo:1.0.0 app
```

Use the approved builder if it is not `docker`. If the base image will not pull, use the image pre-staged in the approved registry.

3. Run locally and check health:

```bash
docker run --rm -p 8080:8080 <registry>/<team>/day2-demo:1.0.0
curl -sS http://127.0.0.1:8080/healthz
curl -sS http://127.0.0.1:8080/
```

4. Push to the approved registry path if push rights are ready. If the build or push is blocked, keep the pre-built image already named in the overlay and say so.

Check: `curl` to the health endpoint succeeds. If you pushed, the version tag is in the registry.

---

## 3. Deploy and expose (11:00-11:45)

The consultant creates the Application. You read the manifests and watch the Sync.

1. Read `base/app.yaml`. Find requests and limits, probes, non-root, dropped capabilities, the ConfigMap, the Service, and the Ingress.
2. Read `overlay/kustomization.yaml`. Find the one line that sets the image tag (`images[].newTag`) and the one line that sets replicas (`replicas[].count`).
3. Render and review:

```bash
kustomize build overlay
```

4. Watch the Sync holder Sync Application `day2-demo`. Manual sync only.
5. Verify:

```bash
kubectl rollout status deploy/day2-demo -n <namespace> --timeout=120s
kubectl get pods,svc,ingress -n <namespace> -l kvat-lab=true
kubectl get endpointslice -n <namespace> -l kubernetes.io/service-name=day2-demo
kubectl exec -n <namespace> deploy/day2-demo -- wget -T 3 -qO- http://day2-demo
kubectl exec -n <namespace> deploy/day2-demo -- printenv GREETING
```

6. If `<ingress-host>` answers, curl `http://<ingress-host>/`. If it does not, record that and keep the Service check.

Check: two pods Ready, Service has endpoints, wget returns the page, `GREETING` is `hello`. Argo CD shows Synced and Healthy.

---

## 4. Kustomize, branch, pull request, manual Sync (11:55-12:35)

One pair proposes a change. Another pair reviews. Nobody merges their own pull request.

1. Update your clone: `git checkout <git-branch>` and `git pull`.
2. Create a branch: `git checkout -b <your-name>/day2-demo-v2`
3. Edit **one or two lines** in `overlay/kustomization.yaml`:
   - `count: 2` to `count: 3`
   - `demo-version: "1"` to `demo-version: "2"`
4. Render and inspect:

```bash
kustomize build overlay
git diff
```

5. Commit and push:

```bash
git add overlay/kustomization.yaml
git commit -m "Raise day2-demo to 3 replicas and demo-version 2"
git push -u origin <your-name>/day2-demo-v2
```

6. Open a pull request into `<git-branch>`. Another pair reviews the diff (quota, labels, one-line overlay change) and merges.
7. After the merge, Argo CD shows **OutOfSync**. Read the diff. Nothing changes on the cluster until the Sync holder syncs.
8. The Sync holder clicks **Sync** (no prune needed for this change).
9. Verify:

```bash
kubectl rollout status deploy/day2-demo -n <namespace> --timeout=120s
kubectl get pods -n <namespace> -l kvat-lab=true
kubectl get deploy day2-demo -n <namespace> -o jsonpath='{.spec.replicas}{"\n"}'
```

Check: a merged, reviewed pull request; OutOfSync, then manual Sync, then Synced and Healthy; three pods Ready.

If the app does not go OutOfSync after the merge, the Sync holder clicks Refresh in Argo CD.

---

## 5. Drift and rollback (1:00-1:35)

### Rollback by revert

1. On `<git-branch>`, find the merge commit: `git log --oneline -5`
2. Revert it (use the merge commit SHA from the pull request):

```bash
git checkout <git-branch>
git pull
git revert -m 1 <merge-commit-sha>
git push origin <git-branch>
```

If your Git platform reverts through a pull request, open that revert PR, have another pair review it, and merge.

3. Argo CD shows OutOfSync. Read the diff. The Sync holder syncs.
4. Verify replicas are 2 again and `demo-version` is `"1"`:

```bash
kubectl rollout status deploy/day2-demo -n <namespace> --timeout=120s
kubectl get deploy day2-demo -n <namespace> -o jsonpath='{.spec.replicas}{"\n"}'
kubectl get pods -n <namespace> -l app=day2-demo -o jsonpath='{.items[0].metadata.annotations.demo-version}{"\n"}'
```

### Drift

5. The consultant makes one hand edit in `<namespace>` (demo only), for example a replica-count change with `kubectl scale`, or `kubectl edit` of a label. Attendees do not treat this as the fix path.
6. Argo CD shows OutOfSync. Read the diff. Nothing reverts on its own: this app has no selfHeal.
7. The Sync holder syncs. Git's version comes back.

Check: revert merged; OutOfSync, manual Sync, Synced and Healthy; hand edit shown as OutOfSync and put back by Sync.

---

## 6. Troubleshooting: broken Service (1:45-2:15)

The consultant plants one fault **in Git**, then the Sync holder syncs. Suggested plant: copy `exercises/overlay-wrong-port.yaml` over `overlay/kustomization.yaml` (Service `targetPort` 8081). Spare overlays: `exercises/overlay-service-selector.yaml`, `exercises/overlay-missing-limits.yaml`, `exercises/overlay-latest-tag.yaml`.

1. Confirm pods: `kubectl get pods -n <namespace> -l app=day2-demo`
2. Quick card:

```bash
kubectl describe pod -n <namespace> -l app=day2-demo
kubectl logs -n <namespace> deploy/day2-demo --previous
kubectl get events -n <namespace> --sort-by=.metadata.creationTimestamp
kubectl get endpointslice -n <namespace> -l kubernetes.io/service-name=day2-demo
kubectl get svc day2-demo -n <namespace> -o yaml
```

3. Name the fault (wrong port, empty endpoints, missing limits, or `latest` tag).
4. Fix it on a branch and open a pull request. Another pair reviews and merges. The Sync holder syncs.
5. Verify:

```bash
kubectl get endpointslice -n <namespace> -l kubernetes.io/service-name=day2-demo
kubectl exec -n <namespace> deploy/day2-demo -- wget -T 3 -qO- http://day2-demo
```

Do not fix the fault with `kubectl edit` or `kubectl apply`. The next Sync puts Git's version back.

If you have not found the fault after 8 minutes, ask the consultant for the kind of fault (limits, port, or image tag).

Check: fault named; fix merged by pull request; wget succeeds again.

A pod can be `Running` while the URL fails. Look at EndpointSlices and the Service port first.

---

## 7. Map the path to Argo CD (2:15-2:40)

1. Read `argocd/appproject.yaml` and `argocd/application.yaml`. Note: project `training-b`, path `overlay`, destination `<namespace>`, no `syncPolicy.automated`.
2. Read `ci/pipeline-starter.yaml`. The pipeline renders and validates. It does not apply to the cluster.
3. Write the path in one sentence per stage: build, tag, push, change Git, OutOfSync, manual Sync, running.
4. Where does the source of truth live? How do you roll back? Why does CI not need cluster-admin?

---

## 8. Cleanup and debrief (2:40-3:00)

Preferred cleanup is Git plus Sync with Prune, because Argo CD owns the objects.

1. Revert any leftover lab commits on `<git-branch>` so `overlay` matches the starting overlay (2 replicas, `demo-version: "1"`, Service `targetPort` 8080).
2. The Sync holder syncs Application `day2-demo` **with Prune**.
3. Confirm:

```bash
kubectl get all,pvc,cm,ingress,pdb -n <namespace> -l kvat-lab=true
```

If GitOps sign-in failed and objects were applied by hand, or labeled leftovers remain, the consultant resets by label. Dry run first. Never `--all`. Never delete the namespace.

```bash
export RESET_LAB_ALLOWED_CONTEXT="$(kubectl config current-context)"
sh scripts/reset-lab.sh <namespace>
```

The same delete by hand:

```bash
kubectl delete all,pvc,cm,ingress,pdb -l kvat-lab=true -n <namespace> --dry-run=server
# Read the list. It must hold only lab artifacts.
kubectl delete all,pvc,cm,ingress,pdb -l kvat-lab=true -n <namespace>
kubectl get all,pvc,cm,ingress,netpol,resourcequota,limitrange,pdb -n <namespace>
```

After cleanup, expect the baseline plus `kube-root-ca.crt`. Leave the Application and AppProject in place unless the consultant is tearing the lab down. Delete those two Argo CD objects by name only if the consultant asks.

Debrief: write the repo layout, how to add a service, and how to roll back (revert the commit, then manual Sync).

## File list

```
README.md
app/Dockerfile
app/default.conf
app/healthz
app/index.html
base/app.yaml
base/kustomization.yaml
overlay/kustomization.yaml
overlay-training-a/kustomization.yaml
argocd/kustomization.yaml
argocd/appproject.yaml
argocd/application.yaml
argocd/application-training-a.yaml
baseline/00-namespace.yaml
baseline/01-rbac.yaml
baseline/02-resourcequota.yaml
baseline/03-limitrange.yaml
baseline/04-networkpolicy.yaml
exercises/service-wrong-port.yaml
exercises/service-selector.yaml
exercises/overlay-wrong-port.yaml
exercises/overlay-service-selector.yaml
exercises/overlay-missing-limits.yaml
exercises/overlay-latest-tag.yaml
ci/pipeline-starter.yaml
scripts/render.sh
scripts/reset-lab.sh
scripts/validate.sh
```
