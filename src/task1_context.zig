const std = @import("std");
const ctx = @import("context.zig");

var x: u32 = 0;
var c: ctx.Context = .{};

pub fn main() void {
    const xp: *volatile u32 = &x;

    _ = ctx.get_context(&c);
    std.debug.print("a message\n", .{});

    if (xp.* == 0) {
        xp.* += 1;
        ctx.set_context(&c);
    }
}


