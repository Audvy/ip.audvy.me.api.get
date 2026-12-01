// Zig 0.13 / 0.14 — std.http.Client and std.json, no packages needed
const std = @import("std");

const IpInfo = struct {
    ip: []const u8,
    ipVersion: u8,
    location: struct {
        city: ?[]const u8 = null,
        region: ?[]const u8 = null,
        country: ?[]const u8 = null,
    },
    network: struct {
        asn: ?u64 = null,
        isp: ?[]const u8 = null,
    },
};

pub fn main() !void {
    var gpa = std.heap.GeneralPurposeAllocator(.{}){};
    defer _ = gpa.deinit();
    const allocator = gpa.allocator();

    var client = std.http.Client{ .allocator = allocator };
    defer client.deinit();

    var body = std.ArrayList(u8).init(allocator);
    defer body.deinit();

    const result = try client.fetch(.{
        .location = .{ .url = "https://ip.audvy.me/api/json" },
        .response_storage = .{ .dynamic = &body },
    });
    if (result.status != .ok) return error.RequestFailed;

    const parsed = try std.json.parseFromSlice(IpInfo, allocator, body.items, .{ .ignore_unknown_fields = true });
    defer parsed.deinit();
    const info = parsed.value;

    const out = std.io.getStdOut().writer();
    try out.print("IP:       {s} (IPv{d})\n", .{ info.ip, info.ipVersion });
    try out.print("Location: {s}, {s}\n", .{ info.location.city orelse "unknown", info.location.country orelse "unknown" });
    try out.print("ISP:      {s}\n", .{info.network.isp orelse "unknown"});
}
