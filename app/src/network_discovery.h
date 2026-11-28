#ifndef SC_NETWORK_DISCOVERY_H
#define SC_NETWORK_DISCOVERY_H

#include "common.h"

#include <stdbool.h>
#include <stdint.h>

#define SC_MAX_DISCOVERED_DEVICES 256

struct sc_discovered_device {
    char ip_address[16]; // xxx.xxx.xxx.xxx
    char mac_address[18]; // xx:xx:xx:xx:xx:xx
    bool reachable;
};

struct sc_discovery_result {
    struct sc_discovered_device devices[SC_MAX_DISCOVERED_DEVICES];
    size_t count;
};

/**
 * Discover devices on the local network
 *
 * This scans the ARP table to find reachable devices on the local network.
 * On Windows, it uses GetIpNetTable API.
 * On Linux, it reads /proc/net/arp.
 * On macOS, it uses arp -an command.
 *
 * @param out_result pointer to store the discovery results
 * @return true on success, false on error
 */
bool
sc_network_discover(struct sc_discovery_result *out_result);

/**
 * Print discovered devices to stdout
 *
 * @param result the discovery result to print
 */
void
sc_network_discovery_print(const struct sc_discovery_result *result);

#endif
