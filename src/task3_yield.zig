//! Task 3, part 1: fiber 1 pauses with yield so fiber 2 can run

const std = @import("std"); 
const Fiber = @import("fiber.zig").Fiber; 
const sched = @import("scheduler.zig"); 

fn func1() callconv(.c) noreturn { // first fiber pauses halfway
    std.debug.print("fiber 1 before\n", .{}); // print before pause
    sched.yield(); // pause so fiber 2 runs
    std.debug.print("fiber 1 after\n", .{}); //resume here agter
    sched.fiber_exit(); // finished, go back to scheduler
}

fn func2() callconv(.c) noreturn { //second fiber, runs straight through
    std.debug.print("fiber 2\n", .{}); //print
    sched.fiber_exit(); // finished, back to scheduler
}

pub fn main() !void { 
    const allocator = std.heap.page_allocator; // where fibers stacks come from

    var f2 = try Fiber.init(allocator, &func2, null); // make fiber 2
    defer f2.deinit(); // free its stack when main ends
    var f1 = try Fiber.init(allocator, &func1, null); //make fiber 1
    defer f1.deinit(); // free its stack when main ends

    sched.spawn(&f1); // queue fiber 1
    sched.spawn(&f2); // queue fiber 2
    sched.do_it(); //run them
}