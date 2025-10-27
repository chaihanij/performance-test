
run-influxdb-grafana:
	@echo "Starting InfluxDB and Grafana using Docker Compose..."
	docker-compose -f docker-compose.yml up -d influxdb grafana

run-k6:
	@echo "Running k6 performance tests..."
	docker compose run --rm -e K6_OUT=influxdb=http://influxdb:8086/k6	k6 run /scripts/test.js

cleanup:
	@echo "Stopping and removing InfluxDB and Grafana containers..."
	docker compose -f docker-compose.yml down --volume
	@echo "Removing k6 Docker container..."
	docker compose rm -f
