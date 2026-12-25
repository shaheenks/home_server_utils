SERVE_PORT := 8080

.PHONY: serve

serve:
	@echo "Serving the home page at http://localhost:$(SERVE_PORT)"
	python3 -m http.server $(SERVE_PORT) --directory home
