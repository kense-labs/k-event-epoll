namespace event_epoll_core;

import std;

inline fn fd_valid(fd: i64, cap: i64) -> bool {
    return fd >= 0 && fd < cap && fd < 8;
}
