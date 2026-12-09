const std = @import("std");
const assert = std.debug.assert;
const math = std.math;
const fmt = std.fmt;
const Allocator = std.mem.Allocator;
const Io = std.Io;

const libaoc = @import("libaoc");

const LineNumberIterator = libaoc.Iterator(usize, .{ .scalar = '\n' }, struct {
    pub fn parseFn(token: []const u8) !usize {
        return fmt.parseInt(usize, token, 10);
    }
}.parseFn);

pub fn part1(io: Io, allocator: Allocator, input: []const u8) !?usize {
    _ = io; // autofix

    var map: std.AutoArrayHashMapUnmanaged(usize, usize) = .empty;
    defer map.deinit(allocator);

    var line_iterator: LineNumberIterator = .init(input);
    while (try line_iterator.next()) |id| {
        const gop = try map.getOrPut(allocator, id);
        gop.value_ptr.* = if (gop.found_existing) gop.value_ptr.* + 1 else 1;
    }

    const KeySortContext = struct {
        values: []const usize,

        pub fn lessThan(this: @This(), a: usize, b: usize) bool {
            return this.values[a] > this.values[b];
        }
    };

    map.sort(KeySortContext{ .values = map.values() });

    const keys = map.keys();
    assert(keys.len >= 3);

    var res: usize = 1;
    for (keys[0..3]) |key| res *= key;

    return res;
}

pub fn part2(io: Io, allocator: Allocator, input: []const u8) !?usize {
    _ = io; // autofix

    var map: std.AutoArrayHashMapUnmanaged(usize, usize) = .empty;
    defer map.deinit(allocator);

    var line_iterator: LineNumberIterator = .init(input);
    while (try line_iterator.next()) |id| {
        const gop = try map.getOrPut(allocator, id);
        gop.value_ptr.* = if (gop.found_existing) gop.value_ptr.* + 1 else 1;
    }

    const KeySortContext = struct {
        values: []const usize,

        pub fn lessThan(this: @This(), a: usize, b: usize) bool {
            return this.values[a] < this.values[b];
        }
    };

    map.sort(KeySortContext{ .values = map.values() });

    const keys = map.keys();
    assert(keys.len >= 3);

    var res: usize = 1;
    for (keys[0..3]) |key| res *= key;

    return res;
}

test "problem" {
    const io = std.testing.io;
    const allocator = std.testing.allocator;
    const input =
        \\57
        \\57
        \\55
        \\57
        \\76
        \\78
        \\57
        \\45
        \\43
        \\78
        \\43
        \\76
        \\43
        \\78
        \\57
        \\45
        \\57
        \\76
        \\43
        \\43
        \\76
    ;

    try std.testing.expectEqual(186276, try part1(io, allocator, input));
    try std.testing.expectEqual(193050, try part2(io, allocator, input));
}
