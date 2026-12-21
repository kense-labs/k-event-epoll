namespace event_epoll;

import std;
import .internal.event_epoll_core;

struct Epoll {
    cap:       i64    = 4,
    active:    i64[8] = [0; 8],
    masks:     i64[8] = [0; 8],
    gens:      i64[8] = [0; 8],
    delivered: i64    = 0,
}

struct PollEvent {
    ok:         bool = false,
    rc:         i64  = 0,
    fd:         i64  = -1,
    ready_mask: i64  = 0,
}

inline fn epoll_diagnostic(rc: i64) -> const u8[:] {
    if rc == 0 { return "ok"; }
    if rc == 1 { return "invalid descriptor or event mask"; }
    if rc == 2 { return "stale generation or unregistered descriptor"; }
    return "no interest bits matched";
}

inline fn register_fd(ep: Epoll&, fd: i64, mask: i64) -> i64 {
    if !event_epoll_core::fd_valid(fd, ep.cap) || mask <= 0 { return -1; }
    let idx = fd & 7;
    ep.active[idx] = 1;
    ep.masks[idx] = mask;
    ep.gens[idx] += 1;
    return ep.gens[idx];
}

inline fn revoke_fd(ep: Epoll&, fd: i64) {
    if event_epoll_core::fd_valid(fd, ep.cap) {
        let idx = fd & 7;
        ep.active[idx] = 0;
        ep.gens[idx] += 1;
    }
}

inline fn poll_events(ep: Epoll&, fd: i64, event_gen: i64, revents: i64) -> PollEvent {
    if !event_epoll_core::fd_valid(fd, ep.cap) || revents <= 0 {
        return PollEvent { ok: false, rc: 1, .. };
    }
    if ep.active[fd] == 0 || ep.gens[fd] != event_gen {
        return PollEvent { ok: false, rc: 2, .. };
    }
    let matched = ep.masks[(fd) & 7] & revents;
    if matched == 0 {
        return PollEvent { ok: false, rc: 3, .. };
    }
    ep.delivered += 1;
    return PollEvent { ok: true, rc: 0, fd: fd, ready_mask: matched };
}
