# Root Runit Scripts

This directory contains some runit scripts that require root privileges for
programs that don't have an runit package on Artix Linux by default.

Everything can be setup with

```sh
sudo make install
```

In essence that command copies the folders present here into `/etc/runit/sv/`
and then it links them to `/run/runit/service/`
