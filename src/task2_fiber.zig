//! Task 2, part 1

const std = @import("std"); 
const ctx = @import("context.zig"); 
const Fiber = @import("fiber.zig").Fiber; 

fn foo() callconv(.c) noreturn { // fibers function
    std.debug.print("you called foo\n", .{}); // print
    std.process.exit(0); // end
}

pub fn main() !void { 
    var f = try Fiber.init(std.heap.page_allocator, &foo, null); //make a fiber that runs foo
    ctx.set_context(f.getContext()); // jump to fiber
}