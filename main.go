package main

import (
	"encoding/json"
	"fmt"
	"log"
	"net"
	"net/http"
	"os"
	"path/filepath"
	"strings"

	"github.com/lionsoul2014/ip2region/binding/golang/service"
)

var ip2region *service.Ip2Region

type Response struct {
	IP     string `json:"ip"`
	MyIP   string `json:"myIp"`
	Result string `json:"result"`
}

func formatResult(raw string) string {
	parts := strings.Split(raw, "|")
	var result []string
	for _, part := range parts {
		if part != "0" && part != "" {
			result = append(result, part)
		}
	}
	if len(result) == 0 {
		return "未知"
	}
	if len(result) > 1 && len(result[len(result)-1]) == 2 {
		result = result[:len(result)-1]
	}
	return strings.Join(result, " ")
}

func getXdbPath(fileName string) (string, error) {
	execPath, err := os.Executable()
	if err != nil {
		return "", fmt.Errorf("failed to get executable: %w", err)
	}

	xdbPath := filepath.Join(filepath.Dir(execPath), fileName)
	if _, err := os.Stat(xdbPath); err == nil {
		return xdbPath, nil
	}

	xdbPath = filepath.Join(".", fileName)
	if _, err := os.Stat(xdbPath); err == nil {
		return xdbPath, nil
	}

	return "", fmt.Errorf("xdb file not found: %s", fileName)
}

func getRealIP(r *http.Request) string {
	if xff := r.Header.Get("X-Forwarded-For"); xff != "" {
		ips := strings.Split(xff, ",")
		if len(ips) > 0 {
			return strings.TrimSpace(ips[0])
		}
	}

	if xri := r.Header.Get("X-Real-IP"); xri != "" {
		return strings.TrimSpace(xri)
	}

	ip, _, err := net.SplitHostPort(r.RemoteAddr)
	if err != nil {
		return r.RemoteAddr
	}
	return ip
}

func ipHandler(w http.ResponseWriter, r *http.Request) {
	w.Header().Set("Content-Type", "application/json; charset=utf-8")

	queryIP := r.URL.Query().Get("ip")
	myIP := getRealIP(r)

	if queryIP == "" {
		queryIP = myIP
	}

	result, err := ip2region.SearchByStr(queryIP)
	if err != nil {
		w.WriteHeader(http.StatusBadRequest)
		json.NewEncoder(w).Encode(map[string]string{
			"error": err.Error(),
		})
		return
	}

	resp := Response{
		IP:     queryIP,
		MyIP:   myIP,
		Result: formatResult(result),
	}

	w.WriteHeader(http.StatusOK)
	json.NewEncoder(w).Encode(resp)
}

func main() {
	var err error

	v4DbPath, err := getXdbPath("ip2region_v4.xdb")
	if err != nil {
		log.Printf("Warning: v4 xdb not found: %v", err)
	}

	v6DbPath, err := getXdbPath("ip2region_v6.xdb")
	if err != nil {
		log.Printf("Warning: v6 xdb not found: %v", err)
	}

	if v4DbPath == "" && v6DbPath == "" {
		log.Fatal("No xdb database files found!")
	}

	ip2region, err = service.NewIp2RegionWithPath(v4DbPath, v6DbPath)
	if err != nil {
		log.Fatalf("Failed to create ip2region service: %v", err)
	}
	defer ip2region.Close()

	http.HandleFunc("/", ipHandler)

	addr := ":10011"
	log.Printf("IP2Region HTTP Server starting on %s", addr)
	log.Printf("V4 DB: %s", v4DbPath)
	log.Printf("V6 DB: %s", v6DbPath)

	if err := http.ListenAndServe(addr, nil); err != nil {
		log.Fatalf("Server failed: %v", err)
	}
}
