const std = @import("std");
const print = @import("std").debug.print;


pub fn main() !void {
    const allocator = std.heap.page_allocator;

    try readConfigFile(allocator);
}

const P = struct {
    projects: [][]const u8,
};


fn readConfigFile(a: std.mem.Allocator) !void {
    const file = try std.fs.cwd().openFile("projects.json", .{});
    defer file.close();

    const contents = try file.readToEndAlloc(a, 1000);
    defer a.free(contents);

    const parsed = std.json.parseFromSlice(
        P,
        a,
        contents,
        .{},
    ) catch |err| {
        print("JSON parse failed: {s}\n", .{@errorName(err)});
        print("whole error: {any}\n", .{err});
        print("File contents:\n{s}\n", .{contents});
        return;
    };

    defer parsed.deinit();

    for (parsed.value.projects) |project| {
        print("Project: {s}\n", .{project});
    }



    // print("File contents:\n{s}\n", .{contents});
}
