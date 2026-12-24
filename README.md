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
