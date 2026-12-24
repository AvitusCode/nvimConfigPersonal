# Neovim configuration

Press **Space ?** in Normal mode or run `:Hotkeys` to open the shortcut guide.
Search with `/`, move between matches with `n` and `N`, and close with `q` or Escape.

Press `e` to edit [the guide](doc/hotkeys.txt) in a split at the current line.
Save with `:wq` and reopen the guide to see your changes. End section titles
with ` ~`. Indent shortcuts by two spaces and separate them from their
descriptions with at least two spaces.

The guide is handwritten. Editing it changes the instructions only. To change
a binding, edit `lua/core/keymaps.lua`, `lua/core/lsp.lua`, or its plugin spec
in `lua/plugins/`, then update the guide to match.

## C and C++ language servers

Set `server` in [lua/config/cpp.lua](lua/config/cpp.lua) and restart Neovim.
Only one C/C++ server is enabled by this configuration.

| Value | Selection |
| --- | --- |
| `"auto"` (default) | Use clice if it is executable on PATH, otherwise clangd. |
| `"clice"` | Prefer clice and warn when falling back to clangd. |
| `"clangd"` | Use only clangd. |

If neither executable is available, C/C++ language support stays off. Selection
happens at startup. A server crash does not start the other server.

Open a C++ file and run `:checkhealth vim.lsp` to see the attached server.
Press **F4** to switch between source and header. If clice returns several
matches without a preferred file, choose one from the list.

For CMake projects, generate a compilation database with
`cmake -S . -B build -DCMAKE_EXPORT_COMPILE_COMMANDS=ON` so the server sees
your compiler flags and language standard. clice reads `clice.toml` for
project settings. The existing clangd options apply only to clangd.

For unconfigured C++ files Neovim requests C++23 from clice. It skips this
fallback when it finds a compilation database in the root or an immediate
subdirectory, a root `compile_flags.txt`, or a project or user clice config.
Use a compilation database for explicit compiler flags with clice. Restart
the language server after adding build settings so Neovim rechecks them.
