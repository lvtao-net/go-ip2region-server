# ip2region golang binding makefile
APP_NAME := ip2region-server
BUILD_DIR := build
VERSION := 1.0.0
XDB_FILES := ip2region_v4.xdb ip2region_v6.xdb

.PHONY: all build clean test \
        build-linux-amd64 build-linux-arm64 \
        build-darwin-amd64 build-darwin-arm64 \
        build-windows-amd64 build-windows-arm64 \
        package-linux-amd64 package-linux-arm64 \
        package-darwin-amd64 package-darwin-arm64 \
        package-windows-amd64 package-windows-arm64 \
        package-all

# 默认构建 Linux 平台
all: package-linux-amd64 package-linux-arm64

# 本地构建
build:
	go build -ldflags="-s -w" -o $(APP_NAME)

# ============ 编译目标 ============

build-linux-amd64:
	GOOS=linux GOARCH=amd64 go build -ldflags="-s -w" -o $(BUILD_DIR)/linux-amd64/$(APP_NAME)

build-linux-arm64:
	GOOS=linux GOARCH=arm64 go build -ldflags="-s -w" -o $(BUILD_DIR)/linux-arm64/$(APP_NAME)

build-darwin-amd64:
	GOOS=darwin GOARCH=amd64 go build -ldflags="-s -w" -o $(BUILD_DIR)/darwin-amd64/$(APP_NAME)

build-darwin-arm64:
	GOOS=darwin GOARCH=arm64 go build -ldflags="-s -w" -o $(BUILD_DIR)/darwin-arm64/$(APP_NAME)

build-windows-amd64:
	GOOS=windows GOARCH=amd64 go build -ldflags="-s -w" -o $(BUILD_DIR)/windows-amd64/$(APP_NAME).exe

build-windows-arm64:
	GOOS=windows GOARCH=arm64 go build -ldflags="-s -w" -o $(BUILD_DIR)/windows-arm64/$(APP_NAME).exe

# ============ 打包目标 ============

package-linux-amd64: build-linux-amd64
	cp $(XDB_FILES) $(BUILD_DIR)/linux-amd64/
	cd $(BUILD_DIR) && COPYFILE_DISABLE=1 tar --exclude="._*" -czvf $(APP_NAME)-$(VERSION)-linux-amd64.tar.gz linux-amd64

package-linux-arm64: build-linux-arm64
	cp $(XDB_FILES) $(BUILD_DIR)/linux-arm64/
	cd $(BUILD_DIR) && COPYFILE_DISABLE=1 tar --exclude="._*" -czvf $(APP_NAME)-$(VERSION)-linux-arm64.tar.gz linux-arm64

package-darwin-amd64: build-darwin-amd64
	cp $(XDB_FILES) $(BUILD_DIR)/darwin-amd64/
	cd $(BUILD_DIR) && COPYFILE_DISABLE=1 tar --exclude="._*" -czvf $(APP_NAME)-$(VERSION)-darwin-amd64.tar.gz darwin-amd64

package-darwin-arm64: build-darwin-arm64
	cp $(XDB_FILES) $(BUILD_DIR)/darwin-arm64/
	cd $(BUILD_DIR) && COPYFILE_DISABLE=1 tar --exclude="._*" -czvf $(APP_NAME)-$(VERSION)-darwin-arm64.tar.gz darwin-arm64

package-windows-amd64: build-windows-amd64
	cp $(XDB_FILES) $(BUILD_DIR)/windows-amd64/
	cd $(BUILD_DIR) && zip -r $(APP_NAME)-$(VERSION)-windows-amd64.zip windows-amd64 -x "._*" -x "*.DS_Store"

package-windows-arm64: build-windows-arm64
	cp $(XDB_FILES) $(BUILD_DIR)/windows-arm64/
	cd $(BUILD_DIR) && zip -r $(APP_NAME)-$(VERSION)-windows-arm64.zip windows-arm64 -x "._*" -x "*.DS_Store"

# 打包所有平台
package-all: package-linux-amd64 package-linux-arm64 \
             package-darwin-amd64 package-darwin-arm64 \
             package-windows-amd64 package-windows-arm64

# ============ 其他目标 ============

test:
	go test -v ./...

clean:
	rm -rf $(BUILD_DIR)
	rm -f $(APP_NAME)

# 显示帮助
help:
	@echo "可用目标:"
	@echo "  make build              - 本地编译"
	@echo "  make package-all        - 打包所有平台"
	@echo "  make package-linux-amd64  - 打包 Linux AMD64"
	@echo "  make package-linux-arm64  - 打包 Linux ARM64"
	@echo "  make package-darwin-amd64 - 打包 macOS AMD64"
	@echo "  make package-darwin-arm64 - 打包 macOS ARM64"
	@echo "  make package-windows-amd64 - 打包 Windows AMD64"
	@echo "  make package-windows-arm64 - 打包 Windows ARM64"
	@echo "  make test               - 运行测试"
	@echo "  make clean              - 清理构建文件"
