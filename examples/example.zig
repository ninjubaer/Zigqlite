const zigqlite = @import("zigqlite3");
const std = @import("std");

pub fn main() !void {
    const db_version = zigqlite.libversion();
    std.debug.print("SQLite Version: {s}\n", .{db_version});

    var db = try zigqlite.open("test.db");
    defer db.close();
    try db.exec(
        \\CREATE TABLE IF NOT EXISTS test_table (id INTEGER PRIMARY KEY, FirstName TEXT, LastName TEXT, Age INTEGER);
        \\INSERT INTO test_table (FirstName, LastName, Age) VALUES ('John', 'Doe', 30);
        \\INSERT INTO test_table (FirstName, LastName, Age) VALUES ('Jane', 'Smith', 25);
        \\INSERT INTO test_table (FirstName, LastName, Age) VALUES ('Alice', 'Johnson', 28);
    , null);
    var stmt = try db.prepare("SELECT * FROM test_table;");
    defer stmt.finalize();

    const results = try stmt.fetchAll(std.heap.page_allocator);
    const column_names = try stmt.getColumnNames(std.heap.page_allocator);
    for (results) |row| {
        for (0..row.len) |i| {
            const col_name = column_names[i];
            const col_value = row[i];
            std.debug.print("{s}={s} ", .{ col_name, col_value });
        }
        std.debug.print("\n", .{});
    }
}
