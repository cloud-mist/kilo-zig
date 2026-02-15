//! Module that handles the interaction with operating system.

const std = @import("std");
const posix = std.posix;
const linux = std.os.linux;

const STDIN_FILENO = std.posix.STDIN_FILENO;
const STDOUT_FILENO = std.posix.STDOUT_FILENO;

// return terminal previous config.
pub fn enableRawMode() !linux.termios {
    const orgin_termios = try posix.tcgetattr(STDIN_FILENO);

    // 1.make a copy
    var termios = orgin_termios;
    // 2.disable some flags
    termios.lflag.ECHO = false; // dont echo input chars
    termios.lflag.ICANON = false; // read input byte-by-byte instead of line-by-line
    termios.lflag.ISIG = false; // C-c, C-z
    termios.lflag.IEXTEN = false; // C-v
    termios.iflag.IXON = false; // C-c, C-z
    termios.iflag.ICRNL = false; // C-m
    termios.oflag.OPOST = false; //
    termios.iflag.BRKINT = false;
    termios.iflag.INPCK = false; //
    termios.iflag.ISTRIP = false; // diable stripping of 8b
    termios.cflag.CSIZE = .CS8; // char size to 8b

    termios.cc[@intFromEnum(linux.V.MIN)] = 0; // return immediately
    termios.cc[@intFromEnum(linux.V.TIME)] = 10; // wait 1s to input, else quit

    try posix.tcsetattr(STDIN_FILENO, .FLUSH, termios); // set
    return orgin_termios;
}

// restore the original config.
pub fn disableRawMode(termios: linux.termios) void {
    posix.tcsetattr(STDIN_FILENO, .FLUSH, termios) catch @panic("disabing rawMode failed!");
}
