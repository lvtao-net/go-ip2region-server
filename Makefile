# ip2region golang binding makefile
APP_NAME := ip2region-server
BUILD_DIR := build
VERSION := 1.0.0

.PHONY: all build build-linux-amd64 build-linux-arm64 build-darwin-amd64 build-darwin-arm64 package test clean

all: build-linux-amd64 build-linux-arm64

build:
	go build -o $(APP_NAME)

build-linux-amd64:
	GOOS=linux GOARCH=amd64 go build -ldflags="-s -w" -o $(BUILD_DIR)/linux-amd64/$(APP_NAME)

build-linux-arm64:
	GOOS=linux GOARCH=arm64 go build -ldflags="-s -w" -o $(BUILD_DIR)/linux-arm64/$(APP_NAME)

build-darwin-amd64:
	GOOS=darwin GOARCH=amd64 go build -ldflags="-s -w" -o $(BUILD_DIR)/darwin-amd64/$(APP_NAME)

build-darwin-arm64:
	GOOS=darwin GOARCH=arm64 go build -ldflags="-s -w" -o $(BUILD_DIR)/darwin-arm64/$(APP_NAME)

package-linux-amd64: build-linux-amd64
	mkdir -p $(BUILD_DIR)/linux-amd64
	cp ip2region_v4.xdb ip2region_v6.xdb $(BUILD_DIR)/linux-amd64/
	cd $(BUILD_DIR) && tar -czvf $(APP_NAME)-$(VERSION)-linux-amd64.tar.gz linux-amd64

package-linux-arm64: build-linux-arm64
	mkdir -p $(BUILD_DIR)/linux-arm64
	cp ip2region_v4.xdb ip2region_v6.xdb $(BUILD_DIR)/linux-arm64/
	cd $(BUILD_DIR) && tar -czvf $(APP_NAME)-$(VERSION)-linux-arm64.tar.gz linux-arm64

package: package-linux-amd64 package-linux-arm64

test:
	go test -v ./...

clean:
	rm -rf $(BUILD_DIR)
	rm -f $(APP_NAME)
