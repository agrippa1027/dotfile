# Repository instructions

Read [read.md](read.md) before changing desktop configuration or helpers. Its
runtime-performance and verification rules apply throughout this repository.

In particular, do not introduce Python into desktop startup, configuration
loading/reloads, hotkeys, hooks, panel actions or polling, including indirect
calls. Use existing native code, compiled helpers, resident Lua or minimal shell
glue as appropriate. Existing manually invoked Python tests and diagnostic tools
do not justify using Python in the desktop runtime.

Use [OMARCHY-PLAN.md](OMARCHY-PLAN.md) as the current roadmap. Keep current status,
proposed work and verification gaps distinct. Preserve unrelated user changes.
