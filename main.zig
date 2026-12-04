const std = @import("std");

const day1 = @import("day1/main.zig").main;
const day2 = @import("day2/main.zig").main;
const day3 = @import("day3/main.zig").main;
const day4 = @import("day4/main.zig").main;

pub fn main(init: std.process.Init) !void {
    const allocator = init.arena.allocator();
    const io = init.io;

    var it = try init.minimal.args.iterateAllocator(allocator);
    defer it.deinit();

    _ = it.skip(); // skip the program name

    const day_param = it.next() orelse return {
        showUsage();
        return error.NoDayProvided;
    };
    const day = try std.fmt.parseInt(u8, day_param, 10);

    switch (day) {
        1 => try day1(allocator, io),
        2 => try day2(allocator, io),
        3 => try day3(allocator, io),
        4 => try day4(allocator, io),
        else => return {
            std.debug.print("Could not found a program for the specified day.\n", .{});
            return error.UnrecognizedDay;
        },
    }
}

fn showUsage() void {
    std.debug.print("Example usage: zig run main.zig -- 1\n", .{});
}

test "run all tests" {
    _ = @import("day1/main.zig");
    _ = @import("day2/main.zig");
    _ = @import("day3/main.zig");
    _ = @import("day4/main.zig");
}
