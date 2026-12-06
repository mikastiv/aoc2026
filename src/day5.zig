const std = @import("std");
const input = @embedFile("input");

pub fn main() !void {
    var arena: std.heap.ArenaAllocator = .init(std.heap.page_allocator);
    const allocator = arena.allocator();

    var cmds: std.ArrayList(Command) = .empty;
    var it = std.mem.tokenizeAny(u8, input, &std.ascii.whitespace);
    while (it.next()) |button| {
        try cmds.append(allocator, .parse(button));
    }

    const max_number = 10000;
    var seen: std.bit_set.Dynamic = try .initEmpty(allocator, max_number);
    var number: u32 = 0;
    for (cmds.items) |cmd1| {
        for (cmds.items) |cmd2| {
            for (cmds.items) |cmd3| {
                number = 0;
                try cmd1.apply(&number);
                try cmd2.apply(&number);
                try cmd3.apply(&number);
                seen.set(number);
            }
        }
    }

    var part1: usize = 0;
    for (0..seen.capacity()) |i| {
        if (seen.isSet(i)) {
            part1 += i;
        }
    }

    seen.unsetAll();
    var pool: std.heap.MemoryPool(Node) = .empty;
    var queue: std.DoublyLinkedList = .{};

    seen.set(0);
    const zero = try pool.create(allocator);
    zero.* = .{ .value = 0, .link = .{} };
    queue.append(&zero.link);

    var part2: usize = 0;
    while (queue.popFirst()) |head| {
        const display: *Node = @fieldParentPtr("link", head);
        defer pool.destroy(display);

        for (cmds.items) |cmd| {
            number = display.value;

            try cmd.apply(&number);
            if (number > 9999 or seen.isSet(number)) continue;

            seen.set(number);

            var node = try pool.create(allocator);
            node.* = .{ .value = number, .link = .{} };
            queue.append(&node.link);

            part2 += number;
        }
    }

    std.debug.print("part 1: {d}\n", .{part1});
    std.debug.print("part 2: {d}\n", .{part2});
}

const Node = struct {
    value: u32,
    link: std.DoublyLinkedList.Node = .{},
};

const Command = union(enum) {
    append: u8,
    multiply: u8,
    divide: u8,
    swap: struct { from: u8, to: u8 },
    octal,
    bksp,

    fn parse(button: []const u8) Command {
        const str = std.mem.trim(u8, button, "[]");

        var cmd: Command = undefined;
        if (std.mem.eql(u8, str, "bksp")) {
            cmd = .bksp;
        } else if (std.mem.eql(u8, str, "oct")) {
            cmd = .octal;
        } else if (std.mem.cutPrefix(u8, str, "*")) |num| {
            cmd = .{ .multiply = num[0] - '0' };
        } else if (std.mem.cutPrefix(u8, str, "/")) |num| {
            cmd = .{ .divide = num[0] - '0' };
        } else if (std.mem.find(u8, str, "->") != null) {
            const a = str[0] - '0';
            const b = str[3] - '0';
            cmd = .{ .swap = .{ .from = a, .to = b } };
        } else {
            cmd = .{ .append = str[0] - '0' };
        }

        return cmd;
    }

    fn apply(self: Command, display: *u32) !void {
        switch (self) {
            .append => |num| {
                display.* *= 10;
                display.* += num;
            },
            .multiply => |num| {
                display.* *= num;
            },
            .divide => |num| {
                display.* /= num;
            },
            .swap => |num| {
                var remaining = display.*;
                var result: u32 = 0;
                var place: u32 = 1;

                while (true) {
                    const digit = remaining % 10;
                    const replace = if (digit == num.from) num.to else digit;
                    result += replace * place;

                    remaining /= 10;
                    place *= 10;

                    if (remaining == 0) break;
                }

                display.* = result;
            },
            .octal => {
                var remaining = display.*;
                var result: u32 = 0;
                var place: u32 = 1;

                while (remaining != 0) {
                    const digit = remaining % 8;
                    result += digit * place;
                    remaining /= 8;
                    place *= 10;
                }

                display.* = result;
            },
            .bksp => {
                display.* /= 10;
            },
        }
    }
};
