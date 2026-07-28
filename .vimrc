set nocompatible
scriptencoding utf-8

filetype plugin indent on
syntax enable

set autoindent
set backspace=indent,eol,start
set breakindent
set clipboard=unnamedplus
set colorcolumn=100
set completeopt=menuone,noselect
set cursorline
set encoding=utf-8
set expandtab
set hidden
set history=1000
set ignorecase
set incsearch
set laststatus=2
set listchars=tab:>-,trail:·,nbsp:+
set mouse=a
set number
set scrolloff=4
set shiftwidth=4
set shortmess+=I
set showmatch
set signcolumn=yes
set smartcase
set smartindent
set softtabstop=4
set splitbelow
set splitright
set tabstop=4
set termguicolors
set undofile
set updatetime=300
set wildmode=longest:full,full

let mapleader = ' '
nnoremap <leader>w :write<CR>
nnoremap <leader>q :quit<CR>
nnoremap <leader>n :Lexplore<CR>
nnoremap <Esc> :nohlsearch<CR>

let s:state_home = empty($XDG_STATE_HOME) ? expand('~/.local/state') : $XDG_STATE_HOME
let &undodir = s:state_home . '/vim/undo//'
if !isdirectory(&undodir)
  call mkdir(&undodir, 'p', 0700)
endif

if exists('+belloff')
  set belloff=all
endif

silent! colorscheme habamax