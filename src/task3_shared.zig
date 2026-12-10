//! Task 3, part 2: a producer and a consumer take turns with yield passing numbers through shared data from get_data

const std = @import("std"); 
const Fiber = @import("fiber.zig").Fiber;
const sched = @import("scheduler.zig"); 

///The data both fibers share
const Shared = struct {
    value: i32 = 0, //number in the slot
    ready: bool = false, // true when there's a number waiting to be taken
};

const count = 3; // how many numbers to pass

fn producer() callconv(.c) noreturn { // makes numbers and puts them in the slot
    const sh: *Shared = @ptrCast(@alignCast(sched.get_data().?)); // get the shared slot
    var i: i32 = 1; // next number to make
    while (i <= count) : (i += 1) { //make 1, 2 and 3
        while (sh.ready) sched.yield(); //slot still full so wait for consumer
        sh.value = i; //put number in slot
        sh.ready = true; //mark it as waiting
        std.debug.print("producer: made {d}\n", .{i}); // print
        sched.yield(); // let the consumer run
    }
    sched.fiber_exit(); // finished, go back to scheduler
}

fn consumer() callconv(.c) noreturn { // takes numbers out of the slot
    const sh: *Shared = @ptrCast(@alignCast(sched.get_data().?)); // get shared slot
    var taken: i32 = 0; // how many numbers are taken
    while (taken < count) { // until all are done
        while (!sh.ready) sched.yield(); // slot empty so wait for producer
        std.debug.print("consumer: got {d}\n", .{sh.value}); // print
        sh.ready = false; // slot empty
        taken += 1; // one more taken
        sched.yield(); //let producer run
    }
    sched.fiber_exit(); //finished, go back to scheduler
}

pub fn main() !void { 
    const allocator = std.heap.page_allocator; // where fibers stacks are from

    var shared: Shared = .{}; //shared slot (starts empty)

    var p = try Fiber.init(allocator, &producer, &shared); // make producer
    defer p.deinit(); // free its stack when main ends
    var c = try Fiber.init(allocator, &consumer, &shared); // make consumer
    defer c.deinit(); // free its stack when main ends

    sched.spawn(&p); // queue producer
    sched.spawn(&c); // queue consumer
    sched.do_it(); // run
}