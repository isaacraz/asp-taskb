//! Task 1 part 2, runs foo and goo in their own stacks

const std = @import("std");
const ctx = @import("context.zig");

const stack_size = 64 * 1024; //set size of each stack to 64
var foo_stack: [stack_size]u8 align(16) = undefined; //memory for foo stack
var goo_stack: [stack_size]u8 align(16) = undefined; //memory for goo stack
var goo_context: ctx.Context = .{}; //save point for goo, global so foo can use it

fn foo() callconv(.c) noreturn { //foo uses C calling rules and never returns
    std.debug.print("you called foo\n", .{}); //print message
    ctx.set_context(&goo_context); //jump to goo
}

fn goo() callconv(.c) noreturn {
    std.debug.print("you called goo\n", .{});
    std.process.exit(0); //End the program, goo has nowhere to jump to
}

pub fn main() void {
    goo_context.rip = @ptrCast(&goo); //save point for goo
    goo_context.rsp = ctx.stackTop(&goo_stack); //goo stack

    var foo_context: ctx.Context = .{}; //empty save point for foo
    foo_context.rip = @ptrCast(&foo);
    foo_context.rsp = ctx.stackTop(&foo_stack);

    ctx.set_context(&foo_context); //jump into foo
}
