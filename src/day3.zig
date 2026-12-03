const std = @import("std");
const input = @embedFile("input");

const Vec2 = struct {
    x: isize,
    y: isize,
};

pub fn main(init: std.process.Init) !void {
    const allocator = init.arena.allocator();

    var lines: std.ArrayList([]const u8) = .empty;
    var it = std.mem.tokenizeScalar(u8, input, '\n');
    while (it.next()) |line| {
        try lines.append(allocator, line);
    }

    var map: std.array_hash_map.Auto(Vec2, void) = .empty;
    for (lines.items, 0..) |line, y| {
        for (line, 0..) |c, x| {
            if (c == '#') {
                const v: Vec2 = .{ .x = @intCast(x), .y = @intCast(y) };
                try map.putNoClobber(allocator, v, {});
            }
        }
    }

    var part1: u32 = 0;
    var part2: u32 = 0;
    for (map.keys()) |a| {
        for (map.keys()) |b| {
            const dx = b.x - a.x;
            const dy = b.y - a.y;

            // pick one quadrant otherwise answer is * 4 because we check every square edge once
            if (dx <= 0 or dy < 0) {
                continue;
            }

            const c: Vec2 = .{ .x = a.x - dy, .y = a.y + dx };
            const d: Vec2 = .{ .x = b.x - dy, .y = b.y + dx };

            if (map.contains(c) and map.contains(d)) {
                part2 += 1;

                if (dy == 0) {
                    part1 += 1;
                }
            }
        }
    }

    std.debug.print("part 1: {d}\n", .{part1});
    std.debug.print("part 2: {d}\n", .{part2});
}
