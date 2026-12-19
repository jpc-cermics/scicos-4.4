function inactive_windows_add(path,win)
  // register the graphic window win as an inactive scicos window
  // displaying the (super block) diagram at path.
  // A window number must be associated to only one path: cosclick
  // finds the diagram to navigate to from the window number of an
  // event. Previous entries for win are thus removed first.
  global inactive_windows
  indx=find(win==inactive_windows(2));
  // remove from the end, the indices of the next entries are kept
  for k=indx($:-1:1)
    inactive_windows(1)(k)=null();inactive_windows(2)(k)=[];
  end
  inactive_windows(1)($+1)=path;
  inactive_windows(2)($+1)=win;
endfunction
