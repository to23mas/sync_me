const std = @import("std");

const c = @cImport({
    @cInclude("sys/ioctl.h");
});

const Codes = @import("escapeCodes.zig");

pub const Widget = @import("widgets/widget.zig").Widget;
pub const Window = @import("window.zig").Window;

pub fn init(
    s: *std.io.Writer,
    a: std.mem.Allocator,
) !Screen {
    const ws = querySize();

    const cells = try a.alloc([]Cell, ws.ws_row);

    for (cells) |*row| {
        row.* = try a.alloc(Cell, ws.ws_col);
        @memset(row.*, Cell{ .ch = ' ' });
    }

    return .{
        .stdout = s,
        .cells = cells,
        // .widgets = &[_]Widget{},
        .windows = &[_]Window{},
        .cols = ws.ws_col,
        .rows = ws.ws_row,
    };
}

pub fn deinit(self: *Screen, a: std.mem.Allocator) void {
    for (self.cells) |row| a.free(row);

    a.free(self.cells);
}

fn querySize() c.winsize {
    var ws: c.winsize = undefined;
    _ = c.ioctl(std.fs.File.stdout().handle, c.TIOCGWINSZ, &ws);

    return ws;
}

pub const Cell = struct {
    ch: u8,
    bg: ?u8 = null,
};

pub const Screen = struct {
    stdout: *std.io.Writer,
    cells: [][]Cell, // y -> x x x x x x x
    windows: []Window,
    cols: usize,
    rows: usize,

    const Self = @This();

    pub fn flush(self: *Self) !void {
        for (self.windows) |*window| {
            window.render(self);
        }

        var current_bg: ?u8 = null;
        for (0..self.rows) |row| {
            for (0..self.cols) |col| {
                const cell = self.cells[row][col];
                if (cell.bg != current_bg) {
                    if (cell.bg) |color| {
                        self.stdout.print(Codes.ColorCodes.SetBg, .{color}) catch {};
                    } else {
                        self.stdout.print(Codes.ColorCodes.ResetBg, .{}) catch {};
                    }
                    current_bg = cell.bg;
                }
                self.stdout.print(Codes.PutCodes.PutChar, .{ row + 1, col + 1, cell.ch }) catch {};
            }
        }
        if (current_bg != null) self.stdout.print(Codes.ColorCodes.ResetBg, .{}) catch {};

        self.stdout.flush() catch {};
    }

    pub fn resize(self: *Screen, a: std.mem.Allocator) !void {
        for (self.cells) |row| a.free(row);
        a.free(self.cells);

        const ws = querySize();
        self.cols = ws.ws_col;
        self.rows = ws.ws_row;

        self.cells = try a.alloc([]Cell, self.rows);
        for (self.cells) |*row| {
            row.* = try a.alloc(Cell, self.cols);
            @memset(row.*, Cell{ .ch = ' ' });
        }
    }
};
