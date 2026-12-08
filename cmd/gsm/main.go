package main

import (
	"context"
	"crypto/sha256"
	"fmt"
	"hash/crc32"
	"log"
	"os"
	"strings"

	secretmanager "cloud.google.com/go/secretmanager/apiv1"
	"cloud.google.com/go/secretmanager/apiv1/secretmanagerpb"
)

const ARG_EXAMPLE = "./gsm certFile keyFile caFile gsm://projects/{project_number}/secrets/{secret_name}/versions/{version}"

// NOTE: helm invoke scheme: './gsm certFile keyFile caFile fullURL'
func main() {
	secretUrl := getSecretPath()

	data := getSecretByFileSystemCache(secretUrl)
	if data != nil {
		fmt.Print(string(data))
		return
	}

	data = getSecretByAPI(secretUrl)
	fmt.Print(string(data))
	setSecretToFileSystemCache(secretUrl, data)
}

func getSecretByFileSystemCache(secretUrl string) []byte {
	cacheDir := os.Getenv("GSM_PLUGIN_CACHE")
	if cacheDir == "" {
		return nil
	}

	cachePath := fmt.Sprintf("%s/%x", cacheDir, sha256.Sum256([]byte(secretUrl)))
	data, err := os.ReadFile(cachePath)
	if err != nil {
		return nil
	}
	return data
}

func setSecretToFileSystemCache(secretUrl string, data []byte) {
	cacheDir := os.Getenv("GSM_PLUGIN_CACHE")
	if cacheDir == "" {
		return
	}

	cachePath := fmt.Sprintf("%s/%x", cacheDir, sha256.Sum256([]byte(secretUrl)))
	err := os.WriteFile(cachePath, data, 0600)
	if err != nil {
		fmt.Fprintln(os.Stderr, "Error: failed to write cache file: "+cachePath)
	}
}

func getSecretByAPI(secretUrl string) []byte {
	ctx := context.Background()
	// We are using the REST client instead of gRPC client because
	// the fucking Netscope will hack the SSL Certificates and cause error.
	client, err := secretmanager.NewRESTClient(ctx)
	if err != nil {
		log.Fatalf("failed to setup client: %v", err)
	}
	defer client.Close()

	// Build the request.
	req := &secretmanagerpb.AccessSecretVersionRequest{
		Name: secretUrl,
	}

	// Call the API.
	result, err := client.AccessSecretVersion(ctx, req)
	if err != nil {
		fmt.Fprintln(os.Stderr, "Error: failed to access secret version: "+secretUrl)
		fmt.Fprintln(os.Stderr, "Error: ", err)
		os.Exit(1)
	}

	// Verify the data checksum.
	crc32c := crc32.MakeTable(crc32.Castagnoli)
	checksum := int64(crc32.Checksum(result.Payload.Data, crc32c))
	if checksum != *result.Payload.DataCrc32C {
		fmt.Fprintln(os.Stderr, "Error: Data corruption detected.")
		os.Exit(1)
	}
	return result.Payload.Data
}

func getSecretPath() string {
	args := os.Args
	if len(args) != 5 {
		fmt.Fprintln(os.Stderr, "Error: expected 5 arguments: "+ARG_EXAMPLE)
		os.Exit(1)
	}

	path := args[4]
	if path[:6] != "gsm://" {
		fmt.Fprintln(os.Stderr, "Error: invalid scheme, expected: "+ARG_EXAMPLE)
		os.Exit(1)
	}

	parts := strings.Split(path[6:], "/")
	if len(parts) != 6 {
		fmt.Fprintln(os.Stderr, "Error: invalid secret format: "+ARG_EXAMPLE)
		os.Exit(1)
	}
	if parts[0] != "projects" || parts[2] != "secrets" || parts[4] != "versions" {
		fmt.Fprintln(os.Stderr, parts[4])
		fmt.Fprintln(os.Stderr, "Error: invalid secret format: "+ARG_EXAMPLE)
		os.Exit(1)
	}
	return path[6:]
}
