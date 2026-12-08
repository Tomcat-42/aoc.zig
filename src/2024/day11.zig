const std = @import("std");
const mem = std.mem;
const fmt = std.fmt;
const math = std.math;
const heap = std.heap;
const print = std.debug.print;
const assert = std.debug.assert;
const ArrayList = std.ArrayList;
const AutoHashMapUnmanaged = std.AutoHashMapUnmanaged;
const Allocator = mem.Allocator;
const Io = std.Io;

const Stones = struct {
    const MemoEntry = struct { usize, usize };

    list: []usize,
    memo: AutoHashMapUnmanaged(MemoEntry, usize),

    pub fn init(allocator: Allocator, input: []const u8) !Stones {
        var it = mem.tokenizeScalar(u8, input, ' ');
        var stones: ArrayList(usize) = .empty;
        while (it.next()) |v| try stones.append(allocator, try fmt.parseUnsigned(usize, v, 10));

        return .{
            .list = try stones.toOwnedSlice(allocator),
            .memo = .empty,
        };
    }

    pub fn deinit(this: *@This(), allocator: Allocator) void {
        allocator.free(this.list);
        this.memo.deinit(allocator);
    }

    fn process(this: *@This(), allocator: Allocator, n: usize, level: usize) !usize {
        if (this.memo.get(.{ n, level })) |val| return val;
        const val = compute: {
            if (level == 0) break :compute 1;
            if (n == 0) break :compute try this.process(allocator, 1, level - 1);

            const nDigits = numOfDigits(n);
            if (nDigits % 2 == 0) {
                const splitted = splitDigits(n, nDigits);

                const n1 = try this.process(allocator, splitted[0], level - 1);
                const n2 = try this.process(allocator, splitted[1], level - 1);

                break :compute n1 + n2;
            }

            break :compute try this.process(allocator, n * 2024, level - 1);
        };
        try this.memo.put(allocator, .{ n, level }, val);

        return val;
    }

    pub fn simulate(this: *@This(), allocator: Allocator, n: usize) !usize {
        var sum: usize = 0;
        for (this.list) |val| sum += try this.process(allocator, val, n);
        return sum;
    }
};

inline fn splitDigits(n: usize, digits: usize) [2]usize {
    assert(digits % 2 == 0);
    const half = digits / 2;
    const divisor = math.pow(usize, 10, half);

    return .{ n / divisor, n % divisor };
}
inline fn numOfDigits(n: usize) usize {
    assert(n > 0);
    return math.log10(n) + 1;
}

pub fn part1(io: Io, allocator: Allocator, input: []const u8) !?usize {
    _ = io;
    var stones = try Stones.init(allocator, input[0 .. input.len - 1]);
    defer stones.deinit(allocator);

    return try stones.simulate(allocator, 25);
}

pub fn part2(io: Io, allocator: Allocator, input: []const u8) !?usize {
    _ = io;
    var stones = try Stones.init(allocator, input[0 .. input.len - 1]);
    defer stones.deinit(allocator);

    return try stones.simulate(allocator, 75);
}

test "Example Input" {
    const io = std.testing.io;
    const allocator = std.testing.allocator;

    const input =
        \\125 17
        \\
    ;

    try std.testing.expectEqual(55312, try part1(io, allocator, input));
}
