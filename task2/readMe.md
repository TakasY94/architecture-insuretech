# Задание 2. 

## Часть 1 — динамическое масштабирование на основе утилизации памяти с помощью Horizontal Pod Autoscaler (HPA) в Minikube.

### Команды

```bash
cd scaletestapp
docker build -t scaletestapp:local .
```


1. Запуск Minikube и активация metrics-server

```bash
minikube start
minikube addons enable metrics-server
```

2. Манифест Deployment 
```bash
kubectl apply -f deployment.yaml
```

3. Манифест Service 

```bash
kubectl apply -f service.yaml
```

Получение URL для нагрузки:
```bash
minikube service scaletestapp-service --url
```

4. Манифест Horizontal Pod Autoscaler (файл: `hpa-memory.yaml`)

```bash
kubectl apply -f hpa-memory.yaml
```

### Проверка и генерация нагрузки

Запуск Locust :
```bash
pip install locust              
locust
```
1. С малой нагрузкой
![До нагрузки](part1/with_low_pressure.png)

2. С большей нагрузкой
![С нагрузой](part1/under_pressure.png)
Видно что дополнительная пода автоматически создалась

3. Locust
![alt text](part1/locust.png)


# Задание 2. Часть 2 — динамическое масштабирование на основе RPS

1. Установка Prometheus

Prometheus установлен с помощью kube-prometheus-stack:

```bash
helm repo add prometheus-community https://prometheus-community.github.io/helm-charts
helm repo update
helm install prometheus prometheus-community/kube-prometheus-stack --namespace monitoring --create-namespace --set prometheus.prometheusSpec.serviceMonitorSelectorNilUsesHelmValues=false
kubectl apply -f ./part2/servicemonitor.yaml
helm install prometheus-adapter prometheus-community/prometheus-adapter --namespace monitoring --create-namespace -f ./part2/prometheus-values.yaml
```

2. Манифест Deployment 
```bash
kubectl apply -f ./part2/deployment_metrics.yaml
```

### Проверка и генерация нагрузки
1. Состояние HPA правила 
![hpa](part2/hpa_pressure.png)

2. Kuber под нагрузкой
![kuber](part2/under_pressure.png)

3. Locust 
![locust](part2/locust.png)


На скриншотах видно что кластер автоматически, реагируя на метрику RPS, увеличивает количество под