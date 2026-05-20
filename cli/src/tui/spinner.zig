//
// const std = @import("std");
//
// const Terminal = @import("terminal.zig").Terminal;
//
// const EscapeCodes = @import("escapeCodes.zig").EscapeCodes;
//
// const Spinner = struct {
//     stdout: std.io.Writer,
//     t: *Terminal,
//
//     const Self = @This();
//
//     var stop = std.atomic.Value(bool).init(true);
//     const spinner_frames = [_][]const u8{ "⣾", "⣽", "⣻", "⢿", "⡿", "⣟", "⣯", "⣷" };
//     const spinner_double_width_frames = [_][]const u8{ "⣾⣿", "⣽⣿", "⣻⣿", "⢿⣿", "⡿⣿", "⣿⣟", "⣿⣯", "⣿⣷" };
//
//     fn spinner(self: *Self) void {
//         var frame_index: usize = 0;
//         const x = self.t.rows / 2;
//         const y = self.t.cols / 2;
//
//         const frames = if (x % 2 == 1) spinner_frames else spinner_double_width_frames;
//
//         while (!stop.load(.acquire)) {
//             self.stdout.print(EscapeCodes.PutChar, .{ x, y, frames[frame_index] }) catch {};
//             self.stdout.flush() catch {};
//             std.Thread.sleep(100_000_000);
//             frame_index = (frame_index + 1) % frames.len;
//         }
//     }
//
//     fn clear(self: *Self) !void {
//         self.stdout.print(EscapeCodes.PutChar, .{ self.t.rows / 2, self.t.cols / 2, " " ** 100 }) catch {};
//         self.stdout.flush() catch {};
//
//         stop.store(true, .release);
//     }
//
//     fn redraw(self: *Self) !void {
//         self.stopSpinner();
//         try self.startSpinner();
//     }
//
//     fn startSpinner(self: *Self) !void {
//         if (stop.load(.acquire)) {
//             stop.store(false, .release);
//             // TODO there should be only one thread, we should just signal it to start spinning instead of spawning a new one every time
//             const thread = try std.Thread.spawn(.{}, Self.spinner, .{self});
//             thread.detach();
//         }
//     }
//
//     fn stopSpinner(self: *Self) void {
//         _ = self;
//         if (!stop.load(.acquire)) {
//             stop.store(true, .release);
//         }
//     }
//
//     pub fn toggle(self: *Self) !void {
//         switch (stop.load(.acquire)) {
//             true => self.startSpinner() catch {},
//             false => self.stopSpinner(),
//         }
//     }
// };
//
// pub fn init(stdout: std.io.Writer, t: *Terminal) Spinner {
//     return Spinner{ .stdout = stdout, .t = t };
// }
