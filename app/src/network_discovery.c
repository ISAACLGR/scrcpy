#include "network_discovery.h"

#include <stdio.h>
#include <stdlib.h>
#include <string.h>

#include "util/log.h"

#ifdef _WIN32
#include <winsock2.h>
#include <iphlpapi.h>
#endif

bool
sc_network_discover(struct sc_discovery_result *out_result) {
    if (!out_result) {
        LOGE("Invalid output parameter");
        return false;
    }

    memset(out_result, 0, sizeof(*out_result));

#ifdef _WIN32
    PMIB_IPNETTABLE pIpNetTable = NULL;
    DWORD dwSize = 0;

    // First call to get the required size
    if (GetIpNetTable(NULL, &dwSize, FALSE) == ERROR_INSUFFICIENT_BUFFER) {
        pIpNetTable = (PMIB_IPNETTABLE)malloc(dwSize);
        if (!pIpNetTable) {
            LOGE("Memory allocation failed for IP net table");
            return false;
        }
    }

    if (GetIpNetTable(pIpNetTable, &dwSize, FALSE) != NO_ERROR) {
        LOGE("GetIpNetTable failed");
        free(pIpNetTable);
        return false;
    }

    size_t count = 0;
    for (DWORD i = 0; i < pIpNetTable->dwNumEntries; i++) {
        PMIB_IPNETROW pRow = &pIpNetTable->table[i];

        // Skip invalid entries
        if (pRow->dwType == MIB_IPNET_TYPE_INVALID) {
            continue;
        }

        // Only consider reachable or stale entries
        if (pRow->dwType != MIB_IPNET_TYPE_DYNAMIC && 
            pRow->dwType != MIB_IPNET_TYPE_STATIC) {
            continue;
        }

        // Skip loopback
        if ((pRow->dwAddr & 0xFF) == 127) {
            continue;
        }

        if (count >= SC_MAX_DISCOVERED_DEVICES) {
            LOGW("Maximum number of devices reached");
            break;
        }

        struct sc_discovered_device *dev = &out_result->devices[count];

        // Convert IP address to string (dwAddr is in network byte order)
        const uint8_t *ip = (const uint8_t *) &pRow->dwAddr;
        snprintf(dev->ip_address, sizeof(dev->ip_address), "%u.%u.%u.%u",
                 ip[0], ip[1], ip[2], ip[3]);

        // Convert MAC address to string
        snprintf(dev->mac_address, sizeof(dev->mac_address),
                 "%02X:%02X:%02X:%02X:%02X:%02X",
                 pRow->physAddr[0], pRow->physAddr[1], pRow->physAddr[2],
                 pRow->physAddr[3], pRow->physAddr[4], pRow->physAddr[5]);

        dev->reachable = (pRow->dwType == MIB_IPNET_TYPE_DYNAMIC);
        count++;
    }

    free(pIpNetTable);
    out_result->count = count;

#else
    // Linux/macOS implementation
    FILE *fp = fopen("/proc/net/arp", "r");
    if (!fp) {
        LOGE("Failed to open /proc/net/arp");
        return false;
    }

    char line[256];
    size_t count = 0;

    // Skip header line
    if (!fgets(line, sizeof(line), fp)) {
        fclose(fp);
        return false;
    }

    while (fgets(line, sizeof(line), fp) && count < SC_MAX_DISCOVERED_DEVICES) {
        // Columns: IP address, HW type, Flags, HW address, Mask, Device
        char ip[16], hw[18], mask[16], dev[16];
        unsigned type, flags;

        if (sscanf(line, "%15s %x %x %17s %15s %15s",
                   ip, &type, &flags, hw, mask, dev) != 6) {
            continue;
        }
        (void) type;

        // Skip incomplete entries (00:00:00:00:00:00)
        if (strcmp(hw, "00:00:00:00:00:00") == 0) {
            continue;
        }

        struct sc_discovered_device *d = &out_result->devices[count];
        strncpy(d->ip_address, ip, sizeof(d->ip_address) - 1);
        d->ip_address[sizeof(d->ip_address) - 1] = '\0';
        strncpy(d->mac_address, hw, sizeof(d->mac_address) - 1);
        d->mac_address[sizeof(d->mac_address) - 1] = '\0';
        d->reachable = (flags & 0x02) != 0; // Check if reachable
        count++;
    }

    fclose(fp);
    out_result->count = count;
#endif

    LOGI("Discovered %zu devices on the network", out_result->count);
    return true;
}

void
sc_network_discovery_print(const struct sc_discovery_result *result) {
    if (!result) {
        return;
    }

    printf("\n=== Discovered Devices on Local Network ===\n\n");

    if (result->count == 0) {
        printf("No devices found.\n");
        return;
    }

    printf("%-4s %-15s %-18s %s\n", "No.", "IP Address", "MAC Address", "Status");
    printf("---- --------------- ------------------ --------\n");

    for (size_t i = 0; i < result->count; i++) {
        const struct sc_discovered_device *dev = &result->devices[i];
        printf("%-4zu %-15s %-18s %s\n",
               i + 1,
               dev->ip_address,
               dev->mac_address,
               dev->reachable ? "Reachable" : "Stale");
    }

    printf("\n");
}
