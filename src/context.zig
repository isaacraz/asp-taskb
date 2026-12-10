/// Saved CPU state, used for pausing and resuming
///extern keeps the fields in the correct order, assembly reads them by position otherwise


pub const Context = extern struct {
    rip: ?*const anyopaque = null,
    rsp: ?*anyopaque = null,
    rbx: ?*anyopaque = null,
    rbp: ?*anyopaque = null,
    r12: ?*anyopaque = null,
    r13: ?*anyopaque = null,
    r14: ?*anyopaque = null,
    r15: ?*anyopaque = null,
};

///Saves the current CPU state into "c", always returns 0

pub extern fn get_context(c: *Context) c_int;

///Loads the state in c, jumping to where it is Saved
///Never returns to the line after this is called

pub extern fn set_context(c: *Context) noreturn;

/// Saves current state into out then jumps to in
pub extern fn swap_context(out: *Context, in: *Context) void;

/// Returns the address a new fiber's stack should start at

pub fn stackTop(stack: []u8) *anyopaque {
    //Start at the end of the block 
    var sp: usize = @intFromPtr(stack.ptr) + stack.len;
    sp &= ~@as(usize, 15); // Round down to a multiple of 16
    sp -= 128; // Red Zone gap
    sp -= 8;
    return @ptrFromInt(sp);
}
