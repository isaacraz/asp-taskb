//! Round-robin scheduler - runs queued fibers one after anothe

const std = @import("std"); 
const ctx = @import("context.zig"); 
const Fiber = @import("fiber.zig").Fiber; 

pub const Scheduler = struct {
    queue: [max_fibers]*Fiber = undefined, // ibers waiting to be ran
    head: usize = 0, // position of front fiber
    count: usize = 0, // amount of fibres waiting
    context: ctx.Context = .{}, // save point inside do_it
    current: ?*Fiber = null, // the fiber running or null

    const max_fibers = 64; //how many fibers can be waiting

    /// Adds a fiber at back of queue
    pub fn spawn(self: *Scheduler, f: *Fiber) void {
        std.debug.assert(self.count < max_fibers); //stop if queue full
        self.queue[(self.head + self.count) % max_fibers] = f; // put it after the last one
        self.count += 1; // one more waiting
    }

    /// Takes fiber at front of  queue (null if empty)
    fn pop(self: *Scheduler) ?*Fiber {
        if (self.count == 0) return null; //nothing waiting
        const f = self.queue[self.head]; //fiber at front
        self.head = (self.head + 1) % max_fibers; //front moves along one
        self.count -= 1; //one fewer waiting
        return f;
    }

    /// Runs every queued fiber, returns once finished
    pub fn do_it(self: *Scheduler) void {
        _ = ctx.get_context(&self.context); // save point
        if (self.pop()) |f| { // if a fiber is waiting take it
            self.current = f; 
            ctx.set_context(f.getContext()); // jump into it
        } 
        self.current = null; // queue empty
    }

    /// Ends the running fiber and goes back to do_it
    pub fn fiber_exit(self: *Scheduler) noreturn {
        ctx.set_context(&self.context); // jump to save point in do_it
    }

    /// Returns running fibers data pointer or null 
    pub fn get_data(self: *Scheduler) ?*anyopaque {
        const f = self.current orelse return null; // no running fiber so no data
        return f.data; // the pointer it was made with
    }

    /// Pauses running fiber and lets next one run
    /// carries on from here when scheduler gets back to it
    pub fn yield(self: *Scheduler) void {
        const f = self.current.?; // current fiber
        self.spawn(f); // put it at the back of queue
        ctx.swap_context(f.getContext(), &self.context); // save its place then go to do_it
    } // when resumed the fiber resumes here
};

/// scheduler shared by whole program
pub var s: Scheduler = .{};

pub fn spawn(f: *Fiber) void { // adds a fiber to s
    s.spawn(f);
}

pub fn do_it() void { //runs all fibers in s
    s.do_it();
}

pub fn fiber_exit() noreturn { // end running fiber
    s.fiber_exit();
}

pub fn get_data() ?*anyopaque { // data of running fiber
    return s.get_data();
}

pub fn yield() void { // pause running fiber
    s.yield();
}