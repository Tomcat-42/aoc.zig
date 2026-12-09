const std = @import("std");
const ascii = std.ascii;
const mem = std.mem;
const Allocator = std.mem.Allocator;
const Io = std.Io;

const libaoc = @import("libaoc");

const Waypoint = enum(u8) {
    r = 1,
    o,
    y,
    g,
    b,
    v,

    pub fn from_char(c: u8) !@This() {
        return switch (c) {
            'r' => .r,
            'o' => .o,
            'y' => .y,
            'g' => .g,
            'b' => .b,
            'v' => .v,
            else => {
                std.debug.print("Invalid character: {}\n", .{c});
                return error.InvalidInput;
            },
        };
    }

    pub fn distance(from: @This(), to: @This()) i64 {
        const a: i64 = @backingInt(from);
        const b: i64 = @backingInt(to);
        const diff = @mod(b - a, 6);
        return if (diff == 0) 6 else diff;
    }

    pub fn highest_distances_waypoints_from(from: @This()) []const @This() {
        return switch (from) {
            .r => &.{ .r, .v, .b, .g, .y, .o },
            .o => &.{ .o, .r, .v, .b, .g, .y },
            .y => &.{ .y, .o, .r, .v, .b, .g },
            .g => &.{ .g, .y, .o, .r, .v, .b },
            .b => &.{ .b, .g, .y, .o, .r, .v },
            .v => &.{ .v, .b, .g, .y, .o, .r },
        };
    }
};

pub fn part1(io: Io, allocator: Allocator, input: []const u8) !?i64 {
    _ = .{ io, allocator, input };

    var total: i64 = 0;
    var prev: Waypoint = .r;
    for (mem.trim(u8, input, &ascii.whitespace)) |c| {
        const next: Waypoint = try .from_char(c);
        const dist = prev.distance(next);
        total += dist;
        prev = next;
    }
    return total;
}

pub fn part2(io: Io, allocator: Allocator, input: []const u8) !?i64 {
    _ = .{ io, allocator, input };
    var map: std.EnumMap(Waypoint, i64) = .empty;
    for (mem.trim(u8, input, &ascii.whitespace)) |c| {
        const waypoint: Waypoint = try .from_char(c);
        const value = map.get(waypoint) orelse 0;
        map.put(waypoint, value + 1);
    }

    var total: i64 = 0;
    var current: Waypoint = .r;
    here: while (map.count() > 0) {
        const where_to_go = current.highest_distances_waypoints_from();
        for (where_to_go) |next| if (map.get(next)) |count| {
            const dist = current.distance(next) + (count - 1) * 6;
            total += dist;
            map.remove(next);
            current = next;
            continue :here;
        };
    }

    return total;
}

test "problem" {
    const io = std.testing.io;
    const allocator = std.testing.allocator;

    const inputs: [2][]const []const u8 = .{
        &.{ "roygbv", "vbgyor", "vvvvvv" },
        &.{ "vrvbvg", "groovyyoyo", "roygbvroygbvroygbv" },
    };
    const expected: [2][]const i64 = .{
        &.{ 11, 30, 35 },
        &.{ 33, 55, 103 },
    };

    inline for (.{ 0, 1 }, .{ part1, part2 }) |k, fn_k| inline for (inputs[k], expected[k]) |i, e|
        try std.testing.expectEqual(e, try fn_k(io, allocator, i));
}
