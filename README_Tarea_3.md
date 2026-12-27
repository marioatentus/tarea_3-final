# Tarea 3 – Mi despliegue CI/CD en Kubernetes (Mario Ramírez)

Aplicación NestJS que expone `GET /` y `GET /lab`. `/lab` devuelve `AMBIENTE`
(leída desde un ConfigMap) y `API_KEY` (leída desde un Secret).

## Nombres usados

| Recurso | Nombre |
|---|---|
| Namespace | `ns-mario-ramirez` |
| Deployment | `app-mario-ramirez` (2 réplicas) |
| Service | `svc-mario-ramirez` (puerto 80 → 3000) |
| ConfigMap | `config-mario-ramirez` (`AMBIENTE`) |
| Secret | `secret-mario-ramirez` (`API_KEY`) |
| Imagen Docker Hub | `marioantonioramirezcaceres/tarea_3-final:mario-ramirez` y `:3.0.0` |
| Imagen GitHub | `ghcr.io/marioatentus/tarea_3-final:mario-ramirez` y `:3.0.0` |
| APP_VERSION | `3.0.0` |
| Pipeline | `Jenkinsfile.Mario-Ramirez` + `agent.yaml` |

## Archivos

- `Dockerfile` y `.dockerignore`: imagen multietapa (node:24 para compilar, node:24-alpine para ejecutar).
- `entrega.yaml`: Namespace, ConfigMap, Secret, Deployment y Service.
- `agent.yaml`: Pod agente de Jenkins (node-tool, buildkit, kubectl-tool).
- `Jenkinsfile.Mario-Ramirez`: stages `install`, `test`, `build`, `push`, `deploy`.
- `evidencias/`: salidas de comandos, capturas y log del pipeline.

## Requisitos previos

- Clúster local Docker Desktop Kubernetes (contexto `docker-desktop`).
- Jenkins en el namespace `jenkins`, con el plugin Kubernetes CLI.
- Secret `regcred-dh` (docker-registry de Docker Hub) en el namespace `jenkins`.
- Credencial de Jenkins `kubernetes-config` (Secret file con el kubeconfig).

## Ejecución manual

```bash
docker build -t tarea_3-final .
docker tag tarea_3-final marioantonioramirezcaceres/tarea_3-final:mario-ramirez
docker push marioantonioramirezcaceres/tarea_3-final:mario-ramirez
kubectl apply -f entrega.yaml
kubectl -n ns-mario-ramirez rollout status deployment/app-mario-ramirez
kubectl port-forward svc/svc-mario-ramirez 8080:80 -n ns-mario-ramirez
curl http://localhost:8080/lab
```

## Ejecución con Jenkins

Multibranch Pipeline `Tarea_3-final-mario-ramirez`, rama `main`, Script Path `Jenkinsfile.Mario-Ramirez`:

1. `install`: `corepack enable` y `pnpm install --frozen-lockfile`.
2. `test`: `pnpm lint` y `pnpm test`.
3. `build`: `pnpm build`.
4. `push`: BuildKit rootless construye la imagen y publica los tags `mario-ramirez` y `3.0.0`.
5. `deploy`: `kubectl apply -f entrega.yaml` y `rollout restart` del Deployment.

Las credenciales no están en el Jenkinsfile: Docker Hub llega por el Secret `regcred-dh`
montado en el Pod agente, y el acceso al clúster por la credencial `kubernetes-config`. 
Se replico ejemplo visto en clases

## Nota de seguridad

El valor de `API_KEY` en `entrega.yaml` es de ejemplo. Una clave real no debe subirse a un repositorio.