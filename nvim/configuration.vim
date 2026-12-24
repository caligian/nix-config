" This file exists in case my API breaks. I don't want to keep setting the
" same shit over and over again

function! HideWindowIfPossible()
    if winnr('$') > 1
        silent! hide
    elseif tabpagenr("$") > 1
        silent! tabclose
    else
        echo "Cannot hide the last window"
    endif
endfunction

function! DeleteBufferWindowIfPossible()
  let bufnum = bufnr('%')
  let win_count = winnr('$')
  let tab_count = tabpagenr('$')

  " Prevent deleting the last buffer
  if win_count == 1 && tab_count == 1
    echo "Cannot delete the last buffer"
    return
  endif

  silent! execute "bdelete! " . bufnum

  if winnr('$') == 0 && tab_count > 1
    tabclose
  endif
endfunction

function! DeleteBlankBuffers()
  let buffers = getbufinfo()
  for buf in buffers
    if buf.name == ''
      silent! execute 'bdelete! ' . buf.bufnr
    endif
  endfor
endfunction

set mouse=a
set sw=2
set tabstop=2
set sts=2
set expandtab
set autoindent
set number
set relativenumber

aunmenu PopUp

au TextYankPost * silent! lua vim.hl.on_yank {higroup='Visual', timeout=100}
au FileType r,vim,lua,nix,sh,bash,tex,latex,zsh set sw=2 tabstop=2 sts=2 expandtab
au FileType r,vim,lua,nix,sh,bash,tex,latex,zsh set sw=2 tabstop=2 sts=2 expandtab
au FileType python set sw=4 tabstop=4 sts=4 expandtab
au FileType text set textwidth=72
au FileType help noremap <buffer> Q :call HideWindowIfPossible()<CR>
au FileType help noremap <buffer> q :call DeleteBufferWindowIfPossible()<CR>

nnoremap <C-Up> :resize +5 <CR>
nnoremap <C-Down> :resize -5 <CR>
nnoremap <C-Left> :vertical resize -5 <CR>
nnoremap <C-Right> :vertical resize +5 <CR>

nnoremap <Space>bk :call HideWindowIfPossible()<CR>
nnoremap <Space>bQ :bwipeout %<CR>
nnoremap <Space>bq :call DeleteBufferWindowIfPossible()<CR>
nnoremap <Space>bn :bnext<CR>
nnoremap <Space>bp :bprev<CR>
nnoremap <Space>bv :! cat % <bar> wl-copy<CR>
nnoremap <Space>fs :w<CR>
nnoremap <Space>fv :w <bar> luafile %<CR>
nnoremap <Space>fV :w <bar> source %<CR>
nnoremap <C-g> :noh <CR>
nnoremap <M-.> :
vnoremap <M-.> :
nnoremap <M-!> :!

nnoremap <RightMouse> <Nop>
inoremap <RightMouse> <Nop>
vnoremap <RightMouse> <Nop>

set guifont=Hack\ Nerd\ Font\ Mono:h13
