// ------------ const ------------
const std = @import("std");
const builtin = @import("builtin");
const linux = @import("./linux.zig");
var orig_termios: std.os.linux.termios = undefined;

// ------------ main ------------
pub fn main() !void {
    // 开启rawmode,程序退出后再设置为以前的设置
    orig_termios = try linux.enableRawMode();
    defer linux.disableRawMode(orig_termios);

    var da = std.heap.DebugAllocator(.{}){};
    defer _ = da.deinit();

    // 看编译模式选择allocator
    // 默认是debug,因为能看到更多的报错信息
    const allocator = switch (builtin.mode) {
        .Debug => da.allocator(),
        else => std.heap.smp_allocator,
    };
    _ = allocator;

    var buf: [1]u8 = undefined;
    while (try readChar(&buf) == 1 and buf[0] != 'q') {}
}

// read from stdin, to buf. return read number
fn readChar(buf: []u8) !usize {
    const stdin = std.posix.STDIN_FILENO;
    return try std.posix.read(stdin, buf);
}

//
// ------------ panic handler ------------
//
pub const panic = std.debug.FullPanic(crashed);
//  disable the rawmode, then panic.
fn crashed(msg: []const u8, trace: ?usize) noreturn {
    linux.disableRawMode(orig_termios);
    std.debug.defaultPanic(msg, trace);
}
//
