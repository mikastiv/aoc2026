const std = @import("std");
const input = @embedFile("input");

const pattern = "roygbv";
const optimal_order = "rvbgyo";

pub fn main() !void {
    const program = std.mem.trim(u8, input, &std.ascii.whitespace);

    var instructions: [pattern.len]u32 = @splat(0);
    for (program) |c| {
        instructions[index(c)] += 1;
    }

    var pos: u8 = 0;
    var part1: u32 = 0;
    for (program) |c| {
        const dist = distance(pos, index(c));
        part1 += dist;
        pos += dist;
        pos %= pattern.len;
    }

    var part2: u32 = 0;
    var current: u8 = 'r';
    for (optimal_order) |c| {
        const count = instructions[index(c)];
        if (count == 0) continue;

        part2 += distance(index(current), index(c));
        part2 += (count - 1) * 6;
        current = c;
    }

    std.debug.print("part 1: {d}\n", .{part1});
    std.debug.print("part 2: {d}\n", .{part2});
}

fn index(c: u8) u8 {
    return switch (c) {
        'r' => 0,
        'o' => 1,
        'y' => 2,
        'g' => 3,
        'b' => 4,
        'v' => 5,
        else => unreachable,
    };
}

fn distance(from: u8, to: u8) u8 {
    return (5 + to - from) % 6 + 1;
}
