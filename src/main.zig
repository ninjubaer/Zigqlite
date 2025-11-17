const std = @import("std");
pub const c = @import("c.zig").c;
pub const DB = @import("db.zig");
pub const open = DB.open;

const zstr = std.mem.span;

pub fn libversion() []const u8 {
    return zstr(c.sqlite3_libversion());
}
pub fn libversion_number() i32 {
    return @intCast(c.sqlite3_libversion_number());
}
pub fn sourceid() []const u8 {
    return zstr(c.sqlite3_sourceid());
}
pub fn sqlite_version() []const u8 {
    return zstr(c.SQLITE_VERSION);
}

test "SQLite DB with formatted output" {
    var db = try DB.open("my-awesome-db.db");
    defer db.close();

    try db.exec("CREATE TABLE IF NOT EXISTS users (id INTEGER PRIMARY KEY, name TEXT);", callback);
    try db.exec("SELECT * FROM users;", callback);
}
fn callback(
    userdata: ?*anyopaque,
    column_count: c_int,
    column_values: [*c][*c]u8,
    column_names: [*c][*c]u8,
) callconv(.c) c_int {
    _ = userdata;
    for (0..@intCast(column_count)) |i| {
        const name_ptr = column_names[i];
        const value_ptr = column_values[i];
        const name_slice = std.mem.span(name_ptr);
        const value_slice = if (value_ptr) |vp| std.mem.span(vp) else "NULL";
        std.debug.print("{s}={s} ", .{ name_slice, value_slice });
    }
    std.debug.print("\n", .{});
    return c.SQLITE_OK;
}
