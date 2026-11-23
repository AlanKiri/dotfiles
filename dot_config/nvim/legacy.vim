" Vimscript config, sourced from init.lua.
" Put legacy Vimscript settings/mappings here.
"
set clipboard+=unnamedplus
nnoremap q: <Nop>

autocmd FileType text setlocal wrap linebreak
autocmd FileType text nnoremap <buffer> j gj
autocmd FileType text nnoremap <buffer> k gk
