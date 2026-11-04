"
" gather file candidates
"
function! unite#sources#projectlocal#helper#gather_candidates_file(path)
  if isdirectory(a:path)
    let files = []
    let target_path_list = s:get_target_path_list(a:path)
    for target in target_path_list
      let target_path = target
      let files += s:get_each_target_path_list(target_path, a:path)
    endfor
  else
    let files = [{
          \ "name" : fnamemodify(a:path, ":t") ,
          \ "path" : a:path
          \ }]
  endif

  return map(files , '{
          \ "word" : v:val.name ,
          \ "kind" : "file" ,
          \ "action__path"      : v:val.path ,
          \ "action__directory" : fnamemodify(v:val.path , ":p:h") ,
          \ }')
endfunction

function! s:get_each_target_path_list(target_path, path_prefix)
    if !isdirectory(a:target_path)
      return [{
            \ "name" : fnamemodify(a:target_path, ":t") ,
            \ "path" : a:target_path
            \ }]
    endif

    let files = []
    for f in split(globpath(a:target_path, '**/*') , '\n')
      if isdirectory(f) | continue | endif
      " dera
      if 1 == s:is_ignore_path(f) | continue | endif
      let files = add(files , 
            \ {'name' : substitute(substitute(f , '^\V' . escape(a:path_prefix, '\'), "" , ""), "^/", "", "") , 'path' : f })
    endfor
    return files
endfunction

function! s:get_target_path_list(path)
    let results = []
    let ignores = g:projectlocal#ignore_top_directories
    for f in split(globpath(a:path, '*') , '\n')
      if 1 == s:is_ignore_top_directories(f) | continue | endif
      let results = add(results, f)
    endfor
    return results
endfunction

function! s:is_ignore_top_directories(path)
    let ignores = g:projectlocal#ignore_top_directories
    for ignore in ignores
        if -1 != match(a:path, ignore) | return 1 | endif
    endfor
    return 0
endfunction

function! s:is_ignore_path(path)
    let ignore_targets = g:projectlocal#ignore_targets
    for target in ignore_targets
        if -1 != match(a:path, target) | return 1 | endif
    endfor
    return 0
endfunction

"
" gather cmd candidates
"
function! unite#sources#projectlocal#helper#gather_candidates_cmd(command, arguments)
  return map(a:arguments , '{
        \ "word" : v:val.word ,
        \ "abbr" : get(v:val , "abbr" , v:val.word) ,
        \ "kind" : "command" ,
        \ "action__command" : s:execute_cmd() . a:command . " " . v:val.word ,
        \ }')
endfunction
"
" gather cmd input candidates
"
function! unite#sources#projectlocal#helper#gather_candidates_cmd_input(command, arguments) 
  return map(a:arguments , '{
        \ "word" : v:val.word ,
        \ "abbr" : get(v:val, "abbr", v:val.word) ,
        \ "kind" : "command" ,
        \ "action__command" : s:create_cmd_input(a:command, v:val.word, get(v:val, "abbr", v:val.word)) ,
        \ }')
endfunction
"
"
function! s:create_cmd_input(cmd, word, abbr)
  return "call unite#sources#projectlocal#helper#execute_cmd_input('". a:.cmd . "','" . a:word . "','" . a:abbr . "')"
endfunction
"
"
function! unite#sources#projectlocal#helper#execute_cmd_input(cmd, word, abbr)
  echohl PmenuSel | echo a:abbr | echohl None
  let msg = input(": ")
  if msg == ''
    echo 'abort' | return
  endif
  execute s:execute_cmd() . ' ' . a:cmd . ' ' . a:word . ' ' . msg
endfunction
"
"
function! s:execute_cmd()
  if g:unite_projectlocal_execute_cmd == '!'
    return '!'
  else
    return g:unite_projectlocal_execute_cmd . ' '
  endif
endfunction


"
" get projectlocal root directory
"
function! unite#sources#projectlocal#helper#projectlocal_root()
  let file = glob(".projectfile")
  if "" != file
    return getcwd()
  endif

  let file = findfile(".projectfile" , "./;")
  if file == "" | return "" | endif
  let dir = substitute(file, '\V.projectfile\$', "", "")
  return  dir
endfunction
