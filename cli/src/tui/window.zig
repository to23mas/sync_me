const Decor = @import("decors/decor.zig").Decor;

pub const Window = struct {
    decors: []Decor,
    // title: []const u8,
    startX: usize,
    startY: usize,
    stopX: usize,
    stopY: usize,
    bg: ?u8 = null,

    pub fn render(self: *Window, s: *anyopaque) void {
        for (self.decors) |decor| {
            decor.render(self, s, self.startX, self.startY, self.stopX, self.stopY);
        }

        // s.cells[self.startY][self.startX].ch = 'x';
        // s.cells[self.startY][self.stopX].ch = 'x';
        // s.cells[self.stopY][self.startX].ch = 'x';
        // s.cells[self.stopY][self.stopX].ch = 'x';
    }
};
