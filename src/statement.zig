const Statement = @This();
const c = @import("c.zig").c;
const std = @import("std");

ptr: ?*c.sqlite3_stmt,
db_ptr: ?*c.sqlite3,

pub fn step(self: Statement) i32 {
    return @intCast(c.sqlite3_step(self.ptr));
}

pub fn fetchAll(self: Statement, allocator: std.mem.Allocator) ![][][]const u8 {
    var rows = try std.ArrayList([][]const u8).initCapacity(allocator, 0);
    defer rows.deinit(allocator);

    while (c.sqlite3_step(self.ptr) == c.SQLITE_ROW) {
        const column_count = c.sqlite3_column_count(self.ptr);
        var row = try std.ArrayList([]const u8).initCapacity(allocator, @intCast(column_count));
        defer row.deinit(allocator);

        for (0..@intCast(column_count)) |i| {
            // Get the value pointer and length
            const col_ptr: [*c]u8 = @constCast(c.sqlite3_column_text(self.ptr, @intCast(i)));
            const col_len = c.sqlite3_column_bytes(self.ptr, @intCast(i));

            if (col_ptr) |_| {
                // Copy data from the temporary SQLite buffer into our allocated memory
                const value_slice = try allocator.dupe(u8, col_ptr[0..@intCast(col_len)]);
                try row.append(allocator, value_slice);
            } else {
                // Handle NULL (Append a zero-length slice to represent NULL)
                try row.append(allocator, &[_]u8{});
            }
        }

        // Add the completed row (a [][]const u8 slice) to the list of all rows
        try rows.append(allocator, try row.toOwnedSlice(allocator));
    }

    // Now, convert the ArrayList of rows into the final [][][]const u8 slice
    return try rows.toOwnedSlice(allocator);
}
pub fn getColumnNames(self: Statement, allocator: std.mem.Allocator) ![]const []const u8 {
    const column_count = c.sqlite3_column_count(self.ptr);
    var names_list = try std.ArrayList([]const u8).initCapacity(allocator, 0);

    for (0..@intCast(column_count)) |i| {
        // sqlite3_column_name returns a pointer to the column name
        const name_ptr = c.sqlite3_column_name(self.ptr, @intCast(i));

        // Convert the C string (null-terminated) to a Zig slice
        const name_slice = std.mem.span(name_ptr);

        // Append a copy of the name to the list (optional, but safer)
        try names_list.append(allocator, name_slice);
    }
    return try names_list.toOwnedSlice(allocator);
}
pub fn finalize(self: *Statement) void {
    _ = c.sqlite3_finalize(self.ptr);
    self.ptr = null;
}
