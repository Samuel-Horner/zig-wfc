const std = @import("std");

pub const Color = struct {
    r: u8,
    g: u8,
    b: u8,
};

pub const TaggedColor = struct {
    id: []u8,
    r: u8,
    g: u8,
    b: u8,
};

const FileStructure = struct {
    tiles: [][]u8,
    colors: ?[]TaggedColor,
};

pub const ParsedFile = struct {
    arena: *std.heap.ArenaAllocator,

    tiles: [][]u8,
    colors: ?[]TaggedColor,

    pub fn fromJson(parsed: std.json.Parsed(FileStructure)) ParsedFile {
        return .{
            .arena = parsed.arena,

            .tiles = parsed.value.tiles,
            .colors = parsed.value.colors,
        };
    }

    pub fn deinit(file: *const ParsedFile) void {
        const arena = file.arena;
        const allocator = arena.child_allocator;
        arena.deinit();
        allocator.destroy(arena);
    }
};

pub fn parse(allocator: std.mem.Allocator, file: std.fs.File) !ParsedFile {
    // Buffered read file
    var buffer: [1024]u8 = undefined;
    var reader = file.reader(&buffer);

    const contents = try allocator.alloc(u8, try reader.getSize());
    defer allocator.free(contents);

    _ = try reader.read(contents);

    std.log.debug("File contents:\n{s}", .{contents});

    // Parse JSON
    // Always alloc to copy strings since we deinit the file.
    return ParsedFile.fromJson(try std.json.parseFromSlice(FileStructure, allocator, contents, .{ .allocate = .alloc_always }));
}
