const screen = @import("../screen.zig");

pub const Widget = struct {
    ptr: *anyopaque,
    renderFn: *const fn (*anyopaque, *screen.Screen) void,

    pub fn render(self: Widget, s: *screen.Screen) void {
        self.renderFn(self.ptr, s);
    }
};
