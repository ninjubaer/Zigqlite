const std = @import("std");
const DB = @This();
const c = @import("c.zig").c;
const Statement = @import("statement.zig");

ptr: ?*c.sqlite3,
pub fn open(filename: []const u8) !DB {
    var db: ?*c.sqlite3 = undefined;
    const res = c.sqlite3_open(filename.ptr, &db);
    if (res != c.SQLITE_OK) {
        return error.OpenFailed;
    }
    return DB{ .ptr = db };
}

pub fn exec(self: *DB, sql: []const u8, callback: ?*const fn (?*anyopaque, c_int, [*c][*c]u8, [*c][*c]u8) callconv(.c) c_int) !void {
    var err_msg: [*c]u8 = null;

    const res = c.sqlite3_exec(self.ptr, sql.ptr, callback, self, &err_msg);
    if (res != c.SQLITE_OK) {
        std.debug.print("SQL execution error: {s}\n", .{std.mem.span(err_msg)});
        return error.ExecFailed;
    }
}

// Inside the DB struct definition
pub fn prepare(self: DB, sql: []const u8) !Statement {
    var stmt_ptr: ?*c.sqlite3_stmt = null;

    const res = c.sqlite3_prepare_v2(self.ptr, sql.ptr, @intCast(sql.len), &stmt_ptr, null);

    if (res != c.SQLITE_OK) {
        defer if (stmt_ptr) |s| {
            _ = c.sqlite3_finalize(s);
        };
        const error_msg_ptr = c.sqlite3_errmsg(self.ptr);
        std.debug.print("SQL prepare error: {s}\n", .{std.mem.span(error_msg_ptr)});
        return error.PrepareFailed;
    }

    return Statement{
        .ptr = stmt_ptr,
        .db_ptr = self.ptr,
    };
}

pub fn close(self: *DB) void {
    if (self.ptr) |db_ptr| {
        _ = c.sqlite3_close(db_ptr);
        self.ptr = null;
    }
}
