# PowerAuth demo Helm chart

This chart installs the PowerAuth test server on Kubernetes, together with everything it needs:

| Component | Purpose |
| --- | --- |
| Test server | Emulates the mobile SDK and provides an API for testing |
| Enrollment server | Public API for the mobile SDK |
| PowerAuth server | Backend |
| PostgreSQL | Database shared by all components |

> **Warning:** This chart is for demo purposes only. The test server API has no authentication, so do not expose it to untrusted networks.

## Prerequisites

- A Kubernetes cluster, with `kubectl` configured to access it
- Helm 3
- About 2 GiB of memory available for pods
- A default storage class, or one set in `postgresql.storage.storageClassName`

On Amazon EKS, PostgreSQL storage also needs a volume provisioner, such as the Amazon EBS CSI driver. New EKS clusters may not have a default storage class.

## Installation

Run this from the root of the repository:

```sh
helm install powerauth . --namespace powerauth --create-namespace --wait --timeout 10m
```

The components start one after another, so the first start can take several minutes. To watch the progress:

```sh
kubectl --namespace powerauth get pods --watch
```

## Access

By default, the test server is available only inside the cluster. Forward its port to your computer:

```sh
kubectl --namespace powerauth port-forward service/powerauth-test-server 8080:8080
```

Then open:

- Home page: <http://localhost:8080/powerauth-test-server/>
- Swagger UI: <http://localhost:8080/powerauth-test-server/swagger-ui/index.html>

To make it available from outside the cluster, set `testServer.service.type` to `LoadBalancer` or enable `testServer.ingress`. Restrict who can access it, because the API has no authentication.

## Configuration

Put your changes in a separate file, for example `my-values.yaml`:

```yaml
testServer:
  ingress:
    enabled: true
    className: nginx
    host: powerauth.example.com
    tlsSecretName: powerauth-tls
```

Add `--values my-values.yaml` to the `helm install` or `helm upgrade` command to use it.

The most common settings:

| Key | Default | Description |
| --- | --- | --- |
| `testServer.service.type` | `ClusterIP` | Service type of the test server |
| `testServer.ingress.enabled` | `false` | Creates an Ingress for the test server |
| `postgresql.enabled` | `true` | Installs PostgreSQL in the cluster |
| `postgresql.storage.size` | `1Gi` | Size of the database volume |
| `postgresql.storage.storageClassName` | `""` | Storage class, empty for the cluster default |
| `database.externalUrl` | `""` | JDBC URL, required when `postgresql.enabled` is `false` |
| `secrets.existingSecret` | `""` | Existing secret with the keys `database-password` and `encryption-key` |
| `networkPolicy.enabled` | `true` | Allows connections to the internal components only from pods of this release |

See [values.yaml](values.yaml) for all settings.

### Secrets

The database password and the encryption key are generated during the first installation and kept on upgrades. Back up the secret: data in the database cannot be read without the encryption key.

## Upgrade

```sh
helm upgrade powerauth . --namespace powerauth --wait --timeout 10m
```

## Uninstallation

```sh
helm uninstall powerauth --namespace powerauth
```

The generated secret and the database volume are kept, so you can install the chart again without losing data. To **permanently delete** them as well:

```sh
kubectl --namespace powerauth delete pvc data-powerauth-db-0
kubectl --namespace powerauth delete secret powerauth
```
