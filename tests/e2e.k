import std;
import event_epoll from "..";

fn main() {
    var ep = event_epoll::Epoll { cap: 4, .. };
    let g1 = event_epoll::register_fd(ep, 1, 3); // R|W
    let r = event_epoll::poll_events(ep, 1, g1, 1);
    assert(r.ok && r.ready_mask == 1 && ep.delivered == 1);

    event_epoll::revoke_fd(ep, 1);
    let _ = event_epoll::register_fd(ep, 1, 3); // new registrant gets higher gen
    let stale = event_epoll::poll_events(ep, 1, g1, 1);
    assert(!stale.ok && stale.rc == 2);
    assert(event_epoll::epoll_diagnostic(stale.rc) == "stale generation or unregistered descriptor");
    print("E2E OK");
}
