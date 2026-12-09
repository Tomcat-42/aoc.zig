const std = @import("std");
const assert = std.debug.assert;
const Allocator = std.mem.Allocator;
const Io = std.Io;

const libaoc = @import("libaoc");
const CharGrid = libaoc.CharGrid;

fn squares(grid: *const CharGrid) i64 {
    assert(grid.rows == grid.cols);
    const size = grid.rows;

    var res: i64 = 0;
    for (0..size) |i| for (0..size) |j| for (1..size) |k| {
        const a = grid.at(@intCast(i), @intCast(j)) orelse continue;
        const b = grid.at(@intCast(i), @intCast(j + k)) orelse continue;
        const c = grid.at(@intCast(i + k), @intCast(j + k)) orelse continue;
        const d = grid.at(@intCast(i + k), @intCast(j)) orelse continue;

        if (a == '#' and b == '#' and c == '#' and d == '#') res += 1;
    };

    return res;
}

fn tilted_squares(grid: *const CharGrid) i64 {
    assert(grid.rows == grid.cols);
    const size = grid.rows;

    var res: i64 = 0;
    for (0..size) |ui| for (0..size) |uj| for (1..size) |uk| for (0..uk) |ut| {
        const i: isize = @intCast(ui);
        const j: isize = @intCast(uj);
        const k: isize = @intCast(uk);
        const t: isize = @intCast(ut);

        const a = grid.at(i, j + t) orelse continue;
        const b = grid.at(i + t, j + k) orelse continue;
        const c = grid.at(i + k, j + k - t) orelse continue;
        const d = grid.at(i + k - t, j) orelse continue;
        if (a == '#' and b == '#' and c == '#' and d == '#') res += 1;
    };
    return res;
}

pub fn part1(io: Io, allocator: Allocator, input: []const u8) !?i64 {
    _ = .{ io, input };
    var grid: CharGrid = try .init(allocator, input);
    defer grid.deinit(allocator);

    return squares(&grid);
}

pub fn part2(io: Io, allocator: Allocator, input: []const u8) !?i64 {
    _ = .{ io, input };

    var grid: CharGrid = try .init(allocator, input);
    defer grid.deinit(allocator);

    return tilted_squares(&grid);
}

test "problem" {
    const io = std.testing.io;
    const allocator = std.testing.allocator;
    const input =
        \\.#...
        \\....#
        \\.....
        \\#....
        \\...#.
    ;

    try std.testing.expectEqual(0, try part1(io, allocator, input));
    try std.testing.expectEqual(1, try part2(io, allocator, input));
}
