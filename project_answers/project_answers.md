1. Код backend сервера (бажано, щоб код передавав IP адресу пода)

./app/app.py

2. Код Dockerfile

./app/Dockerfile

3. Код GitHub або GitLab пайплайну (дивлячись, який вибрали для автоматизації, за власним бажанням)

.github/workflows/deploy-eks-infrastructure.yml

4. Код створення кластера, nginx controller, etc.

/terraform/terraform_network/environments/dev
./terraform/terraform_eks/environments/dev
./terrafor/terraform_eks_cluster_setup/environments/dev

5. Код підняття ArgoCD

./cluster-setup/argo-cd/tchibo-app.yaml

6. Код маніфестів

./app/k8s/app

7. Скріни роботи кластера, неймспейсів, роботи ArgoCD, конфірурації ArgoCD, зміни імеджів в Docker Hub, etc.

