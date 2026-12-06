const std = @import("std");
const input = @embedFile("input");

pub fn main() !void {
    var arena: std.heap.ArenaAllocator = .init(std.heap.page_allocator);
    const allocator = arena.allocator();

    var lights: std.AutoHashMap(usize, std.AutoHashMap(usize, void)) = .init(allocator);
    var max_light: usize = 0;
    var it = std.mem.tokenizeScalar(u8, input, '\n');
    while (it.next()) |line| {
        const light_str = std.mem.sliceTo(line, '-');

        const light = try std.fmt.parseInt(usize, light_str, 10);
        max_light = @max(max_light, light);

        var connections_it = std.mem.tokenizeScalar(u8, line[light_str.len + 1 ..], ',');
        while (connections_it.next()) |connection_str| {
            const connection = try std.fmt.parseInt(usize, connection_str, 10);

            const entry = try lights.getOrPut(light);
            if (!entry.found_existing) {
                entry.value_ptr.* = .init(allocator);
            }
            try entry.value_ptr.put(connection, {});

            const other_entry = try lights.getOrPut(connection);
            if (!other_entry.found_existing) {
                other_entry.value_ptr.* = .init(allocator);
            }
            try other_entry.value_ptr.put(light, {});
        }
    }

    var corners: std.ArrayList(usize) = .empty;
    var light_it = lights.iterator();
    while (light_it.next()) |entry| {
        if (entry.value_ptr.count() == 2) {
            try corners.append(allocator, entry.key_ptr.*);
        }
    }

    var pool: std.heap.MemoryPool(Node) = .empty;
    var seen: std.bit_set.Dynamic = try .initEmpty(allocator, max_light + 1);
    var queue: std.DoublyLinkedList = .{};

    const corner = try pool.create(allocator);
    corner.* = .{ .light = corners.items[0], .distance = 0 };
    queue.append(&corner.link);

    var distances: std.ArrayList(usize) = .empty;

    while (queue.popFirst()) |head| {
        const node: *Node = @fieldParentPtr("link", head);
        defer pool.destroy(node);

        if (seen.isSet(node.light)) continue;
        seen.set(node.light);

        if (std.mem.findScalar(usize, corners.items[1..], node.light) != null) {
            try distances.append(allocator, node.distance);
        }

        const entry = lights.get(node.light).?;
        var connections_it = entry.keyIterator();
        while (connections_it.next()) |connection| {
            const next = try pool.create(allocator);
            next.* = .{ .light = connection.*, .distance = node.distance + 1 };
            queue.append(&next.link);
        }
    }

    std.mem.sortUnstable(usize, distances.items, {}, std.sort.asc(usize));

    var candidates: std.AutoHashMap(usize, usize) = .init(allocator);

    for (corners.items) |c| {
        const start = try pool.create(allocator);
        start.* = .{ .light = c, .distance = 0 };
        queue.append(&start.link);
        seen.unsetAll();

        while (queue.popFirst()) |head| {
            const node: *Node = @fieldParentPtr("link", head);
            defer pool.destroy(node);

            if (seen.isSet(node.light)) continue;
            seen.set(node.light);

            const entry = lights.get(node.light).?;
            if (node.distance == distances.items[0]) {
                if (entry.count() == 4) {
                    const e = try candidates.getOrPut(node.light);
                    if (!e.found_existing) {
                        e.value_ptr.* = 1;
                    } else {
                        e.value_ptr.* += 1;
                    }
                }
            }

            var connections_it = entry.keyIterator();
            while (connections_it.next()) |connection| {
                const next = try pool.create(allocator);
                next.* = .{ .light = connection.*, .distance = node.distance + 1 };
                queue.append(&next.link);
            }
        }
    }

    var candidate_it = candidates.iterator();
    while (candidate_it.next()) |entry| {
        if (entry.value_ptr.* == 4) {
            std.debug.print("{d}\n", .{entry.key_ptr.*});
            break;
        }
    }
}

const Node = struct {
    light: usize,
    distance: usize,
    link: std.DoublyLinkedList.Node = .{},
};
