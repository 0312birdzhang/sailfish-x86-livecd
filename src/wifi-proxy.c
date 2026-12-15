// Only expose the Wi-Fi request socket, never the Ubuntu system bus.
#include <errno.h>
#include <stdio.h>
#include <string.h>
#include <sys/socket.h>
#include <sys/un.h>
#include <systemd/sd-bus.h>
#include <unistd.h>

#define NAME "org.sailfishlive.Wifi"

static int request(sd_bus_message *m, void *data, sd_bus_error *error) {
    (void)data;
    (void)error;
    if (!sd_bus_message_is_method_call(m, NAME, "Request")) return 0;
    const char *json;
    int r = sd_bus_message_read(m, "s", &json);
    if (r < 0) return r;
    if (strlen(json) > 2048 || strchr(json, '\n')) return -EINVAL;
    struct sockaddr_un addr = {.sun_family = AF_UNIX, .sun_path = "/run/sfos-wifi/control"};
    struct timeval timeout = {.tv_sec = 15};
    int fd = socket(AF_UNIX, SOCK_STREAM | SOCK_CLOEXEC, 0);
    if (fd < 0) return -errno;
    setsockopt(fd, SOL_SOCKET, SO_RCVTIMEO, &timeout, sizeof(timeout));
    if (connect(fd, (struct sockaddr *)&addr, sizeof(addr)) < 0 ||
        dprintf(fd, "%s\n", json) < 0) {
        r = -errno;
        close(fd);
        return r;
    }
    FILE *in = fdopen(fd, "r");
    if (!in) { close(fd); return -EIO; }
    char reply[65536];
    r = fgets(reply, sizeof(reply), in) && strchr(reply, '\n')
        ? sd_bus_reply_method_return(m, "s", reply) : -EIO;
    fclose(in);
    return r;
}


int main(void) {
    sd_bus *bus;
    if (sd_bus_open_system(&bus) < 0 ||
        sd_bus_add_object(bus, NULL, "/Wifi", request, NULL) < 0 ||
        sd_bus_request_name(bus, NAME, 0) < 0) return 1;
    for (;;) {
        int r = sd_bus_process(bus, NULL);
        if (r < 0 || (!r && sd_bus_wait(bus, UINT64_MAX) < 0)) return 1;
    }
}
