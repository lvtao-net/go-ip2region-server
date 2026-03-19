# IP2Region HTTP 服务

基于 [ip2region](https://github.com/lionsoul2014/ip2region) 的轻量级 IP 地址查询 HTTP 服务，支持 IPv4 和 IPv6 地址的地理位置查询。

## 功能特性

- 支持 IPv4 和 IPv6 地址查询
- 自动获取客户端真实 IP（支持代理环境）
- RESTful API 接口，返回 JSON 格式数据
- 轻量级、高性能
- 支持三种缓存策略：文件查询、VectorIndex 缓存、全内存缓存

## 项目结构

```
.
├── main.go              # HTTP 服务主程序
├── service/             # ip2region 查询服务封装
├── xdb/                 # xdb 数据库查询底层实现
├── ip2region_v4.xdb     # IPv4 地址数据库
├── ip2region_v6.xdb     # IPv6 地址数据库
├── Makefile             # 编译配置
└── go.mod               # Go 模块定义
```

## 编译

```bash
make
```

编译完成后会生成 `ip2region-server` 可执行文件。

## 运行

```bash
./ip2region-server
```

服务默认监听 `10011` 端口。

## API 接口

### 查询 IP 地址

**请求**

```
GET /?ip={ip_address}
```

**参数**

| 参数 | 必填 | 说明 |
|------|------|------|
| ip | 否 | 要查询的 IP 地址，不传则查询客户端 IP |

**响应**

```json
{
  "ip": "8.8.8.8",
  "myIp": "192.168.1.100",
  "result": "美国 加利福尼亚州 圣克拉拉 Google"
}
```

**字段说明**

| 字段 | 说明 |
|------|------|
| ip | 查询的 IP 地址 |
| myIp | 客户端真实 IP |
| result | 地理位置信息，格式：国家/地区 省份 城市 运营商 |

## 使用示例

### 查询指定 IP

```bash
curl "http://localhost:10011/?ip=8.8.8.8"
```

### 查询客户端 IP

```bash
curl "http://localhost:10011/"
```

### 查询 IPv6 地址

```bash
curl "http://localhost:10011/?ip=240e:3b7:3272:d8d0:db09:c067:8d59:539e"
```

## 返回数据格式化说明

原始 ip2region 返回格式为：`国家|区域|省份|城市|ISP`

服务会自动过滤无效字段（`0` 和空值），并去除末尾的国家代码，输出更友好的格式。

例如：
- 原始：`中国|广东省|深圳市|电信|CN`
- 格式化后：`中国 广东省 深圳市 电信`

## 注意事项

1. 确保 `ip2region_v4.xdb` 和 `ip2region_v6.xdb` 文件与可执行文件在同一目录，或在当前工作目录下
2. 服务支持从 `X-Forwarded-For` 和 `X-Real-IP` 头获取客户端真实 IP
3. 默认使用 VectorIndex 缓存策略，在性能和内存占用之间取得平衡

## 依赖

- [ip2region](https://github.com/lionsoul2014/ip2region) - IP 地址定位库
- [go-homedir](https://github.com/mitchellh/go-homedir) - 跨平台主目录获取

## 许可证

本项目基于 ip2region 项目，遵循 Apache-2.0 许可证。
