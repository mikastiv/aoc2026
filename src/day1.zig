const std = @import("std");
const input = @embedFile("input");

const Pair = struct {
    key: []const u8,
    value: u32,
};

fn update(idx: usize, bests: *[3]Pair, key: []const u8, value: u32, order: std.math.Order) void {
    for (bests[0..idx]) |best| {
        if (std.mem.eql(u8, key, best.key)) {
            return;
        }
    }

    if (!std.mem.eql(u8, key, bests[idx].key)) {
        if (std.math.order(value, bests[idx].value) == order) {
            bests[idx] = .{ .key = key, .value = value };
        }
    }
}

pub fn main(init: std.process.Init) !void {
    const allocator = init.arena.allocator();

    var set: std.StringHashMap(u32) = .init(allocator);
    try set.ensureTotalCapacity(1000);

    var it = std.mem.tokenizeScalar(u8, input, '\n');
    while (it.next()) |line| {
        const entry = try set.getOrPut(line);
        if (entry.found_existing) {
            entry.value_ptr.* += 1;
        } else {
            entry.value_ptr.* = 1;
        }
    }

    const count = 3;
    var mosts: [count]Pair = @splat(.{ .key = "", .value = 0 });
    var leasts: [count]Pair = @splat(.{ .key = "", .value = std.math.maxInt(u32) });
    for (0..count) |i| {
        var set_it = set.iterator();
        while (set_it.next()) |entry| {
            update(i, &mosts, entry.key_ptr.*, entry.value_ptr.*, .gt);
            update(i, &leasts, entry.key_ptr.*, entry.value_ptr.*, .lt);
        }
    }

    var part1: u32 = 1;
    var part2: u32 = 1;
    for (&mosts, &leasts) |most, least| {
        part1 *= try std.fmt.parseInt(u32, most.key, 10);
        part2 *= try std.fmt.parseInt(u32, least.key, 10);
    }

    std.debug.print("part 1: {d}\n", .{part1});
    std.debug.print("part 2: {d}\n", .{part2});
}
