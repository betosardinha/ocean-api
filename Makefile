COMPOSE=docker compose -f compose.dev.yml

# Container

.PHONY: build
build:
	$(COMPOSE) build

.PHONY: clean
clean:
	$(COMPOSE) down -v

# Quality

.PHONY: test
test:
	$(COMPOSE) run --rm gem

.PHONY: spec
spec:
	$(COMPOSE) run --rm gem bundle exec rspec

.PHONY: lint
lint:
	$(COMPOSE) run --rm gem bundle exec rubocop

.PHONY: console
console:
	$(COMPOSE) run --rm gem bin/console
