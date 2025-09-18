const std = @import("std");

const debug = @import("debug.zig");
const args = @import("zig_arg_parser");

const args_definition = args.Definition.init(
    &.{
    },
    &.{
    },
    &.{
    },
    .{
        .add_help = true,
        .help_description = "CLI wave function collapse implementation.",
    },
);

pub fn main() !void {
    var gpa = std.heap.GeneralPurposeAllocator(.{}).init;
    defer if (gpa.deinit() == .leak) {
        debug.err("GPA detected memory leaks when deinit-ing.", .{});
    };

    try args.init(gpa.allocator());
    defer args.deinit();

    const result_set = args.parse(&args_definition) catch {
        try args_definition.printHelp(std.io.getStdOut().writer());
        return; // Dont double print error message
    } orelse {
        return; // If argparse returns null, the program should not continue (a.k.a help argument encountered)
    };

    result_set.log();
}
