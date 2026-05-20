const std = @import("std");

const c = @cImport({
    @cInclude("sys/ioctl.h");
});

pub fn init() Terminal {
    const ws = querySize();
    // std.debug.print("Terminal size: {} cols, {} rows\n", .{ ws.ws_col, ws.ws_row });

    return .{ .cols = ws.ws_col, .rows = ws.ws_row };
}

pub const Terminal = struct {
    cols: usize,
    rows: usize,

    const Self = @This();

    pub fn updateSize(self: *Self) void {
        var ws_c: c.winsize = undefined;
        _ = c.ioctl(std.fs.File.stdout().handle, c.TIOCGWINSZ, &ws_c);

        self.cols = ws_c.ws_col;
        self.rows = ws_c.ws_row;
    }
};

fn querySize() c.winsize {
    var ws: c.winsize = undefined;
    _ = c.ioctl(std.fs.File.stdout().handle, c.TIOCGWINSZ, &ws);

    // std.debug.print("Queried terminal size: {} cols, {} rows\n", .{ ws.ws_col, ws.ws_row });
    return ws;
}


pub const Cell = struct {
    ch: u8,
};

pub const Screen = struct {
    cells: [][]Cell,
    cols: usize,
    rows: usize,

    const Self = @This();



};


