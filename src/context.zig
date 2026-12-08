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
