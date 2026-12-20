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
    assert(event_epoll::epoll_diagnostic(99) == "no interest bits matched");
    let e1 = event_epoll::poll_events(ep, -1, 1, 1);
    assert(!e1.ok && e1.rc == 1);
    let g2 = event_epoll::register_fd(ep, 2, 1);
    let e3 = event_epoll::poll_events(ep, 2, g2, 2);
    assert(!e3.ok && e3.rc == 3);
    print("E2E OK");
}
