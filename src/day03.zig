//  https://github.com/edmBernard/AoC-2026
//  Copyright 2026 Erwan BERNARD
//  Distributed under the Apache License, Version 2.0.

const std = @import("std");
const zyra = @import("zyra");
pub const std_options: std.Options = .{ .log_level = .info };

const Args = struct {
    filename: []const u8,

    pub const zyra = .{
        .name = "day03",
        .about = "Advent of Code 2026 - day03",
        .fields = .{
            .filename = .{ .short = 'f', .help = "Puzzle Text File" },
        },
    };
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

        var result_part1: usize = 0;
        var result_part2: usize = 0;

        const width = std.mem.findScalar(u8, read_buf, '\n') orelse read_buf.len;
        const stride = width + 1;

        for (read_buf, 0..) |c1, idx1| {
            if (c1 != '#') continue;
            const x1 = @mod(idx1, stride);

            for (read_buf[idx1 + 1 ..], idx1 + 1..) |c2, idx2| {
                if (c2 != '#') continue;
                const x2 = @mod(idx2, stride);
                if (x2 <= x1) continue; // only check squares to the right
                const dx = x2 - x1;
                const dy = @divTrunc(idx2, stride) - @divTrunc(idx1, stride);

                if (idx1 + dx * stride - dy + dx + dy * stride >= read_buf.len) continue;

                if (dy > x1) continue; // avoid warping around left side

                if (read_buf[idx1 + dx * stride - dy] != '#') continue;
                if (read_buf[idx1 + dx * stride - dy + dx + dy * stride] != '#') continue;

                result_part1 += if (dy == 0) 1 else 0;
                result_part2 += 1;
            }
        }

        part1 = result_part1;
        part2 = result_part2;
    }
    const tac: i64 = tic.untilNow(io, .awake).toMicroseconds();
    std.log.info("Zig  day03 in {d:>20.2} us : part1={:<16} part2={:<16}", .{ @as(f32, @floatFromInt(tac)) / @as(f32, nrun), part1, part2 });
}
