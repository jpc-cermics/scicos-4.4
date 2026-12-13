// gtk4 version of mpopup: GtkMenu does not exist in gtk4, the popup
// menu is a GtkPopoverMenu built from a GMenu. Each entry activates the
// action mpopup.select with the index of the entry as parameter. As
// with gtk3, mpopup waits (gtk_main) until an entry is selected or the
// popup is closed.

function [menu,items]=scicos_gtk4_popup_menu(ll,items)
// GMenu for the mpopup description ll (strings, lists for submenus
// and hash tables with a name field); items(n) gives the label and the
// arguments of entry n.
  menu = g_menu_new();
  for l=ll
    if type(l,'short')=='s' then
      label = l;
      k = strindex(label,'|||');
      if ~isempty(k) then label = part(label,1:k(1)-1);end
      items($+1) = list(label,list());
      menu.append_item[g_menu_item_new(label,sprintf("mpopup.select(''%d'')",length(items)))];
    elseif type(l,'short')=='l' then
      label = l(1);
      k = strindex(label,'|||');
      if ~isempty(k) then label = part(label,1:k(1)-1);end
      [sub,items]=scicos_gtk4_popup_menu(list(l(2:$)),items);
      menu.append_submenu[label,sub];
    elseif type(l,'short')=='h' then
      items($+1) = list(l.name,l);
      menu.append_item[g_menu_item_new(l.name,sprintf("mpopup.select(''%d'')",length(items)))];
    end
  end
endfunction

function scicos_gtk4_popup_select(action,parameter,args)
// an entry is selected
  popover = args(1);
  popover.set_data[selected=evstr(parameter.get_string[])];
  scicos_gtk4_popup_quit(list(popover));
endfunction

function y=scicos_gtk4_popup_quit(args)
// stop the gtk_main of mpopup (once)
  popover = args(1);
  if ~popover.get_data['done'] then
    popover.set_data[done=%t];
    gtk_main_quit();
  end
  y=%f;
endfunction

function scicos_gtk4_popup_closed(popover,args)
// the popup is closed: the selection, if any, is activated after the
// closed signal, thus the main loop is stopped a bit later.
  gtk_timeout_add(50,scicos_gtk4_popup_quit,list(popover));
endfunction

function [x,y]=scicos_gtk4_f2i(xc,yc)
// pixel position, in the drawing area of the current graphic window, of
// the point (xc,yc) given in user coordinates. xchange(xc,yc,'f2i') can
// not be used: it relies on scales which are not kept up to date by the
// new graphics (it gives 32767 and the popup is dismissed). The map is
// affine and is obtained from the inverse conversion of the Axes.
  F=get_current_figure();
  [p0,A]=F.axes_pt[0,0];
  [p1,A]=F.axes_pt[100,100];
  x=round((xc-p0(1))*100/(p1(1)-p0(1)));
  y=round((yc-p0(2))*100/(p1(2)-p0(2)));
endfunction

function [Cmenu,args]=scicos_gtk4_mpopup(ll,pt,parent,pos)
// popup menu for ll attached to parent (by default the drawing area
// of the current graphic window) and pointing to pt (user coordinates
// of the current graphic window) or to pos (pixel coordinates in parent)
// when given.
  Cmenu="Aborted";args=list();
  [model,items]=scicos_gtk4_popup_menu(ll,list());
  if length(items)==0 then return;end
  if type(parent,'short')=='m' then
    F=get_current_figure();
    parent=scicos_gtk4_find_drawing(nsp_graphic_widget(F.id));
    if type(parent,'short')=='m' then return;end
  end
  popover = gtk_popover_menu_new_from_model(model);
  popover.set_parent[parent];
  popover.set_has_arrow[%f];
  if ~isempty(pos) then
    popover.set_pointing_to[gdk_rectangle_new(pos(1),pos(2),1,1)];
  elseif ~isempty(pt) then
    [x,y]=scicos_gtk4_f2i(pt(1),pt(2));
    popover.set_pointing_to[gdk_rectangle_new(x,y,1,1)];
  end
  group = g_simple_action_group_new();
  group.add_action_entries[["select","s",""]];
  action = group.lookup_action["select"];
  action.connect["activate",scicos_gtk4_popup_select,list(popover)];
  popover.insert_action_group["mpopup",group];
  popover.set_data[selected=0];
  popover.set_data[done=%f];
  popover.connect["closed",scicos_gtk4_popup_closed];
  popover.popup[];
  gtk_main();
  n = popover.get_data['selected'];
  popover.unparent[];
  if n==0 then return;end
  Cmenu = items(n)(1);
  args = items(n)(2);
  if type(args,'short')=='h' && args.iskey['cmenu'] then
    Cmenu=args.cmenu;
  end
endfunction

function path=scicos_tree_view_path_at_pos(tree_view,x,y)
// path of the row at position (x,y) of an event in tree_view or None
// (gtk4: event coordinates are widget coordinates and get_path_at_pos
// fails when there is no row at the given position).
  if gtk_get_major_version() >= 4 then
    [x,y]=tree_view.convert_widget_to_bin_window_coords[x,y];
    ok=execstr('path=tree_view.get_path_at_pos[x,y];',errcatch=%t);
    if ~ok then lasterror();path=none_create();end
  else
    path=tree_view.get_path_at_pos[x,y];
  end
endfunction
