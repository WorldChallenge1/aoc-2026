const std = @import("std");

pub fn readAllFileLines(allocator: std.mem.Allocator, io: std.Io, cwd: std.Io.Dir, file_path: []const u8) ![]const []const u8 {
    var list: std.ArrayList([]const u8) = .empty;
    defer list.deinit(allocator);

    const input_file = try cwd.openFile(io, file_path, .{ .mode = .read_only });
    defer input_file.close(io);

    var read_buffer: [4096]u8 = undefined;
    var file_reader = input_file.reader(io, &read_buffer);
    const reader = &file_reader.interface;

    while (try reader.takeDelimiter('\n')) |line| {
        const item = try allocator.dupe(u8, line);
        try list.append(allocator, item);
    }

    return try list.toOwnedSlice(allocator);
}

pub fn flattenSlice(comptime T: type, allocator: std.mem.Allocator, slices: []const []const T) ![]T {
    var total_len: usize = 0;
    for (slices) |sub| {
        total_len += sub.len;
    }

    var result = try allocator.alloc(T, total_len);
    var offset: usize = 0;
    for (slices) |sub| {
        @memcpy(result[offset .. offset + sub.len], sub);
        offset += sub.len;
    }

    return result;
}
