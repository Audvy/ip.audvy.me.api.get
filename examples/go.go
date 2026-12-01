package main

import (
	"encoding/json"
	"fmt"
	"log"
	"net/http"
	"time"
)

type IPInfo struct {
	IP        string `json:"ip"`
	IPVersion int    `json:"ipVersion"`
	Location  struct {
		City    *string `json:"city"`
		Region  *string `json:"region"`
		Country *string `json:"country"`
	} `json:"location"`
	Network struct {
		ASN *int64  `json:"asn"`
		ISP *string `json:"isp"`
	} `json:"network"`
}

func orUnknown(s *string) string {
	if s == nil {
		return "unknown"
	}
	return *s
}

func main() {
	client := &http.Client{Timeout: 10 * time.Second}
	resp, err := client.Get("https://ip.audvy.me/api/json")
	if err != nil {
		log.Fatal(err)
	}
	defer resp.Body.Close()
	if resp.StatusCode != http.StatusOK {
		log.Fatalf("HTTP %d", resp.StatusCode)
	}

	var info IPInfo
	if err := json.NewDecoder(resp.Body).Decode(&info); err != nil {
		log.Fatal(err)
	}

	fmt.Printf("IP:       %s (IPv%d)\n", info.IP, info.IPVersion)
	fmt.Printf("Location: %s, %s\n", orUnknown(info.Location.City), orUnknown(info.Location.Country))
	fmt.Printf("ISP:      %s\n", orUnknown(info.Network.ISP))
}
