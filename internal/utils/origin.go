package utils

import (
	"net/url"
	"strings"
)

func NormalizeOrigin(value string) string {
	if strings.HasPrefix(value, "http://") || strings.HasPrefix(value, "https://") {
		return strings.TrimRight(value, "/")
	}
	return "https://" + strings.TrimRight(value, "/")
}

func HostnameFromAddress(value string) string {
	origin := NormalizeOrigin(value)
	parsed, err := url.Parse(origin)
	if err != nil {
		return strings.TrimRight(value, "/")
	}
	return parsed.Hostname()
}
