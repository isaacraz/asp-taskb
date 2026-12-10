//! A fiber: a function with its own stack, ready to start with set_context.

const std = @import("std"); 
const ctx = @import("context.zig"); 

pub const Fiber = struct {
    context: ctx.Context, // where to start (rip) and which stack to use (rsp)
    stack: []u8, // the memory used as the fibers stack
    allocator: std.mem.Allocator,
    
    data: ?*anyopaque, // optional pointer given to init - fiber reads it with get_data

    const stack_size = 64 * 1024; 

    /// Makes a fiber - it will run "function" on new stack
    pub fn init(allocator: std.mem.Allocator, function: *const fn () callconv(.c) noreturn, data: ?*anyopaque) !Fiber {
        const stack = try allocator.alloc(u8, stack_size); // ask for memory for the stack
        var context: ctx.Context = .{}; // create empty save point
        context.rip = @ptrCast(function); // start at the fiber's function
        context.rsp = ctx.stackTop(stack); //using its own dedicated stack
        return .{ .context = context, .stack = stack, .allocator = allocator, .data = data }; // build the fiber
    }

    /// Frees the fiber's stack.
    pub fn deinit(self: *Fiber) void {
        self.allocator.free(self.stack); //free up the memory slot allocated
    }

    /// Returns the fiber save point for set_context
    pub fn getContext(self: *Fiber) *ctx.Context {
        return &self.context; // address of fiber context
    }
};

