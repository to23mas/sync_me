const std = @import("std");

const c = @cImport({
    @cInclude("sys/ioctl.h");
    @cInclude("signal.h");
});

const tui = @import("tui/root.zig");

var needs_redraw = std.atomic.Value(bool).init(false);

fn handleSigwinch(sig: c_int) callconv(.c) void {
    _ = sig;

    var ws_c: c.winsize = undefined;
    _ = c.ioctl(std.fs.File.stdout().handle, c.TIOCGWINSZ, &ws_c);

    needs_redraw.store(true, .release);
}

pub fn main() !void {
    //TODO since stdout will be only in screen module, this should be moved there
    var stdout_buffer: [1024]u8 = undefined;
    var stdout_writer = std.fs.File.stdout().writer(&stdout_buffer);

    const stdout = &stdout_writer.interface;
    //TODO this should be moved to screen module
    try stdout.print(tui.escapeCodes.CursorCodes.Hide, .{});
    defer {
        stdout.print(tui.escapeCodes.CursorCodes.Show, .{}) catch {};
        stdout.flush() catch {};
    }

    var gpa = std.heap.GeneralPurposeAllocator(.{}){};
    const allocator = gpa.allocator();

    defer {
        const result = gpa.deinit();
        if (result == .leak) @panic("memory leak detected");
    }

    var screen = try tui.screen.init(stdout, allocator);
    defer tui.screen.deinit(&screen, allocator);

    std.posix.sigaction(std.posix.SIG.WINCH, &.{
        .handler = .{ .handler = handleSigwinch },
        .mask = std.posix.sigemptyset(),
        .flags = 0,
    }, null);

    try mainLoop(&screen, allocator);
}

fn mainLoop(screen: *tui.screen.Screen, allocator: std.mem.Allocator) !void {
    var border = tui.border.init();
    var decors = [_]tui.Decor{border.decor()};

    var windows = [_]tui.window.Window{
        tui.window.Window{
            .decors = &decors,
            .startY = 0,
            .startX = 0,
            .stopX = (screen.cols - 1) / 2,
            .stopY = screen.rows - 1,
            .bg = 196,
        },
        tui.window.Window{
            .decors = &decors,
            .startY = 0,
            .startX = (screen.cols - 1) / 2,
            .stopX = (screen.cols - 1),
            .stopY = screen.rows - 1,
            .bg = 2,
        }
    };


    // screen.widgets = &widgets;
    screen.windows = &windows;

    screen.flush() catch {};

    const stdin = std.fs.File.stdin();
    const original_termios = try std.posix.tcgetattr(stdin.handle);

    var raw = original_termios;

    raw.lflag.ECHO = false;
    raw.lflag.ICANON = false;

    try std.posix.tcsetattr(stdin.handle, .FLUSH, raw);
    defer std.posix.tcsetattr(stdin.handle, .FLUSH, original_termios) catch {};

    var fds = [_]std.posix.pollfd{
        .{
            .fd = stdin.handle,
            .events = std.posix.POLL.IN,
            .revents = 0,
        },
    };

    while (true) {
        _ = std.posix.poll(&fds, 10) catch 0;
        if (fds[0].revents & std.posix.POLL.IN != 0) {
            var buf: [1]u8 = undefined;
            _ = try stdin.read(&buf);

            switch (buf[0]) {
                // 'j' => try spinner.toggle(),
                // 'k' => try spinner.clear(),
                0x1b => break,
                else => {},
            }
        }

        if (needs_redraw.swap(false, .acq_rel)) {
            try screen.resize(allocator);
            windows[0].stopX = screen.cols - 1;
            windows[0].stopY = screen.rows - 1;

            windows[1].startX = (screen.cols - 1) / 2;
            windows[1].stopX = (screen.cols - 1);
            windows[1].stopY = screen.rows - 1;


            try screen.flush();
        }
    }
}
