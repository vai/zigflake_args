const std = @import("std");
const process = std.process;

const Args = struct {
    const Self = @This();

    allocator: std.mem.Allocator,
    items: [][:0]u8,

    pub fn init(allocator: std.mem.Allocator) !Args {
        return Args{
            .allocator = allocator,
            .items = try process.argsAlloc(allocator),
        };
    }

    pub fn deinit(self: Self) void {
        defer process.argsFree(self.allocator, self.items);
    }

    pub fn print(self: Self) void {
        for (self.items, 0..) |item, i| {
            std.debug.print("arg[{d}]={s}\n", .{ i, item });
        }
    }
};

pub fn main() !void {
    var gpa = std.heap.GeneralPurposeAllocator(.{}){};
    const allocator = gpa.allocator();
    defer std.debug.assert(gpa.deinit() == .ok);

    const args = try Args.init(allocator);
    defer args.deinit();
    args.print();

    // how to access individual arguments
    for (args.items, 0..) |item, i| {
        std.debug.print("args[{d}] from props={s}\n", .{ i, item });
    }
}
