# df_safe_url

Pure-Dart SSRF and safe URL validation guard with DNS resolution checks.

## Features

- HTTPS scheme enforcement.
- Userinfo rejection.
- Port validation (default 443 only).
- Blocked host rejection (`localhost`, `.local`, `.internal`).
- Private / restricted IP literal and DNS resolution rejection (loopback, RFC 1918, link-local, CGNAT, ULA, multicast).
- Pluggable `DnsLookup` for testing and custom resolvers.
