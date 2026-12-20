import std;
import event_epoll from "..";

fn law(index: i64, expected: bool, actual: bool, post: bool) {
    print(index, " ", if expected { 1 } else { 0 }, " ", if actual { 1 } else { 0 }, " ", if post { 1 } else { 0 });
}

fn main() {
    var idx: i64 = 0;
    for reg in 0..2 {
        for rev in 0..2 {
            for ev_gen in 1..3 {
                for revents in 1..4 {
                    var ep = event_epoll::Epoll { cap: 4, .. };
                    var g: i64 = 0;
                    if reg == 1 { g = event_epoll::register_fd(ep, 0, 1); }
                    if rev == 1 { event_epoll::revoke_fd(ep, 0); let _ = event_epoll::register_fd(ep, 0, 1); }
                    let cur_gen = ep.gens[0];
                    let active = ep.active[0] == 1;
                    let matched = 1 & revents;
                    let exp = active && cur_gen == ev_gen && matched != 0;
                    let r = event_epoll::poll_events(ep, 0, ev_gen, revents);
                    let post = if exp { r.rc == 0 && r.ready_mask == matched && ep.delivered == 1 } else { r.rc > 0 && ep.delivered == 0 };
                    law(idx, exp, r.ok, post);
                    idx += 1;
                }
            }
        }
    }
}
