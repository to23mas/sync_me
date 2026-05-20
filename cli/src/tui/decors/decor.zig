const window = @import("../window.zig");

pub const Decor = struct {
    ptr: *anyopaque,
    renderFn: *const fn (
        *anyopaque,
        *window.Window,
        *anyopaque,
        startX: usize,
        startY: usize,
        stopX: usize,
        stopY: usize,
    ) void,

    pub fn render(
        self: Decor,
        window_ptr: *window.Window,
        ctx: *anyopaque,
        startX: usize,
        startY: usize,
        stopX: usize,
        stopY: usize,
    ) void {
        self.renderFn(self.ptr, window_ptr, ctx, startX, startY, stopX, stopY);
    }
};
