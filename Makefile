.PHONY: format gen-openapi lint test

TSP_SPEC_DIR := ./spec
OGEN_INPUT := openapi/schema/openapi.yaml
OGEN_TARGET := handler/generated


format:
	cd $(TSP_SPEC_DIR) && npm run format
	go fmt ./...

gen-openapi:
	cd $(TSP_SPEC_DIR) && rm -f $(OGEN_TARGET) && npm run compile
	@echo "OpenAPI generated at: $(OGEN_INPUT)"
	go tool ogen --config .ogen.server.yml --target $(OGEN_TARGET) --clean $(OGEN_INPUT)
	@echo "Handler generated at: $(OGEN_TARGET) ..."

lint:
	go tool golangci-lint run --config=.golangci.yaml

test:
	go test ./...
