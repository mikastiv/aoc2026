const std = @import("std");

pub fn build(b: *std.Build) !void {
    const target = b.standardTargetOptions(.{});
    const optimize = b.standardOptimizeOption(.{});

    const io = b.graph.io;
    const src_dir = "src";
    const input_dir = "input";

    b.dependOnDirectoryContents(b.path(src_dir));

    const dir = try std.Io.Dir.cwd().openDir(io, src_dir, .{ .iterate = true });
    defer dir.close(io);

    var it = dir.iterate();
    while (try it.next(io)) |entry| {
        switch (entry.kind) {
            .file => {
                if (!std.mem.endsWith(u8, entry.name, ".zig")) continue;
                if (!std.mem.startsWith(u8, entry.name, "day")) continue;

                const stem = std.fs.path.stem(entry.name);
                const code_path = b.pathJoin(&.{ src_dir, entry.name });
                const input_path = b.pathJoin(&.{ input_dir, stem });
                const example_path = b.pathJoin(&.{ input_dir, b.fmt("{s}_example", .{stem}) });

                const exe = b.addExecutable(.{
                    .name = stem,
                    .root_module = b.createModule(.{
                        .root_source_file = b.path(code_path),
                        .target = target,
                        .optimize = optimize,
                        .strip = false,
                    }),
                });
                exe.root_module.addAnonymousImport("input", .{ .root_source_file = b.path(input_path) });
                exe.root_module.addAnonymousImport("example", .{ .root_source_file = b.path(example_path) });
                b.installArtifact(exe);

                const run_cmd = b.addRunArtifact(exe);
                run_cmd.step.dependOn(b.getInstallStep());
                run_cmd.addPassthruArgs();

                const day_number = stem["day".len..];
                const run_step = b.step(stem, b.fmt("Run day {s}", .{day_number}));
                run_step.dependOn(&run_cmd.step);
            },
            else => continue,
        }
    }
}
