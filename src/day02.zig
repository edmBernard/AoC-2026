//  https://github.com/edmBernard/AoC-2026
//  Copyright 2026 Erwan BERNARD
//  Distributed under the Apache License, Version 2.0.

const std = @import("std");
const zyra = @import("zyra");
pub const std_options: std.Options = .{ .log_level = .info };

const Args = struct {
    filename: []const u8,

    pub const zyra = .{
        .name = "day02",
        .about = "Advent of Code 2026 - day02",
        .fields = .{
            .filename = .{ .short = 'f', .help = "Puzzle Text File" },
        },
    };
};

const DIM_COLOR = 6;

inline fn parseColor(c: u8) !i8 {
    return switch (c) {
        'r' => 0,
        'o' => 1,
        'y' => 2,
        'g' => 3,
        'b' => 4,
        'v' => 5,
        else => return error.InvalidColor,
    };
}

inline fn getLeap(previous_index: i8, current_index: i8) usize {
    const leap_book = [DIM_COLOR]usize{ 6, 1, 2, 3, 4, 5 };
    const delta = current_index - previous_index;
    return leap_book[@as(usize, @intCast(@mod(delta, @as(i8, @intCast(DIM_COLOR)))))];
}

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

        var histogram: std.AutoArrayHashMapUnmanaged(i8, usize) = .empty;
        defer histogram.deinit(allocator);

        var previous_color_index: i8 = try parseColor('r');
        for (read_buf) |c| {
            const color_index = parseColor(c) catch {
                break;
            };
            const entry = try histogram.getOrPutValue(allocator, color_index, 0);
            entry.value_ptr.* += 1;

            result_part1 += getLeap(previous_color_index, color_index);

            previous_color_index = color_index;
        }

        previous_color_index = try parseColor('r');
        for ([DIM_COLOR]u8{ 'r', 'v', 'b', 'g', 'y', 'o' }) |c| {
            const color_index = try parseColor(c);
            if (histogram.get(color_index)) |count| {
                result_part2 += DIM_COLOR * (count - 1) + getLeap(previous_color_index, color_index);
                previous_color_index = color_index;
            }
        }
        part1 = result_part1;
        part2 = result_part2;
    }
    const tac: i64 = tic.untilNow(io, .awake).toMicroseconds();
    std.log.info("Zig  day02 in {d:>20.2} us : part1={:<16} part2={:<16}", .{ @as(f32, @floatFromInt(tac)) / @as(f32, nrun), part1, part2 });
}
