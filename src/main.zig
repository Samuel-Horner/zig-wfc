const std = @import("std");

const args = @import("zig_arg_parser");

const wfc = @import("wfc.zig");

const args_definition = args.Definition.init(
    &.{},
    &.{},
    &.{
        .{ .name = "input_file", .desc = "Path to json file containing input tileset." },
    },
    .{
        .add_help = true,
        .help_description = "CLI wave function collapse implementation.",
    },
);

pub fn main() !void {
    var gpa = std.heap.GeneralPurposeAllocator(.{}).init;
    defer if (gpa.deinit() == .leak) {
        std.log.err("GPA detected memory leaks when deinit-ing.", .{});
    };

    // Args
    try args.init(gpa.allocator());
    defer args.deinit();

    const result_set: args.ResultSet(args_definition) = args.parse(&args_definition) catch {
        try args_definition.printHelp();
        return; // Dont double print error message
    } orelse {
        return; // If argparse returns null, the program should not continue (a.k.a help argument encountered)
    };

    // Open file
    const file_path = result_set.getPositional(.input_file);
    std.log.debug("Opening file: '{s}'.", .{file_path});

    const file = std.fs.cwd().openFile(file_path, .{ .mode = .read_only }) catch |err| {
        std.log.err("Failed to open file '{s}': {s}.", .{ file_path, @errorName(err) });
        return;
    };
    // const file = try std.fs.cwd().openFile(file_path, .{ .mode = .read_only });
    defer file.close();

    var model = try wfc.Model.init(gpa.allocator(), file);
    defer model.deinit();

    // stdout writer
    var buffer: [1024]u8 = undefined;
    var stdout = std.fs.File.stdout().writer(&buffer);
    const writer = &stdout.interface;

    _ = writer;

    try model.tile_set.log();
}
