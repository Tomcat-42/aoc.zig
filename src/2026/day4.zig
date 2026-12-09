const std = @import("std");
const mem = std.mem;
const Allocator = std.mem.Allocator;
const Io = std.Io;

const libaoc = @import("libaoc");
const LineIterator = libaoc.Iterator([]const u8, .{ .scalar = '\n' }, struct {
    fn parse(s: []const u8) ![]const u8 {
        return s;
    }
}.parse);

fn length_of_repeated_prefix_that_creates_string(prefix: []const u8, string: []const u8) ?i64 {
    const p = prefix.len;
    for (0..p) |c| {
        var seen: ?u8 = null;
        var idx = c;
        while (idx < string.len) : (idx += p) {
            const ch = string[idx];
            if (ch == '?') continue;
            if (seen) |s| {
                if (s != ch) return null;
            } else seen = ch;
        }
    }
    return @intCast(p);
}

pub fn part1(io: Io, allocator: Allocator, input: []const u8) !?i64 {
    _ = .{ io, allocator };

    var result: i64 = 0;
    var lines: LineIterator = .init(input);
    there: while (try lines.next()) |line| {
        for (1..line.len + 1) |l| {
            if (length_of_repeated_prefix_that_creates_string(line[0..l], line)) |len| {
                result += len;
                continue :there;
            }
        }
    }

    return result;
}

pub fn part2(io: Io, allocator: Allocator, input: []const u8) !?i64 {
    _ = .{ io, allocator, input };

    var line_it: LineIterator = .init(input);
    const lines = try line_it.collect(allocator);
    defer allocator.free(lines);

    const barcode = try mem.concat(allocator, u8, lines);
    defer allocator.free(barcode);

    return res: for (1..barcode.len + 1) |l| {
        if (length_of_repeated_prefix_that_creates_string(barcode[0..l], barcode)) |len| {
            break :res len;
        }
    } else null;
}

test "problem" {
    const io = std.testing.io;
    const allocator = std.testing.allocator;
    const input =
        \\rgbrgbrgbr
        \\?rv
        \\o??v???y
        \\??bg?v??
        \\??b?????
        \\???
    ;

    try std.testing.expectEqual(16, try part1(io, allocator, input));
    try std.testing.expectEqual(null, try part2(io, allocator, input));
}
