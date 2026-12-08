const std = @import("std");
const ctx = @import("context.zig");

const stack_size = 64 * 1024;
var foo_stack: [stack_size]u8 align(16) = undefined;
var goo_stack: [stack_size]u8 align(16) = undefined;
var goo_context: ctx.Context = .{};

fn foo() callconv(.c) noreturn {
    std.debug.print("you called foo\n", .{});
    ctx.set_context(&goo_context);
}

fn goo() callconv(.c) noreturn {
    std.debug.print("you called goo\n", .{});
    std.process.exit(0);
}

pub fn main() void {
    goo_context.rip = @ptrCast(&goo);
    goo_context.rsp = ctx.stackTop(&goo_stack);

    var foo_context: ctx.Context = .{};
    foo_context.rip = @ptrCast(&foo);
    foo_context.rsp = ctx.stackTop(&foo_stack);

    ctx.set_context(&foo_context);
}
