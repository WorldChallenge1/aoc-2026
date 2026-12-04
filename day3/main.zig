const std = @import("std");
const testing = std.testing;

const util = @import("../util/util.zig");

pub fn main(allocator: std.mem.Allocator, io: std.Io) !void {
    const cwd = try std.Io.Dir.cwd().openDir(io, "day3", .{});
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
    const grid_length = lines.len;
    const grid = lines;
    var result: u32 = 0;

    for (2..grid_length + 1) |square_size| {
        const count = try countSquaresOfSize(allocator, square_size, grid);
        result += count;
    }

    return result;
}

fn part2(lines: []const []const u8, allocator: std.mem.Allocator) !u32 {
    const grid_length = lines.len;
    const grid = lines;
    var result: u32 = 0;

    for (2..grid_length + 1) |square_size| {
        const count = try countSquaresOfSizeRotated(allocator, square_size, grid);
        result += count;
    }

    return result;
}

fn countSquaresOfSize(allocator: std.mem.Allocator, square_size: usize, grid: []const []const u8) !u32 {
    var count: u32 = 0;
    const grid_size = grid.len;

    const squares_corners_to_check = try squaresCornersToCheck(allocator, square_size, grid_size);
    defer allocator.free(squares_corners_to_check);

    for (squares_corners_to_check) |square_corners| {
        if (containsSquare(square_corners, grid)) {
            count += 1;
        }
    }

    return count;
}

fn squaresCornersToCheck(allocator: std.mem.Allocator, square_size: usize, grid_size: usize) ![]const [4][2]usize {
    if (square_size < 2) return error.InvalidSquareLength;

    var list: std.ArrayList([4][2]usize) = .empty;
    defer list.deinit(allocator);

    const x_range = grid_size - square_size + 1;
    const y_range = x_range;

    for (0..x_range) |x_offset| {
        for (0..y_range) |y_offset| {
            const coords = try squareCorners(square_size, .{ .offset_x = x_offset, .offset_y = y_offset });
            try list.append(allocator, coords);
        }
    }
    return list.toOwnedSlice(allocator);
}

fn squareCorners(square_size: usize, offsets: struct { offset_x: usize = 0, offset_y: usize = 0 }) ![4][2]usize {
    if (square_size < 2) return error.InvalidSquareLength;
    const offset_x = offsets.offset_x;
    const offset_y = offsets.offset_y;
    return [4][2]usize{
        [_]usize{ 0 + offset_x, 0 + offset_y },
        [_]usize{ 0 + offset_x, square_size - 1 + offset_y },
        [_]usize{ square_size - 1 + offset_x, 0 + offset_y },
        [_]usize{ square_size - 1 + offset_x, square_size - 1 + offset_y },
    };
}

fn countSquaresOfSizeRotated(allocator: std.mem.Allocator, square_size: usize, grid: []const []const u8) !u32 {
    var count: u32 = 0;
    const grid_size = grid.len;

    const rotated_squares_corners_to_check = try rotatedSquaresCornersToCheck(allocator, square_size, grid_size);
    defer allocator.free(rotated_squares_corners_to_check);

    for (rotated_squares_corners_to_check) |rotated_square_corners| {
        if (containsSquare(rotated_square_corners, grid)) {
            count += 1;
        }
    }

    return count;
}

fn rotatedSquaresCornersToCheck(allocator: std.mem.Allocator, square_size: usize, grid_size: usize) ![]const [4][2]usize {
    if (square_size < 2) return error.InvalidSquareLength;

    var list: std.ArrayList([4][2]usize) = .empty;
    defer list.deinit(allocator);

    const x_range = grid_size - square_size + 1;
    const y_range = x_range;

    for (0..x_range) |x_offset| {
        for (0..y_range) |y_offset| {
            const coords = try squareCorners(square_size, .{ .offset_x = x_offset, .offset_y = y_offset });
            try list.append(allocator, coords);
        }
    }

    const unrotated_coords_len = list.items.len;

    for (2..square_size) |value| {
        for (0..unrotated_coords_len) |i| {
            const coords = list.items[i];
            const rotation_offset = value - 1;
            const rotated_coords = rotatedSquareCorners(rotation_offset, coords);
            try list.append(allocator, rotated_coords);
        }
    }

    return list.toOwnedSlice(allocator);
}

fn rotatedSquareCorners(rotation_offset: usize, coords: [4][2]usize) [4][2]usize {
    return [4][2]usize{
        [_]usize{ coords[0][0], coords[0][1] + rotation_offset },
        [_]usize{ coords[1][0] + rotation_offset, coords[1][1] },
        [_]usize{ coords[2][0] - rotation_offset, coords[2][1] },
        [_]usize{ coords[3][0], coords[3][1] - rotation_offset },
    };
}

fn containsSquare(square_corners: [4][2]usize, grid: []const []const u8) bool {
    for (square_corners) |value| {
        const x = value[0];
        const y = value[1];
        if (grid[x][y] != '#') {
            return false;
        }
    }
    return true;
}

test "part1: one square - ex 1" {
    const allocator = testing.allocator;
    const lines = [_][]const u8{
        "#...#",
        ".....",
        ".....",
        ".....",
        "#...#",
    };
    const actual = try part1(&lines, allocator);
    const expected = 1;
    try testing.expectEqual(expected, actual);
}

test "part1: one square - ex 2" {
    const allocator = testing.allocator;
    const lines = [_][]const u8{
        ".#..#",
        ".....",
        ".....",
        ".#..#",
        ".....",
    };
    const actual = try part1(&lines, allocator);
    const expected = 1;
    try testing.expectEqual(expected, actual);
}

test "part1: one square - ex 3" {
    const allocator = testing.allocator;
    const lines = [_][]const u8{
        ".....",
        ".....",
        ".##..",
        ".##..",
        ".....",
    };
    const actual = try part1(&lines, allocator);
    const expected = 1;
    try testing.expectEqual(expected, actual);
}

test "part1: one square - ex 4" {
    const allocator = testing.allocator;
    const lines = [_][]const u8{
        "#.###",
        ".##.#",
        "##.##",
        ".#.#.",
        ".##.#",
    };
    const actual = try part1(&lines, allocator);
    const expected = 1;
    try testing.expectEqual(expected, actual);
}

test "part1: two squares - ex 1" {
    const allocator = testing.allocator;
    const lines = [_][]const u8{
        "#..#",
        ".##.",
        ".##.",
        "#..#",
    };
    const actual = try part1(&lines, allocator);
    const expected = 2;
    try testing.expectEqual(expected, actual);
}

test "part1: two squares - ex 2" {
    const allocator = testing.allocator;
    const lines = [_][]const u8{
        "#...#",
        ".....",
        "..#.#",
        ".....",
        "#.#.#",
    };
    const actual = try part1(&lines, allocator);
    const expected = 2;
    try testing.expectEqual(expected, actual);
}

test "part1: two squares - ex 3" {
    const allocator = testing.allocator;
    const lines = [_][]const u8{
        "#...#..",
        ".......",
        "..#...#",
        ".......",
        "#...#..",
        ".......",
        "..#...#",
    };
    const actual = try part1(&lines, allocator);
    const expected = 2;
    try testing.expectEqual(expected, actual);
}

test "part1: two squares - ex 4" {
    const allocator = testing.allocator;
    const lines = [_][]const u8{
        ".##..",
        ".##.#",
        ".....",
        "#.##.",
        "..##.",
    };
    const actual = try part1(&lines, allocator);
    const expected = 2;
    try testing.expectEqual(expected, actual);
}

test "part1: 5 squares" {
    const allocator = testing.allocator;
    const lines = [_][]const u8{
        "#.#.#",
        ".....",
        "#.#.#",
        ".....",
        "#.#.#",
    };
    const actual = try part1(&lines, allocator);
    const expected = 5;
    try testing.expectEqual(expected, actual);
}

test "part1: 30 squares" {
    const allocator = testing.allocator;
    const lines = [_][]const u8{
        "#####",
        "#####",
        "#####",
        "#####",
        "#####",
    };
    const actual = try part1(&lines, allocator);
    const expected = 30;
    try testing.expectEqual(expected, actual);
}

test "part2: one square - ex 1" {
    const allocator = testing.allocator;
    const lines = [_][]const u8{
        "#...#",
        ".....",
        ".....",
        ".....",
        "#...#",
    };
    const actual = try part2(&lines, allocator);
    const expected = 1;
    try testing.expectEqual(expected, actual);
}

test "part2: one square - ex 2" {
    const allocator = testing.allocator;
    const lines = [_][]const u8{
        ".#...",
        "....#",
        ".....",
        "#....",
        "...#.",
    };
    const actual = try part2(&lines, allocator);
    const expected = 1;
    try testing.expectEqual(expected, actual);
}

test "part2: one square - ex 3" {
    const allocator = testing.allocator;
    const lines = [_][]const u8{
        "..#..",
        ".....",
        "#...#",
        ".....",
        "..#..",
    };
    const actual = try part2(&lines, allocator);
    const expected = 1;
    try testing.expectEqual(expected, actual);
}

test "part2: one square - ex 4" {
    const allocator = testing.allocator;
    const lines = [_][]const u8{
        "....#..",
        ".......",
        "#......",
        ".......",
        "......#",
        ".......",
        "..#....",
    };
    const actual = try part2(&lines, allocator);
    const expected = 1;
    try testing.expectEqual(expected, actual);
}

test "part2: 6 squares - ex 1" {
    const allocator = testing.allocator;
    const lines = [_][]const u8{
        "#..#..#",
        ".......",
        ".......",
        "#..#..#",
        ".......",
        ".......",
        "#..#..#",
    };
    const actual = try part2(&lines, allocator);
    const expected = 6;
    try testing.expectEqual(expected, actual);
}

test "part2: 6 squares - ex 2" {
    const allocator = testing.allocator;
    const lines = [_][]const u8{
        "..#....",
        "....#..",
        ".#....#",
        "...#...",
        "#....#.",
        "..#....",
        "....#..",
    };
    const actual = try part2(&lines, allocator);
    const expected = 6;
    try testing.expectEqual(expected, actual);
}

test "part2: 5 squares  " {
    const allocator = testing.allocator;
    const lines = [_][]const u8{
        "#.###",
        ".##.#",
        "##.##",
        ".#.#.",
        ".##.#",
    };
    const actual = try part2(&lines, allocator);
    const expected = 5;
    try testing.expectEqual(expected, actual);
}

test "part2: 196 squares  " {
    const allocator = testing.allocator;
    const lines = [_][]const u8{
        "#######",
        "#######",
        "#######",
        "#######",
        "#######",
        "#######",
        "#######",
    };
    const actual = try part2(&lines, allocator);
    const expected = 196;
    try testing.expectEqual(expected, actual);
}

test "squareCoords" {
    const actual = try squareCorners(5, .{});
    try testing.expectEqual([2]usize{ 0, 0 }, actual[0]);
    try testing.expectEqual([2]usize{ 0, 4 }, actual[1]);
    try testing.expectEqual([2]usize{ 4, 0 }, actual[2]);
    try testing.expectEqual([2]usize{ 4, 4 }, actual[3]);

    try testing.expectError(error.InvalidSquareLength, squareCorners(1, .{}));
}

test "containsSquare true" {
    const corners = [4][2]usize{
        [_]usize{ 0, 0 },
        [_]usize{ 0, 1 },
        [_]usize{ 1, 0 },
        [_]usize{ 1, 1 },
    };
    const grid = [_][]const u8{
        "#####",
        "#####",
        "#####",
        "#####",
        "#####",
    };
    const expected = true;
    const actual = containsSquare(corners, &grid);
    try testing.expectEqual(expected, actual);
}

test "containsSquare false" {
    const corners = [4][2]usize{
        [_]usize{ 0, 0 },
        [_]usize{ 0, 1 },
        [_]usize{ 1, 0 },
        [_]usize{ 1, 1 },
    };
    const grid = [_][]const u8{
        ".####",
        "#####",
        "#####",
        "#####",
        "#####",
    };
    const expected = false;
    const actual = containsSquare(corners, &grid);
    try testing.expectEqual(expected, actual);
}

test "countSquaresOfSize sq: 5, gr: 5" {
    const allocator = testing.allocator;
    const square_size = 5;
    const grid = [_][]const u8{
        "#####",
        "#####",
        "#####",
        "#####",
        "#####",
    };
    const expected = 1;
    const actual = try countSquaresOfSize(allocator, square_size, &grid);
    try testing.expectEqual(expected, actual);
}

test "countSquaresOfSize sq: 4, gr: 5" {
    const allocator = testing.allocator;
    const square_size = 4;
    const grid = [_][]const u8{
        "#####",
        "#####",
        "#####",
        "#####",
        "#####",
    };
    const expected = 4;
    const actual = try countSquaresOfSize(allocator, square_size, &grid);
    try testing.expectEqual(expected, actual);
}

test "countSquaresOfSize sq: 3, gr: 5" {
    const allocator = testing.allocator;
    const square_size = 3;
    const grid = [_][]const u8{
        "#####",
        "#####",
        "#####",
        "#####",
        "#####",
    };
    const expected = 9;
    const actual = try countSquaresOfSize(allocator, square_size, &grid);
    try testing.expectEqual(expected, actual);
}

test "countSquaresOfSize sq: 2, gr: 5" {
    const allocator = testing.allocator;
    const square_size = 2;
    const grid = [_][]const u8{
        "#####",
        "#####",
        "#####",
        "#####",
        "#####",
    };
    const expected = 16;
    const actual = try countSquaresOfSize(allocator, square_size, &grid);
    try testing.expectEqual(expected, actual);
}

test "countSquaresOfSizeRotated sq: 3" {
    const allocator = testing.allocator;
    const square_size = 3;
    const grid = [_][]const u8{
        ".#.",
        "#.#",
        ".#.",
    };
    const expected = 1;
    const actual = try countSquaresOfSizeRotated(allocator, square_size, &grid);
    try testing.expectEqual(expected, actual);
}

test "countSquaresOfSizeRotated sq: 4" {
    const allocator = testing.allocator;
    const square_size = 4;
    const grid = [_][]const u8{
        "####",
        "#..#",
        "#..#",
        "####",
    };
    const expected = 3;
    const actual = try countSquaresOfSizeRotated(allocator, square_size, &grid);
    try testing.expectEqual(expected, actual);
}

test "countSquaresOfSizeRotated sq: 5" {
    const allocator = testing.allocator;
    const square_size = 5;
    const grid = [_][]const u8{
        ".###.",
        "#...#",
        "#...#",
        "#...#",
        ".###.",
    };
    const expected = 3;
    const actual = try countSquaresOfSizeRotated(allocator, square_size, &grid);
    try testing.expectEqual(expected, actual);
}
