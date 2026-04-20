"
" gather candidates
"
function! unite#sources#projectlocal#collector#root#candidates(source)
  let target = a:source.source__projectlocal_root
  return unite#sources#projectlocal#helper#gather_candidates_file(target)
endfunction
