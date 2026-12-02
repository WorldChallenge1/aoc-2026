const std = @import("std");

const day1 = @import("day1/main.zig").main;

pub fn main(init: std.process.Init) !void {
    const allocator = init.arena.allocator();
    const io = init.io;

    try day1(allocator, io);
}

test "run all tests" {
    _ = @import("day1/main.zig");
}
