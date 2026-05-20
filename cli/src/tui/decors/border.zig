const std = @import("std");

const Decor = @import("decor.zig").Decor;

const Window = @import("../window.zig").Window;
const screen = @import("../screen.zig");

const BorderCodes = struct {
    const TopLeft = '┌';
    const TopRight = '┐';
    const BottomLeft = '└';
    const BottomRight = '┘';
    const Horizontal = '─';
    const Vertical = '│';
};

const Border = struct {
    const Self = @This();

    pub fn decor(self: *Border) Decor {
        return .{ .ptr = self, .renderFn = Border.render };
    }

    pub fn render(
        ptr: *anyopaque,
        w: *Window,
        ctx: *anyopaque,
        startX: usize,
        startY: usize,
        stopX: usize,
        stopY: usize,
    ) void {
        const self: *Border = @ptrCast(@alignCast(ptr));
        _ = self;
        const s: *screen.Screen = @ptrCast(@alignCast(ctx));

        if (w.bg) |color| {
            for (startY..stopY + 1) |row| {
                for (startX..stopX + 1) |col| {
                    s.cells[row][col].bg = color;
                }
            }
        }

        s.cells[startY][startX].ch = 'x';
        s.cells[startY][stopX].ch = 'x';
        s.cells[stopY][startX].ch = 'x';
        s.cells[stopY][stopX].ch = 'x';

        for (startX + 1..stopX) |i| {
            s.cells[startY][i].ch = '-';
        }

        for (startX + 1..stopX) |i| {
            s.cells[stopY][i].ch = '-';
        }

        for (startY + 1..stopY) |i| {
            s.cells[i][startX].ch = '|';
        }
        for (startY + 1..stopY) |i| {
            s.cells[i][stopX].ch = '|';
        }
    }

    // pub fn drawBorder(self: *Self) !void {
    //     defer self.stdout.flush() catch {};
    //
    // try self.stdout.print(Codes.PutCodes.PutChar, .{ 1, 1, BorderCodes.TopLeft });
    // try self.stdout.print(Codes.PutCodes.PutChar, .{ 1, self.t.cols, BorderCodes.TopRight });
    // try self.stdout.print(Codes.PutCodes.PutChar, .{ self.t.rows, 1, BorderCodes.BottomLeft });
    // try self.stdout.print(Codes.PutCodes.PutChar, .{ self.t.rows, self.t.cols, BorderCodes.BottomRight });
    // TODO string builder
    // return string
    // let tui.window print it
    // window will be only single thing that can put things on the screen
    //     try self.stdout.print(Codes.PutCodes.PutChar ++ Codes.PutCodes.PutChar ++ Codes.PutCodes.PutChar ++ Codes.PutCodes.PutChar, .{
    //         1,           1,           BorderCodes.TopLeft,
    //         1,           self.t.cols, BorderCodes.TopRight,
    //         self.t.rows, 1,           BorderCodes.BottomLeft,
    //         self.t.rows, self.t.cols, BorderCodes.BottomRight,
    //     });
    //
    //     for (2..self.t.cols) |i| {
    //         try self.stdout.print(Codes.PutCodes.PutChar, .{ 1, i, BorderCodes.Horizontal });
    //     }
    //
    //     for (2..self.t.cols) |i| {
    //         try self.stdout.print(Codes.PutCodes.PutChar, .{ self.t.rows, i, BorderCodes.Horizontal });
    //     }
    //
    //     for (2..self.t.rows) |i| {
    //         try self.stdout.print(Codes.PutCodes.PutChar, .{ i, 1, BorderCodes.Vertical });
    //         try self.stdout.print(Codes.PutCodes.PutChar, .{ i, self.t.cols, BorderCodes.Vertical });
    //     }
    // }
};

pub fn init() Border {
    return Border{};
}
