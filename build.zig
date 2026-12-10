//! Build script builds every program and runs the unit tests
//! zig build              builds everything into zig-out/bin
//! zig build <name>       runs one example(eg.  zig build task3_yield)
//! zig build test         runs tests

const std = @import("std"); 

pub fn build(b: *std.Build) void {
    const target = b.standardTargetOptions(.{}); 
    const optimize = b.standardOptimizeOption(.{}); // debug or release (default is debug)

    const libcontext: std.Build.LazyPath = .{ .cwd_relative = "/opt/asp/libcontext.a" };

    // Every program file name
    const examples = [_][]const u8{
        "task1_context",
        "task1_fibers",
        "task2_fiber",
        "task2_scheduler",
        "task2_data",
        "task3_yield",
        "task3_shared",
    };

    for (examples) |name| { // sets up each example
        const mod = b.createModule(.{
            .root_source_file = b.path(b.fmt("src/{s}.zig", .{name})), // source file
            .target = target,
            .optimize = optimize,
        });
        mod.addObjectFile(libcontext); // link context library

        const exe = b.addExecutable(.{ .name = name, .root_module = mod });
        b.installArtifact(exe); 

        const run = b.addRunArtifact(exe); //runs it
        const step = b.step(name, b.fmt("Run {s}", .{name})); 
        step.dependOn(&run.step);
    }

    // Unit tests.
    const test_mod = b.createModule(.{
        .root_source_file = b.path("src/tests.zig"),
        .target = target,
        .optimize = optimize,
    });
    test_mod.addObjectFile(libcontext); 

    const tests = b.addTest(.{ .root_module = test_mod }); // build tests
    const run_tests = b.addRunArtifact(tests); // runs them
    const test_step = b.step("test", "Run the unit tests"); 
    test_step.dependOn(&run_tests.step);
}