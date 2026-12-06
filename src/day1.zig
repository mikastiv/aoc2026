const std = @import("std");
const input = @embedFile("input");

const count = 3;

pub fn main() !void {
    var arena: std.heap.ArenaAllocator = .init(std.heap.page_allocator);
    const allocator = arena.allocator();

    var map: std.array_hash_map.String(u32) = .empty;
    try map.ensureTotalCapacity(allocator, 1000);

    var it = std.mem.tokenizeScalar(u8, input, '\n');
    while (it.next()) |line| {
        const entry = try map.getOrPut(allocator, line);
        if (entry.found_existing) {
            entry.value_ptr.* += 1;
        } else {
            entry.value_ptr.* = 1;
        }
    }

    const Ctx = struct {
        counts: []const u32,

        pub fn lessThan(ctx: @This(), a: usize, b: usize) bool {
            return ctx.counts[b] < ctx.counts[a];
        }
    };

    map.sortUnstable(Ctx{ .counts = map.values() });

    const keys = map.keys();

    var part1: u32 = 1;
    for (keys[0..count]) |key| {
        part1 *= try std.fmt.parseInt(u32, key, 10);
    }

    var part2: u32 = 1;
    for (keys[keys.len - count ..]) |key| {
        part2 *= try std.fmt.parseInt(u32, key, 10);
    }

    std.debug.print("part 1: {d}\n", .{part1});
    std.debug.print("part 2: {d}\n", .{part2});
}
