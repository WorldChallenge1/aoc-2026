const std = @import("std");
const testing = std.testing;

const util = @import("../util/util.zig");

pub fn main(allocator: std.mem.Allocator, io: std.Io) !void {
    const cwd = try std.Io.Dir.cwd().openDir(io, "day4", .{});
    const file_path = "input.txt";

    const lines = try util.readAllFileLines(allocator, io, cwd, file_path);
    defer {
        for (lines) |line| {
            allocator.free(line);
        }
        allocator.free(lines);
    }

    var res: usize = try part1(lines, allocator);
    std.debug.print("result part 1: {d}\n", .{res});

    res = try part2(lines, allocator);
    std.debug.print("result part 2: {d}\n", .{res});
}

fn part1(lines: []const []const u8, allocator: std.mem.Allocator) !usize {
    var result: usize = 0;
    for (lines) |barcode| {
        const instruction_count = try calculateInstructionCount(allocator, barcode);
        result += instruction_count;
    }
    return result;
}

fn part2(lines: []const []const u8, allocator: std.mem.Allocator) !usize {
    const barcode = try util.flattenSlice(u8, allocator, lines);
    defer allocator.free(barcode);
    return try calculateInstructionCount(allocator, barcode);
}

fn calculateInstructionCount(allocator: std.mem.Allocator, barcode: []const u8) !usize {
    var subsequence_buffer = try allocator.alloc(u8, barcode.len);
    defer allocator.free(subsequence_buffer);

    outer: for (1..barcode.len + 1) |sub_sequence_lenght| {
        const subsequence = subsequence_buffer[0..sub_sequence_lenght];
        @memcpy(subsequence, barcode[0..sub_sequence_lenght]);

        var next_sequence_start = sub_sequence_lenght;

        while (next_sequence_start < barcode.len) : (next_sequence_start += sub_sequence_lenght) {
            const next_sequence_end = @min(barcode.len, next_sequence_start + sub_sequence_lenght);
            const next_sub_sequence = barcode[next_sequence_start..next_sequence_end];

            for (0..next_sub_sequence.len) |i| {
                if (next_sub_sequence[i] == '?') continue;
                if (next_sub_sequence[i] == subsequence[i]) continue;
                if (subsequence[i] == '?') {
                    subsequence[i] = next_sub_sequence[i];
                    continue;
                }
                continue :outer;
            }
        }

        return sub_sequence_lenght;
    }
    return 0;
}

test "part1" {
    const allocator = testing.allocator;
    const lines = [_][]const u8{
        "rgbrgbrgbr",
        "?rv",
        "o??v???y",
        "??bg?v??",
        "??b?????",
        "???",
    };
    const expected = 16;
    const actual = try part1(&lines, allocator);
    try testing.expectEqual(expected, actual);
}

test "part2" {
    const allocator = testing.allocator;
    const lines = [_][]const u8{
        "rro??",
        "?g",
        "?g???",
        "??r?????",
        "??g?",
        "??",
        "yy?v?o",
        "???v",
        "b?g??",
        "?y??v?or",
        "????r?o",
        "??",
        "?????",
        "?r??v?r",
    };
    const expected = 16;
    const actual = try part2(&lines, allocator);
    try testing.expectEqual(expected, actual);
}
