/* C with libcurl + cJSON:  cc ip.c -lcurl -lcjson */
#include <stdio.h>
#include <stdlib.h>
#include <string.h>
#include <curl/curl.h>
#include <cjson/cJSON.h>

typedef struct { char *data; size_t size; } Buffer;

static size_t on_data(char *chunk, size_t size, size_t nmemb, void *userp) {
    size_t n = size * nmemb;
    Buffer *buf = userp;
    char *grown = realloc(buf->data, buf->size + n + 1);
    if (!grown) return 0;
    buf->data = grown;
    memcpy(buf->data + buf->size, chunk, n);
    buf->size += n;
    buf->data[buf->size] = '\0';
    return n;
}

static const char *text(const cJSON *obj, const char *key) {
    const cJSON *item = cJSON_GetObjectItemCaseSensitive(obj, key);
    return cJSON_IsString(item) ? item->valuestring : "unknown";
}

int main(void) {
    Buffer buf = {0};
    CURL *curl = curl_easy_init();
    if (!curl) return 1;

    curl_easy_setopt(curl, CURLOPT_URL, "https://ip.audvy.me/api/json");
    curl_easy_setopt(curl, CURLOPT_WRITEFUNCTION, on_data);
    curl_easy_setopt(curl, CURLOPT_WRITEDATA, &buf);
    curl_easy_setopt(curl, CURLOPT_TIMEOUT, 10L);
    curl_easy_setopt(curl, CURLOPT_FAILONERROR, 1L);
    CURLcode rc = curl_easy_perform(curl);
    curl_easy_cleanup(curl);
    if (rc != CURLE_OK) {
        fprintf(stderr, "Request failed: %s\n", curl_easy_strerror(rc));
        free(buf.data);
        return 1;
    }

    cJSON *info = cJSON_Parse(buf.data);
    free(buf.data);
    if (!info) {
        fprintf(stderr, "Invalid JSON\n");
        return 1;
    }

    const cJSON *location = cJSON_GetObjectItemCaseSensitive(info, "location");
    const cJSON *network = cJSON_GetObjectItemCaseSensitive(info, "network");
    printf("IP:       %s\n", text(info, "ip"));
    printf("Location: %s, %s\n", text(location, "city"), text(location, "country"));
    printf("ISP:      %s\n", text(network, "isp"));

    cJSON_Delete(info);
    return 0;
}
