SERVE_DIR  := public
SERVE_PORT := 8080

.DEFAULT_GOAL := help

.PHONY: help serve publish

help:
	@echo "Usage: make <target>"
	@echo ""
	@echo "  serve               Serve the dashboard locally at http://localhost:$(SERVE_PORT)"
	@echo "                        Override port: make serve SERVE_PORT=9000"
	@echo "  publish             Deploy the dashboard (public/) to Cloudflare Workers"
	@echo ""

serve:
	@echo "Serving $(SERVE_DIR) at http://localhost:$(SERVE_PORT)"
	python3 -m http.server $(SERVE_PORT) --directory $(SERVE_DIR)

publish:
	npx wrangler deploy
