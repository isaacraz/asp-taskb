//! Unit tests 
//! Run with:       zig test src/tests.zig /opt/asp/libcontext.a

const std = @import("std"); 
const testing = std.testing; // Zig's unit test framework
const ctx = @import("context.zig");
const Fiber = @import("fiber.zig").Fiber;
const sched = @import("scheduler.zig"); 

// Fibers can't return values so they record a letter here to show they ran
var log: [32]u8 = undefined; // the letters recorded so far
var log_len: usize = 0; // how many letters have been recorded

fn record(c: u8) void { // add a letter to log
    log[log_len] = c;
    log_len += 1;
}

fn logged() []const u8 { //the letters recorded so far as a string
    return log[0..log_len];
}

fn resetLog() void { // empty the log before a test
    log_len = 0;
}

// fiber functions used by tests
fn fa() callconv(.c) noreturn { // records A and finishes
    record('A');
    sched.fiber_exit();
}

fn fb() callconv(.c) noreturn { // records B and finishes
    record('B');
    sched.fiber_exit();
}

fn fc() callconv(.c) noreturn { // records C and finishes
    record('C');
    sched.fiber_exit();
}

fn addOne() callconv(.c) noreturn { // adds 1 to the number
    const p: *i32 = @ptrCast(@alignCast(sched.get_data().?));
    p.* += 1;
    sched.fiber_exit();
}

fn checkNoData() callconv(.c) noreturn { // records N if given no data
    if (sched.get_data() == null) record('N');
    sched.fiber_exit();
}

fn yielder() callconv(.c) noreturn { // records 1, yields, records 2
    record('1');
    sched.yield();
    record('2');
    sched.fiber_exit();
}

fn pingA() callconv(.c) noreturn { // records a three times and yields each time
    var i: usize = 0; 
    while (i < 3) : (i += 1) {
        record('a');
        sched.yield();
    }
    sched.fiber_exit();
}

fn pingB() callconv(.c) noreturn { // records b three times and yields each time
    var i: usize = 0;
    while (i < 3) : (i += 1) {
        record('b');
        sched.yield();
    }
    sched.fiber_exit();
}

var child: Fiber = undefined; // fiber created from inside other fiber

fn spawner() callconv(.c) noreturn { // records s then spawns child
    record('S');
    sched.spawn(&child);
    sched.fiber_exit();
}

// ---------context------------

test "Context fields are where the assembly expects them" {
    try testing.expectEqual(@as(usize, 0), @offsetOf(ctx.Context, "rip"));
    try testing.expectEqual(@as(usize, 8), @offsetOf(ctx.Context, "rsp"));
    try testing.expectEqual(@as(usize, 56), @offsetOf(ctx.Context, "r15"));
    try testing.expectEqual(@as(usize, 64), @sizeOf(ctx.Context));
}

test "stackTop is inside the stack and aligned as if just called" {
    var stack: [4096]u8 = undefined;
    // Try 16 different starting points to test it works when block isn't neatly aligned
    for (0..16) |off| {
        const block = stack[off..];
        const sp = @intFromPtr(ctx.stackTop(block));
        try testing.expectEqual(@as(usize, 8), sp % 16); // 8 off a multiple of 16
        try testing.expect(sp >= @intFromPtr(block.ptr)); // not below the block
        try testing.expect(sp < @intFromPtr(block.ptr) + block.len); // not above it
    }
}

// ------------------------------------------------------------------ Fiber

test "Fiber.init sets the start function stack and data" {
    var d: i32 = 5;
    var f = try Fiber.init(testing.allocator, &fa, &d);
    defer f.deinit(); //  fails the test if this is forgotten

    try testing.expectEqual(@intFromPtr(&fa), @intFromPtr(f.getContext().rip.?));
    const sp = @intFromPtr(f.getContext().rsp.?);
    try testing.expect(sp > @intFromPtr(f.stack.ptr));
    try testing.expect(sp < @intFromPtr(f.stack.ptr) + f.stack.len);
    try testing.expectEqual(@as(?*anyopaque, &d), f.data);
}

// -------------------------------------------------------------- scheduler

test "do_it runs fibers in the order they were spawned" {
    resetLog();
    var a = try Fiber.init(testing.allocator, &fa, null);
    defer a.deinit();
    var b = try Fiber.init(testing.allocator, &fb, null);
    defer b.deinit();
    var c = try Fiber.init(testing.allocator, &fc, null);
    defer c.deinit();

    sched.spawn(&c); // spawn order differing from creation order
    sched.spawn(&a);
    sched.spawn(&b);
    sched.do_it();

    try testing.expectEqualStrings("CAB", logged());
}

test "do_it with nothing queued returns straight away" {
    resetLog();
    sched.do_it();
    try testing.expectEqualStrings("", logged());
}

test "a fiber can spawn another fiber while running" {
    resetLog();
    child = try Fiber.init(testing.allocator, &fb, null);
    defer child.deinit();
    var parent = try Fiber.init(testing.allocator, &spawner, null);
    defer parent.deinit();

    sched.spawn(&parent);
    sched.do_it(); // runs parent which queues child which then runs

    try testing.expectEqualStrings("SB", logged());
}

// --------------------------------------------------------------- get_data

test "get_data gives each fiber the pointer it was made with" {
    var x: i32 = 0;
    var y: i32 = 100;
    var f1 = try Fiber.init(testing.allocator, &addOne, &x);
    defer f1.deinit();
    var f2 = try Fiber.init(testing.allocator, &addOne, &y);
    defer f2.deinit();
    var f3 = try Fiber.init(testing.allocator, &addOne, &x);
    defer f3.deinit();

    sched.spawn(&f1);
    sched.spawn(&f2);
    sched.spawn(&f3);
    sched.do_it();

    try testing.expectEqual(@as(i32, 2), x); //shared by f1 and f3
    try testing.expectEqual(@as(i32, 101), y); //only f2 had
}

test "get_data is null in a fiber made without data" {
    resetLog();
    var f = try Fiber.init(testing.allocator, &checkNoData, null);
    defer f.deinit();
    sched.spawn(&f);
    sched.do_it();
    try testing.expectEqualStrings("N", logged());
}

test "get_data is null when no fiber is running" {
    try testing.expectEqual(@as(?*anyopaque, null), sched.get_data());
}

// ------------------------------------------------------------------ yield

test "yield lets the next fiber run then carries on" {
    resetLog();
    var y = try Fiber.init(testing.allocator, &yielder, null);
    defer y.deinit();
    var a = try Fiber.init(testing.allocator, &fa, null);
    defer a.deinit();

    sched.spawn(&y);
    sched.spawn(&a);
    sched.do_it();

    try testing.expectEqualStrings("1A2", logged());
}

test "fibers that keep yielding take turns, keeping their local variables" {
    resetLog();
    var a = try Fiber.init(testing.allocator, &pingA, null);
    defer a.deinit();
    var b = try Fiber.init(testing.allocator, &pingB, null);
    defer b.deinit();

    sched.spawn(&a);
    sched.spawn(&b);
    sched.do_it();

    //  3 of each proves each fibers loop counter survived its yields
    try testing.expectEqualStrings("ababab", logged());
}