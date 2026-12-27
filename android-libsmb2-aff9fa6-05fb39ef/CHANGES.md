# Changes to libsmb2 for Nsuve on Android

The Android client uses the same C source as the Apple client, based on
upstream commit `aff9fa6ba9f41cfd3c15d184554601ec3f6d8d03`. The two C
patches below are included under LGPL-2.1-or-later. Paths in the historical
patches start with `Dependencies/libsmb2/`. Apply them with `patch -p3` in
an unpacked upstream libsmb2 tree. The separate Swift patches do not apply
to Android.

| # | Patch | Files changed | Date | What it changes |
|---|---|---|---|---|
| 0001 | `0001-client-guest-session-signing.patch` | `Dependencies/libsmb2/include/libsmb2-private.h`, `Dependencies/libsmb2/lib/init.c`, `Dependencies/libsmb2/lib/libsmb2.c`, `Dependencies/libsmb2/lib/pdu.c` | 2026-10-01 | Keeps the server's Guest/Anonymous session flags apart from the signing requirements. A Guest or Anonymous session does not sign, and refuses an explicit client request to sign or encrypt. A connect call with missing arguments, an open socket or a connection in progress is rejected before it changes the session's settings. |
| 0003 | `0003-disconnect-completion-and-status.patch` | `Dependencies/libsmb2/lib/socket.c`, `Dependencies/libsmb2/lib/libsmb2.c` | 2026-10-01 | After a LOGOFF callback closes the socket, the receive loop stops instead of reading from the closed socket. TREE_DISCONNECT and LOGOFF failures report the server's actual status. |

The vendored tree also contains two tests added on 2026-10-01,
`tests/guest-session-policy.c` and `tests/disconnect-lifecycle.c`. They
are not linked into the library. The upstream CI files, `.gitignore`,
`libsmb2.pc.in` and `packaging/RPM/libsmb2.spec.in` were omitted from that
tree. The Android build copies `cmake/libsmb2.pc.cmake` to `libsmb2.pc.in` in
its working directory. There are no further Android changes to the C library.
