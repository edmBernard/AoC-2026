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

        var number_zeros_part1: usize = 0;
        var number_zeros_part2: usize = 0;
        var current_position: i32 = 50;
        while (it.next()) |line| {
            if (line.len == 0) continue;
            var shift = switch (line[0]) {
                'L' => -try std.fmt.parseInt(i32, line[1..], 10),
                'R' => try std.fmt.parseInt(i32, line[1..], 10),
                else => unreachable,
            };

            // Manage multiloop
            if (@abs(shift) >= 100) {
                number_zeros_part2 += @abs(@divTrunc(shift, 100));
                shift = @rem(shift, 100);
            }

            // Manage crossing zero
            const new_pos: i32 = current_position + shift;
            const new_pos_mod: i32 = @mod(new_pos, 100);
            if (new_pos != new_pos_mod and new_pos_mod != 0 and current_position != 0) {
                number_zeros_part2 += 1;
            }

            // Manage stop on zero
            if (new_pos_mod == 0) {
                number_zeros_part1 += 1;
                number_zeros_part2 += 1;
            }
            current_position = new_pos_mod;
        }

        part1 = number_zeros_part1;
        part2 = number_zeros_part2;
    }
    const tac: i64 = tic.untilNow(io, .awake).toMicroseconds();
    std.log.info("Zig  day01 in {d:>20.2} us : part1={:<16} part2={:<16}", .{ @as(f32, @floatFromInt(tac)) / @as(f32, nrun), part1, part2 });
}
