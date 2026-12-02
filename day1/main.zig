const std = @import("std");
const testing = std.testing;

const util = @import("../util/util.zig");

pub fn main(allocator: std.mem.Allocator, io: std.Io) !void {
    const cwd = try std.Io.Dir.cwd().openDir(io, "day1", .{});
    const file_path = "input.txt";

    const lines = try util.readAllFileLines(allocator, io, cwd, file_path);
    defer {
        for (lines) |line| {
            allocator.free(line);
        }
        allocator.free(lines);
    }

    var res: u32 = try part1(lines, allocator);
    std.debug.print("result part 1: {d}\n", .{res});

    res = try part2(lines, allocator);
    std.debug.print("result part 2: {d}\n", .{res});
}

fn part1(lines: []const []const u8, allocator: std.mem.Allocator) !u32 {
    var count = std.AutoHashMap(u16, u16).init(allocator);
    defer count.deinit();

    const freq = try allocator.alloc(std.ArrayList(u16), lines.len + 1);
    @memset(freq, .empty);
    defer {
        for (0..freq.len) |i| {
            freq[i].deinit(allocator);
        }
        allocator.free(freq);
    }

    for (lines) |line| {
        const id = try std.fmt.parseInt(u16, line, 10);
        const res = try count.getOrPutValue(id, 0);
        res.value_ptr.* += 1;
    }

    var it = count.iterator();

    while (it.next()) |e| {
        const n = e.key_ptr.*;
        const c = e.value_ptr.*;

        try freq[c].append(allocator, n);
    }

    var i = freq.len - 1;
    const k = 3;
    var top_three: std.ArrayList(u16) = .empty;
    defer top_three.deinit(allocator);

    outer: while (i > 0) : (i -= 1) {
        for (freq[i].items) |n| {
            try top_three.append(allocator, n);
            if (top_three.items.len == k) {
                break :outer;
            }
        }
    }

    var res: u32 = 1;
    for (top_three.items) |n| {
        res *= n;
    }

    // std.debug.print("numbers found part 1: {any}\n", .{top_three.items});
    return res;
}

fn part2(lines: []const []const u8, allocator: std.mem.Allocator) !u32 {
    var count = std.AutoHashMap(u16, u16).init(allocator);
    defer count.deinit();

    const freq = try allocator.alloc(std.ArrayList(u16), lines.len + 1);
    @memset(freq, .empty);
    defer {
        for (0..freq.len) |i| {
            freq[i].deinit(allocator);
        }
        allocator.free(freq);
    }

    for (lines) |line| {
        const id = try std.fmt.parseInt(u16, line, 10);
        const res = try count.getOrPutValue(id, 0);
        res.value_ptr.* += 1;
    }

    var it = count.iterator();

    while (it.next()) |e| {
        const n = e.key_ptr.*;
        const c = e.value_ptr.*;

        try freq[c].append(allocator, n);
    }

    var i: usize = 1;
    const k = 3;
    var bottom_three: std.ArrayList(u16) = .empty;
    defer bottom_three.deinit(allocator);

    outer: while (i < freq.len - 1) : (i += 1) {
        for (freq[i].items) |n| {
            try bottom_three.append(allocator, n);
            if (bottom_three.items.len == k) {
                break :outer;
            }
        }
    }

    var res: u32 = 1;
    for (bottom_three.items) |n| {
        res *= n;
    }

    // std.debug.print("numbers found part 2: {any}\n", .{bottom_three.items});
    return res;
}

test "part1" {
    const allocator = testing.allocator;
    const lines = [_][]const u8{
        "57",
        "57",
        "55",
        "57",
        "76",
        "78",
        "57",
        "45",
        "43",
        "78",
        "43",
        "76",
        "43",
        "78",
        "57",
        "45",
        "57",
        "76",
        "43",
        "43",
        "76",
    };
    const res = try part1(&lines, allocator);
    try testing.expectEqual(186276, res);
}

test "part2" {
    const allocator = testing.allocator;
    const lines = [_][]const u8{
        "57",
        "57",
        "55",
        "57",
        "76",
        "78",
        "57",
        "45",
        "43",
        "78",
        "43",
        "76",
        "43",
        "78",
        "57",
        "45",
        "57",
        "76",
        "43",
        "43",
        "76",
    };
    const res = try part2(&lines, allocator);
    try testing.expectEqual(193050, res);
}
