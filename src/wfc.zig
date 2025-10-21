const std = @import("std");

const input = @import("input.zig");

const Color = input.Color;

const Direction = enum {
    north,
    west,
    south,
    east,

    fn getOffset(dir: *Direction) isize {
        _ = dir;
        return 0;
    }
};

const ConstraintSet = packed struct {
    const TileValueMap = packed struct {
        map: u256,

        fn init() TileValueMap {
            return .{
                .map = 0,
            };
        }

        fn get(map: *const TileValueMap, tile: u8) bool {
            return (map.map >> tile) & 0x1 == 0x1;
        }

        fn set(map: *TileValueMap, tile: u8, value: bool) void {
            if (value) {
                map.map = map.map | (0x1 << tile); // Set tile bit to true
            } else {
                map.map = map.map & ~(0x1 << tile); // Set tile bit to false
            }
        }
    };

    north: TileValueMap,
    west: TileValueMap,
    south: TileValueMap,
    east: TileValueMap,

    fn init() ConstraintSet {
        // This is 1024 bits!
        return .{
            .north = TileValueMap.init(),
            .east = TileValueMap.init(),
            .south = TileValueMap.init(),
            .west = TileValueMap.init(),
        };
    }

    fn getValue(map: *ConstraintSet, dir: Direction, tile: u8) bool {
        switch (dir) {
            .north => return map.north.get(tile),
            .west => return map.west.get(tile),
            .south => return map.south.get(tile),
            .east => return map.east.get(tile),
        }
    }
};

const Tile = struct {
    id: u8,
    color: ?Color,
    weight: u32,

    constraints: ConstraintSet,

    fn print(tile: *const Tile, writer: *std.io.Writer) !void {
        if (tile.color != null) {
            try writer.print("\x1b[38;2;{d};{d};{d}m{c}\x1b[0m", .{ tile.color.?.r, tile.color.?.g, tile.color.?.b, tile.id });
        } else {
            try writer.print("{c}", .{tile.id});
        }
    }

    fn log(tile: *const Tile) void {
        std.log.debug("Tile: {c}, Color: {?any}:", .{tile.id, tile.color});
    }

    fn init(id: u8, color: ?Color) Tile {
        return .{
            .id = id,
            .color = color,
            .weight = 1,
            .constraints = ConstraintSet.init(),
        };
    }
};

const TileSet = struct {
    // allocator: std.mem.Allocator,

    tiles: std.AutoHashMap(u8, Tile),

    pub fn log(tile_set: *const TileSet) !void {
        std.log.debug("Tile set: {{", .{});
        
        var iter = tile_set.tiles.valueIterator();
        
        while (iter.next()) |tile| {
            tile.log();
        }
        
        std.log.debug("}}", .{});
    }

    fn deinit(tile_set: *TileSet) void {
        tile_set.tiles.deinit();
    }

    fn init(allocator: std.mem.Allocator, input_tiles: [][]u8, colors: ?[]input.TaggedColor) !TileSet {
        // tile_set.allocator = allocator;

        // Create color map
        var color_map: std.AutoHashMap(u8, Color) = std.AutoHashMap(u8, Color).init(allocator);
        defer color_map.deinit();

        if (colors != null) {
            for (colors.?) |color| {
                try color_map.put(
                    color.id[0],
                    Color{ .r = color.r, .b = color.b, .g = color.g },
                );
            }
        }

        // Populate tile set
        var tiles = std.AutoHashMap(u8, Tile).init(allocator);

        for (input_tiles) |row| {
            for (row) |tile| {
                const map_entry = tiles.getPtr(tile);
                if (map_entry != null) {
                    map_entry.?.weight += 1;
                    continue;
                }

                try tiles.put(
                    tile,
                    Tile.init(tile, color_map.get(tile)),
                );
            }
        }

        return .{
            .tiles = tiles,
        };
    }
};

const WaveFunction = struct {};

pub const Model = struct {
    // allocator: std.mem.Allocator,

    parsed: input.ParsedFile,

    tile_set: TileSet,

    pub fn deinit(model: *Model) void {
        model.parsed.deinit();
        model.tile_set.deinit();
    }

    pub fn init(allocator: std.mem.Allocator, file: std.fs.File) !Model {
        var model: Model = undefined;

        model.parsed = try input.parse(allocator, file);

        model.tile_set = try TileSet.init(allocator, model.parsed.tiles, model.parsed.colors);

        return model;
    }

    pub fn generate(model: *Model, out_width: usize, out_height: usize, writer: *std.io.Writer) !void {
        _ = out_width;
        _ = out_height;

        model.tile_set.print(writer);
    }
};
