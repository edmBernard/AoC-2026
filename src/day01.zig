//  https://github.com/edmBernard/AoC-2026
//  Copyright 2026 Erwan BERNARD
//  Distributed under the Apache License, Version 2.0.

const std = @import("std");
const zyra = @import("zyra");
pub const std_options: std.Options = .{ .log_level = .info };

const Args = struct {
    filename: []const u8,

    pub const zyra = .{
        .name = "day01",
        .about = "Advent of Code 2026 - day01",
        .fields = .{
            .filename = .{ .short = 'f', .help = "Puzzle Text File" },
        },
    };
};

const ByCountDesc = struct {
    counts: []const usize,

    pub fn lessThan(self: ByCountDesc, a: usize, b: usize) bool {
        return self.counts[a] > self.counts[b];
    }
};

pub fn main(init: std.process.Init) !void {
    const io = init.io;
    const allocator = init.arena.allocator();

    var diagnostic: zyra.Diagnostic = undefined;
    const args = zyra.parseProcess(Args, init, .{
        .diagnostic = &diagnostic,
        .auto_help = true,
    }) catch |err| switch (err) {
        error.OutOfMemory => return err,
        error.HelpRequested => {
            var buffer: [1024]u8 = undefined;
            var file_writer: std.Io.File.Writer = .init(.stdout(), io, &buffer);
            const stdout = &file_writer.interface;
            try zyra.writeHelpForProcess(Args, init, stdout, .{});
            try stdout.flush();
            return;
        },
        else => {
            var buffer: [1024]u8 = undefined;
            var file_writer: std.Io.File.Writer = .init(.stderr(), io, &buffer);
            const stderr = &file_writer.interface;
            try zyra.writeDiagnostic(diagnostic, stderr);
            try stderr.writeAll("\nTry '--help' for usage.\n");
            try stderr.flush();
            return err;
        },
    };

    const tic = std.Io.Timestamp.now(io, .awake);
    var part1: u64 = 0;
    var part2: u64 = 0;
    const nrun = 1000;
    for (0..nrun) |_| {
        const read_buf = try std.Io.Dir.cwd().readFileAlloc(io, args.filename, allocator, .limited(1024 * 1024));
        defer allocator.free(read_buf);
        var it = std.mem.splitScalar(u8, read_buf, '\n');

        var result_part1: usize = 1;
        var result_part2: usize = 1;
        var histogram: std.array_hash_map.Auto(u32, usize) = .empty;
        defer histogram.deinit(allocator);

        while (it.next()) |line| {
            if (line.len == 0) continue;
            const value = try std.fmt.parseUnsigned(u32, line, 10);
            const entry = try histogram.getOrPutValue(allocator, value, 0);
            entry.value_ptr.* += 1;
        }
        histogram.sort(ByCountDesc{ .counts = histogram.values() });

        for (histogram.keys()[0..3]) |value| {
            result_part1 *= value;
        }
        for (histogram.keys()[histogram.count() - 3 ..]) |value| {
            result_part2 *= value;
        }
        part1 = result_part1;
        part2 = result_part2;
    }
    const tac: i64 = tic.untilNow(io, .awake).toMicroseconds();
    std.log.info("Zig  day01 in {d:>20.2} us : part1={:<16} part2={:<16}", .{ @as(f32, @floatFromInt(tac)) / @as(f32, nrun), part1, part2 });
}
