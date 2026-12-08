# Pirtch iOS helpers.
ENDPOINTS_FILE ?= Endpoints.xcconfig

.PHONY: configure-endpoints check-endpoints

# Set endpoints: make configure-endpoints PIRTCH_DEFAULT_SERVER=pirtch.example EXT_SERVER_DIRECTORY_URL=https://dir.example/
# (INTERACTIVE=1 prompts for each key). Always finishes with a warn-only DNS/TCP/HTTP check.
configure-endpoints:
	@bash tools/endpoints/configure-endpoints.sh $(ENDPOINTS_FILE)

check-endpoints:
	@bash tools/endpoints/configure-endpoints.sh $(ENDPOINTS_FILE)
