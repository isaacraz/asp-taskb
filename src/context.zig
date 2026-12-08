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

pub extern fn get_context(c: *Context) c_int;
pub extern fn set_context(c: *Context) noreturn;

pub fn stackTop(stack: []u8) *anyopaque {
    var sp: usize = @intFromPtr(stack.ptr) + stack.len;
    sp &= ~@as(usize, 15);
    sp -= 128;
    sp -= 8;
    return @ptrFromInt(sp);
}
