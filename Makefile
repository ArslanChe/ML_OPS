.PHONY: run-k8s run-k8s-build run-k8s-deploy run-clearml stop-all

run-k8s: run-k8s-build run-clearml run-k8s-deploy
	kubectl get pods
	kubectl get pods -n clearml

run-k8s-build:
	docker build -t ml-api:latest .
	docker build -t ml-dashboard:latest -f Dockerfile.dashboard .
	minikube image load ml-api:latest
	minikube image load ml-dashboard:latest

run-k8s-deploy:
	kubectl apply -f k8s/dvc-persistent-storage.yaml
	kubectl apply -f k8s/minio.yaml
	kubectl apply -f k8s/clearml-ml-api-secret.yaml
	kubectl apply -f k8s/clearml-config.yaml
	kubectl apply -f k8s/api-deployment.yaml
	kubectl apply -f k8s/dashboard-deployment.yaml
	kubectl wait --for=condition=ready pod -l app=ml-api --timeout=180s
	kubectl wait --for=condition=ready pod -l app=ml-dashboard --timeout=180s

run-clearml:
	kubectl get namespace clearml >/dev/null 2>&1 || kubectl create namespace clearml
	kubectl apply -f k8s/clearml-secure-configmap.yaml -n clearml
	kubectl apply -f k8s/clearml-config.yaml -n clearml
	kubectl apply -f k8s/clearml-apiserver-alias.yaml -n clearml
	kubectl apply -f k8s/clearml-fileserver-alias.yaml -n clearml
	kubectl apply -f k8s/clearml-deploy.yaml
	kubectl wait --for=condition=ready pod -n clearml --all --timeout=300s

stop-all:
	kubectl delete -f k8s/dashboard-deployment.yaml --ignore-not-found
	kubectl delete -f k8s/api-deployment.yaml --ignore-not-found
	kubectl delete -f k8s/clearml-config.yaml --ignore-not-found
	kubectl delete -f k8s/clearml-ml-api-secret.yaml --ignore-not-found
	kubectl delete -f k8s/minio.yaml --ignore-not-found
	kubectl delete -f k8s/dvc-persistent-storage.yaml --ignore-not-found
	kubectl delete -f k8s/clearml-deploy.yaml --ignore-not-found || true
	kubectl delete -f k8s/clearml-fileserver-alias.yaml -n clearml --ignore-not-found || true
	kubectl delete -f k8s/clearml-apiserver-alias.yaml -n clearml --ignore-not-found || true
	kubectl delete -f k8s/clearml-config.yaml -n clearml --ignore-not-found || true
	kubectl delete -f k8s/clearml-secure-configmap.yaml -n clearml --ignore-not-found || true

lint:
	ruff check llm_proxy scripts plans AGENTS.md API.md CHANGELOG.md

format:
	black llm_proxy scripts

test:
	bash scripts/smoke_test.sh