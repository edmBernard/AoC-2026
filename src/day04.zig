//  https://github.com/edmBernard/AoC-2026
//  Copyright 2026 Erwan BERNARD
//  Distributed under the Apache License, Version 2.0.

const std = @import("std");
const zyra = @import("zyra");
pub const std_options: std.Options = .{ .log_level = .info };

const Args = struct {
    filename: []const u8,

    pub const zyra = .{
        .name = "day04",
        .about = "Advent of Code 2026 - day04",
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

        // part1
        var it = std.mem.splitScalar(u8, read_buf, '\n');
        while (it.next()) |line| {
            if (line.len == 0) continue;
            // std.debug.print("{s} ", .{line});
            outer: for (1..line.len + 1) |pattern_size| {
                var pattern: std.ArrayList(u8) = .empty;
                defer pattern.deinit(allocator);
                try pattern.appendSlice(allocator, line[0..pattern_size]);
                // std.debug.print(". initial pattern {s}\n", .{pattern.items});
                var it_window = std.mem.window(u8, line, pattern_size, pattern_size);
                while (it_window.next()) |window| {
                    const min_len = @min(pattern.items.len, window.len);
                    // std.debug.print(". window {s}\n", .{window});
                    for (pattern.items[0..min_len], window[0..min_len]) |*p1, p2| {
                        if (p1.* == '?' and p2 != '?') {
                            p1.* = p2;
                            // std.debug.print(". {s}\n", .{pattern.items});
                            continue;
                        }
                        if (p1.* == '?' and p2 == '?') {
                            continue;
                        }
                        if (p1.* != '?' and p2 == '?') {
                            continue;
                        }
                        if (p1.* == p2) {
                            continue;
                        }
                        // std.debug.print("! break\n", .{});
                        continue :outer;
                    }
                }

                // std.debug.print("Pattern matched: {s} size {d}\n", .{ pattern.items, pattern.items.len });
                result_part1 += pattern.items.len;
                break; // Exit the outer loop once a pattern has matched
            }
        }

        // part2
        var full_buff: std.ArrayList(u8) = .empty;
        defer full_buff.deinit(allocator);

        var it2 = std.mem.splitScalar(u8, read_buf, '\n');
        while (it2.next()) |line| {
            if (line.len == 0) continue;
            try full_buff.appendSlice(allocator, line);
        }

        // std.debug.print("{s} ", .{line});
        outer: for (1..full_buff.items.len + 1) |pattern_size| {
            var pattern: std.ArrayList(u8) = .empty;
            defer pattern.deinit(allocator);
            try pattern.appendSlice(allocator, full_buff.items[0..pattern_size]);
            // std.debug.print(". initial pattern {s}\n", .{pattern.items});
            var it_window = std.mem.window(u8, full_buff.items, pattern_size, pattern_size);
            while (it_window.next()) |window| {
                const min_len = @min(pattern.items.len, window.len);
                // std.debug.print(". window {s}\n", .{window});
                for (pattern.items[0..min_len], window[0..min_len]) |*p1, p2| {
                    if (p1.* == '?' and p2 != '?') {
                        p1.* = p2;
                        // std.debug.print(". {s}\n", .{pattern.items});
                        continue;
                    }
                    if (p1.* == '?' and p2 == '?') {
                        continue;
                    }
                    if (p1.* != '?' and p2 == '?') {
                        continue;
                    }
                    if (p1.* == p2) {
                        continue;
                    }
                    // std.debug.print("! break\n", .{});
                    continue :outer;
                }
            }

            // std.debug.print("Pattern matched: {s} size {d}\n", .{ pattern.items, pattern.items.len });
            result_part2 += pattern.items.len;
            break; // Exit the outer loop once a pattern has matched
        }

        result_part1 += 0;
        result_part2 += 0;

        part1 = result_part1;
        part2 = result_part2;
    }
    const tac: i64 = tic.untilNow(io, .awake).toMicroseconds();
    std.log.info("Zig  day04 in {d:>20.2} us : part1={:<16} part2={:<16}", .{ @as(f32, @floatFromInt(tac)) / @as(f32, nrun), part1, part2 });
}
