//! Task 2, part 2: two fibers run one after another via scheduler

const std = @import("std"); 
const Fiber = @import("fiber.zig").Fiber; 
const sched = @import("scheduler.zig"); 

fn func1() callconv(.c) noreturn { // 1st fibers function
    std.debug.print("fiber 1\n", .{}); // print
    sched.fiber_exit(); // done - goes back to scheduler
}

fn func2() callconv(.c) noreturn { //2nd fibers function
    std.debug.print("fiber 2\n", .{});
    sched.fiber_exit();
}

pub fn main() !void { //
    const allocator = std.heap.page_allocator; // where the fibers stacks come from

    var f2 = try Fiber.init(allocator, &func2, null); // make fiber 2
    defer f2.deinit(); // free its stack when main ends
    var f1 = try Fiber.init(allocator, &func1, null); // make fiber 1
    defer f1.deinit(); // free its stack when main ends

    sched.spawn(&f1); //queue fiber 1
    sched.spawn(&f2); // queue fiber 2
    sched.do_it(); // run them
}

