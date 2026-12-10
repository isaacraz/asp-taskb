//! Task 2, part 3: two fibers share an integer through get_data

const std = @import("std"); 
const Fiber = @import("fiber.zig").Fiber; 
const sched = @import("scheduler.zig"); 

fn func1() callconv(.c) noreturn { // first fiber- reads the number, adds 1
    std.debug.print("fiber 1\n", .{}); 
    const dp: *i32 = @ptrCast(@alignCast(sched.get_data().?)); // get the shared number address
    std.debug.print("fiber 1: {d}\n", .{dp.*}); // print number
    dp.* += 1; // add 1 to it
    sched.fiber_exit(); // finished, go back to scheduler
}

fn func2() callconv(.c) noreturn { // second fiber- reads the number
    const dp: *i32 = @ptrCast(@alignCast(sched.get_data().?)); // get the shared number address
    std.debug.print("fiber 2: {d}\n", .{dp.*}); // print number
    sched.fiber_exit(); // finished, go back to scheduler
}

pub fn main() !void { 
    const allocator = std.heap.page_allocator; // where the fibers stacks come from

    var d: i32 = 10; // shared number
    const dp = &d; // its address, given to both fibers

    var f2 = try Fiber.init(allocator, &func2, dp); // make fiber 2 with the number
    defer f2.deinit(); //free up stack when main ends
    var f1 = try Fiber.init(allocator, &func1, dp); //make fiber 1 with the same number
    defer f1.deinit(); //free up stack when main ends

    sched.spawn(&f1); //queue fiber 1
    sched.spawn(&f2); //queue fiber 2
    sched.do_it(); // run both
}