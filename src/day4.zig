const std = @import("std");
const input = @embedFile("input");

pub fn main(init: std.process.Init) !void {
    const allocator = init.arena.allocator();
    const buffer = try allocator.alloc(u8, input.len);

    var barcode: std.ArrayList(u8) = .empty;
    var it = std.mem.tokenizeScalar(u8, input, '\n');
    var part1: usize = 0;
    while (it.next()) |line| {
        part1 += smallestPeriod(buffer, line);
        try barcode.appendSlice(allocator, line);
    }

    const part2 = smallestPeriod(buffer, barcode.items);

    std.debug.print("part 1: {d}\n", .{part1});
    std.debug.print("part 2: {d}\n", .{part2});
}

fn smallestPeriod(buffer: []u8, barcode: []const u8) usize {
    var period: usize = 0;
    loop: for (1..barcode.len + 1) |p| {
        period = p;
        @memset(buffer[0..period], 0);

        for (barcode, 0..) |c, i| {
            if (c == '?') continue;

            const idx = i % period;
            if (buffer[idx] != 0 and buffer[idx] != c) {
                continue :loop;
            }

            buffer[idx] = c;
        }

        return period;
    }

    return barcode.len + 1;
}
