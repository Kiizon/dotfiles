syntax on

" Indentation
filetype plugin indent on   " language-aware indenting
set autoindent              " keep the previous line's indent on new lines
set expandtab               " insert spaces instead of tab characters
set tabstop=4               " a tab character displays as 4 columns
set softtabstop=4           " Tab/Backspace move by 4 columns
set shiftwidth=4            " >>, << and auto-indent use 4 columns

" Auto-close brackets and quotes in code files
function! s:NextChar()
  return getline('.')[col('.') - 1]
endfunction

function! s:PrevChar()
  return col('.') > 1 ? getline('.')[col('.') - 2] : ''
endfunction

" Type over a closing char if it's already there instead of doubling it
function! s:Close(char)
  return s:NextChar() ==# a:char ? "\<Right>" : a:char
endfunction

function! s:Quote(char)
  return s:NextChar() ==# a:char ? "\<Right>" : a:char . a:char . "\<Left>"
endfunction

" Enter between {} opens an indented block with the } on its own line
function! s:Enter()
  return s:PrevChar() . s:NextChar() ==# '{}' ? "\<CR>\<Esc>O" : "\<CR>"
endfunction

" Backspace inside an empty pair deletes both halves
function! s:Backspace()
  return index(['()', '[]', '{}', '""'], s:PrevChar() . s:NextChar()) >= 0
        \ ? "\<Del>\<BS>" : "\<BS>"
endfunction

function! s:SetupPairs()
  inoremap <buffer> ( ()<Left>
  inoremap <buffer> [ []<Left>
  inoremap <buffer> { {}<Left>
  inoremap <buffer> <expr> ) <SID>Close(')')
  inoremap <buffer> <expr> ] <SID>Close(']')
  inoremap <buffer> <expr> } <SID>Close('}')
  inoremap <buffer> <expr> " <SID>Quote('"')
  inoremap <buffer> <expr> <CR> <SID>Enter()
  inoremap <buffer> <expr> <BS> <SID>Backspace()
endfunction

augroup code_pairs
  autocmd!
  autocmd FileType java,c,cpp,javascript,typescript,python,json call s:SetupPairs()
augroup END

set showmatch               " briefly highlight the matching bracket

set number                  " show line numbers
