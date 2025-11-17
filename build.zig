const std = @import("std");

pub fn build(b: *std.Build) void {
    const target = b.standardTargetOptions(.{});
    const optimize = b.standardOptimizeOption(.{});

    const module = b.addModule("zigqlite3", .{
        .root_source_file = b.path("src/main.zig"),
        .target = target,
        .optimize = optimize,
        .link_libc = true,
    });

    module.addIncludePath(b.path("src/include/sqlite3"));
    module.addCSourceFile(.{
        .file = b.path("src/include/sqlite3/sqlite3.c"),
    });

    const exe = b.addExecutable(.{
        .name = "example",
        .root_module = b.addModule("example", .{
            .root_source_file = b.path("examples/example.zig"),
            .target = target,
            .optimize = optimize,
            .link_libc = true,
        }),
    });

    exe.root_module.addImport("zigqlite3", module);

    b.installArtifact(exe);

    const run_cmd = b.addRunArtifact(exe);
    run_cmd.step.dependOn(b.getInstallStep());
    const run_step = b.step("run", "Run the example executable");
    run_step.dependOn(&run_cmd.step);

    if (b.args) |args| {
        run_cmd.addArgs(args);
    }

    const mod_test = b.addTest(.{ .root_module = module });
    const run_mod_test = b.addRunArtifact(mod_test);

    const test_step = b.step("test", "Run tests");
    test_step.dependOn(&run_mod_test.step);
}
