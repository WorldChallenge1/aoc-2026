const std = @import("std");
const testing = std.testing;

const util = @import("../util/util.zig");

pub fn main(allocator: std.mem.Allocator, io: std.Io) !void {
    const cwd = try std.Io.Dir.cwd().openDir(io, "day2", .{});
    const file_path = "input.txt";

    const lines = try util.readAllFileLines(allocator, io, cwd, file_path);
    defer {
        for (lines) |line| {
            allocator.free(line);
        }
        allocator.free(lines);
    }

    const line = lines[0];

    var res: u32 = try part1(line);
    std.debug.print("result part 1: {d}\n", .{res});

    res = try part2(line);
    std.debug.print("result part 2: {d}\n", .{res});
}

fn part1(line: []const u8) !u32 {
    var cur_waypoint: u8 = 'r';
    var travel_distance: u32 = 0;

    for (line) |waypoint| {
        travel_distance += try distanceToNextWaypoint(cur_waypoint, waypoint);
        cur_waypoint = waypoint;
    }

    return travel_distance;
}

fn part2(line: []const u8) !u32 {
    var travel_distance: u32 = 0;
    var count = [_]u32{ 0, 0, 0, 0, 0, 0 };
    const waypoints = "rvbgyo";

    for (line) |waypoint| {
        const index = try waypointToPos(waypoint) - 1;
        count[index] += 1;
    }

    var last_waypoint: u8 = 'r';

    for (waypoints) |waypoint| {
        const index = try waypointToPos(waypoint) - 1;

        if (count[index] > 0) {
            travel_distance += try distanceToNextWaypoint(last_waypoint, waypoint);
            travel_distance += ((count[index] - 1) * 6);
            last_waypoint = waypoint;
        }
    }

    return travel_distance;
}

fn distanceToNextWaypoint(cur_waypoint: u8, waypoint: u8) !u32 {
    const cur_pos: i32 = @intCast(try waypointToPos(cur_waypoint));
    const waypoint_pos: i32 = @intCast(try waypointToPos(waypoint));

    const distance: i32 = waypoint_pos - cur_pos;

    if (distance == 0) return 6;
    if (distance < 0) return @intCast(6 + distance);
    return @intCast(distance);
}

fn waypointToPos(waypoint: u8) !usize {
    return switch (waypoint) {
        'r' => 1,
        'o' => 2,
        'y' => 3,
        'g' => 4,
        'b' => 5,
        'v' => 6,
        else => {
            std.debug.print("Invalid waypoint: {c}\n", .{waypoint});
            return error.UnrecognizedWaypoint;
        },
    };
}

test "part1: ex 1" {
    const line = "roygbv";
    const expected = 11;
    const actual = try part1(line);

    try testing.expectEqual(expected, actual);
}

test "part1: ex 2" {
    const line = "vbgyor";
    const expected = 30;
    const actual = try part1(line);

    try testing.expectEqual(expected, actual);
}

test "part1: ex 3" {
    const line = "vvvvvv";
    const expected = 35;
    const actual = try part1(line);

    try testing.expectEqual(expected, actual);
}

test "part2: ex 1" {
    const line = "vrvbvg";
    const expected = 33;
    const actual = try part2(line);

    try testing.expectEqual(expected, actual);
}

test "part2: ex 2" {
    const line = "groovyyoyo";
    const expected = 55;
    const actual = try part2(line);

    try testing.expectEqual(expected, actual);
}

test "part2: ex 3" {
    const line = "roygbvroygbvroygbv";
    const expected = 103;
    const actual = try part2(line);

    try testing.expectEqual(expected, actual);
}
