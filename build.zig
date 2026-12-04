const std = @import("std");

pub const std_options: std.Options = .{ .log_level = .info };

pub fn build(b: *std.Build) void {
    // Standard target options allows the person running `zig build` to choose
    // what target to build for. Here we do not override the defaults, which
    // means any target is allowed, and the default is native. Other options
    // for restricting supported target set are available.
    const target = b.standardTargetOptions(.{});

    // Standard release options allow the person running `zig build` to select
    // between Debug, ReleaseSafe, ReleaseFast, and ReleaseSmall.
    const optimize = b.standardOptimizeOption(.{ .preferred_optimize_mode = .ReleaseFast });

    const days = [_][]const u8{
        "day01",
        "day02",
        "day03",
        "day04",
    };

    const zyra = b.dependency("zyra", .{
        .target = target,
        .optimize = optimize,
    });

    const data_filename_option = b.option([]const u8, "filename", "Puzzle Text File");
    const run_all_step = b.step("days", "Run all days");

    for (days) |day| {
        const filename = b.fmt("src/{s}.zig", .{day});
        const exe = b.addExecutable(.{
            .name = day,
            .root_module = b.createModule(.{
                .root_source_file = b.path(filename),
                .target = target,
                .optimize = optimize,
                .imports = &.{.{ .name = "zyra", .module = zyra.module("zyra") }},
            }),
        });
        b.installArtifact(exe);

        const run_exe = b.addRunArtifact(exe);
        if (data_filename_option) |data_filename| {
            run_exe.addArg(data_filename);
        } else {
            run_exe.addFileArg(b.path(b.fmt("data/{s}.txt", .{day})));
        }

        const run_step = b.step(day, "Run the application");
        run_step.dependOn(&run_exe.step);

        run_all_step.dependOn(run_step);
    }
}
