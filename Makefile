
COMMANDS := gsm
BIN_DIR := bin

.PHONY: build-%
build-%:
	go build -trimpath \
		-ldflags="-s -w -extldflags \"-static\"" \
		-o $(BIN_DIR)/$* ./cmd/$*


build:
	$(MAKE) $(addprefix build-,$(COMMANDS))


.PHONY: prodbuild
prodbuild:
	rm -rf dist
	mkdir -p dist/linux_amd64/$(BIN_DIR) dist/darwin_arm64/$(BIN_DIR)
	@for cmd in $(COMMANDS); do \
		GOOS=linux GOARCH=amd64 go build -trimpath \
			-ldflags="-s -w -extldflags \"-static\"" \
			-o dist/linux_amd64/$(BIN_DIR)/$$cmd ./cmd/$$cmd; \
		GOOS=linux GOARCH=arm64 go build -trimpath \
			-ldflags="-s -w -extldflags \"-static\"" \
			-o dist/linux_arm64/$(BIN_DIR)/$$cmd ./cmd/$$cmd; \
		GOOS=darwin GOARCH=arm64 go build -trimpath \
			-ldflags="-s -w -extldflags \"-static\"" \
			-o dist/darwin_arm64/$(BIN_DIR)/$$cmd ./cmd/$$cmd; \
	done
	tar -czvf dist/aeg-downloader-helm-plugin-linux_amd64.tar.gz -C dist/linux_amd64 .
	tar -czvf dist/aeg-downloader-helm-plugin-linux_arm64.tar.gz -C dist/linux_arm64 .
	tar -czvf dist/aeg-downloader-helm-plugin-darwin_arm64.tar.gz -C dist/darwin_arm64 .