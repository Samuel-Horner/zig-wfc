const std = @import("std");

pub fn build(b: *std.Build) void {
    const target = b.standardTargetOptions(.{});
    const optimize = b.standardOptimizeOption(.{});

    // Make executable
    const exe = b.addExecutable(.{
        .name = "zig_wfc",
        .root_module = b.createModule(.{
            .root_source_file = b.path("src/main.zig"),
            .target = target,
            .optimize = optimize,
        }),
    });

    b.installArtifact(exe);

    const zig_arg_parser = b.dependency("zig_arg_parser", .{
        .target = target,
        .optimize = optimize,
    });
    exe.root_module.addImport("zig_arg_parser", zig_arg_parser.module("zig-arg-parser"));

    { // Run step
        const run_cmd = b.addRunArtifact(exe);
        run_cmd.step.dependOn(b.getInstallStep());

        if (b.args) |args| {
            run_cmd.addArgs(args);
        }

        const run_step = b.step("run", "Run the app");
        run_step.dependOn(&run_cmd.step);
    }

    { // Test step
        const exe_unit_tests = b.addTest(.{
            .root_module = exe.root_module,
        });

        const run_exe_unit_tests = b.addRunArtifact(exe_unit_tests);

        const test_step = b.step("test", "Run unit tests");
        test_step.dependOn(&run_exe_unit_tests.step);
    }
}
