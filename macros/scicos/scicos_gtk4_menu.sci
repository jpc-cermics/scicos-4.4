// gtk4 version of the scicos menubar and toolbar (scicos_set_uimanager).
//
// GtkUIManager, GtkAction and GtkActionGroup do not exist in gtk4:
// - each scicos action is a GSimpleAction of an action group inserted
//   in the graphic window with prefix "scicos". GAction names only accept
//   letters, digits, '-' and '.': scmenu_cut gives scmenu-cut and
//   $scicos_stop gives dollar-scicos-stop (scicos_gtk4_action_name).
// - the menubar is a GtkPopoverMenuBar built from %scicos_menu
//   (separators give sections of the GMenu).
// - the toolbar is a box of flat buttons with an icon, the buttons are
//   linked to the actions (their sensitivity follows the actions).
// - accelerators are given by a GtkShortcutController.
// - gtk3 action groups sensitivity (scicos_stop or all the actions) is
//   emulated: an action is enabled when its own sensitivity and the
//   sensitivity of its group are true.

function aname=scicos_gtk4_action_name(name)
// scicos action name to a valid GAction name
  aname = strsubst(strsubst(name,'$','dollar-'),'_','-');
endfunction

function icon=scicos_gtk4_icon_name(stock)
// gtk3 stock identifiers of the scicos tables to icon names
  T=["gtk-new","document-new";"gtk-open","document-open";
     "gtk-save","document-save";"gtk-save-as","document-save-as";
     "gtk-zoom-in","zoom-in";"gtk-zoom-out","zoom-out";
     "gtk-zoom-fit","zoom-fit-best";"gtk-zoom-100","zoom-original";
     "gtk-cut","edit-cut";"gtk-copy","edit-copy";"gtk-paste","edit-paste";
     "gtk-go-up","go-up";"gtk-goto-top","go-top";
     "gtk-preferences","preferences-system";"gtk-execute","system-run";
     "gtk-media-play","media-playback-start";"gtk-cancel","media-playback-stop";
     "gtk-quit","application-exit";"gtk-close","window-close";
     "gtk-about","help-about";"gtk-help","help-browser";
     "gtk-refresh","view-refresh";"gtk-clear","edit-clear";
     "gtk-edit","document-properties";"gtk-print-preview","document-print-preview";
     "gtk-print-report","document-print";"gtk-convert","document-revert";
     "gtk-delete","edit-delete";"gtk-find","edit-find";"gtk-undo","edit-undo";
     "gtk-select-all","edit-select-all";"gtk-properties","document-properties"];
  icon = stock;
  k = find(T(:,1)==stock);
  if ~isempty(k) then icon = T(k(1),2);end
endfunction

function [label,icon]=scicos_gtk4_split_label(name,icon)
// "Label|||gtk-stock" gives the label and the stock icon
  label=name;
  k = strindex(name,'|||');
  if ~isempty(k) then
    icon = part(name,k(1)+3:length(name));
    label = part(name,1:k(1)-1);
  end
endfunction

function scicos_gtk4_activate_action(action,parameter,args)
// handler of the scicos actions: as in scicos_activate_action, the
// activation is redirected to the standard menu mechanism.
  win = args(1);
  name = args(2);
  if part(name,1)=='$' then
    nsp_enqueue_command(win,name);
  else
    nsp_enqueue_command(win,sprintf('scicos_tb(%s,%d)',name,win));
  end
endfunction

function menu=scicos_gtk4_menu(L,is_top)
// GMenu from a scicos menu description (see initial_scicos_tables):
// a list of rows [name type action accel stockid] where the "menu"
// row gives the title of the menu and sublists are submenus.
  menu = g_menu_new();
  section = g_menu_new();
  for i=1:length(L)
    if type(L(i),'string')=='SMat' then
      row = L(i);
      if is_top && or(row(3)==["scmenu_up","scmenu_up_to_main_diagram"]) then
	continue;
      end
      select row(2)
       case "menuitem" then
	label = scicos_gtk4_split_label(row(1),"");
	item = g_menu_item_new(label,"scicos."+scicos_gtk4_action_name(row(3)));
	if row(4)<>"" then
	  item.set_attribute_value["accel",g_variant_new_string(row(4))];
	end
	section.append_item[item];
       case "separator" then
	if section.get_n_items[] > 0 then
	  menu.append_section["",section];
	  section = g_menu_new();
	end
      end
    else
      // a submenu: its title is given by its "menu" row
      sub = L(i);
      title = "";
      for j=1:length(sub)
	if type(sub(j),'string')=='SMat' && sub(j)(2)=="menu" then
	  title = sub(j)(1);break;
	end
      end
      section.append_submenu[title,scicos_gtk4_menu(sub,is_top)];
    end
  end
  if section.get_n_items[] > 0 then menu.append_section["",section];end
endfunction

function menubar=scicos_gtk4_menubar(is_top)
// the menubar model: the elements of %scicos_menu are the menus
  model = g_menu_new();
  for i=1:length(%scicos_menu)
    L = %scicos_menu(i);
    title = L(1)(1);
    model.append_submenu[title,scicos_gtk4_menu(L,is_top)];
  end
  menubar = gtk_popover_menu_bar_new_from_model(model);
endfunction

function toolbar=scicos_gtk4_toolbar(is_top)
// a box of flat buttons linked to the actions
  H=scicos_help_menu();
  toolbar = gtk_box_new(GTK.ORIENTATION_HORIZONTAL,spacing=0);
  for i=1:length(%scicos_toolbar)
    row = %scicos_toolbar(i);
    if is_top && (or(row(3)==["scmenu_up","scmenu_up_to_main_diagram"]) || row(1)=="tsep4") then
      continue;
    end
    if row(2)=="separator" then
      toolbar.append[gtk_separator_new(GTK.ORIENTATION_VERTICAL)];
    elseif row(2)=="toolitem" then
      [label,icon]=scicos_gtk4_split_label(row(1),row(5));
      if icon<>"" then
	button = gtk_button_new(icon_name=scicos_gtk4_icon_name(icon));
      else
	button = gtk_button_new(label=label);
      end
      button.set_has_frame[%f];
      button.set_action_name["scicos."+scicos_gtk4_action_name(row(3))];
      ttip = label;
      if H.iskey[label] then ttip=catenate(H(label),sep='\n');end
      button.set_tooltip_text[ttip];
      toolbar.append[button];
    end
  end
  // gtk3 toolbars used large toolbar icons (24 pixels), a gtk4 button
  // uses 16 pixels
  scicos_gtk4_set_icon_size(toolbar,24);
endfunction

function scicos_gtk4_set_menus(is_top)
// replace the menubar of the current graphic window by the scicos
// menubar and toolbar (gtk4 version of scicos_set_uimanager).
  win=xget('window');
  window=nsp_graphic_widget(win);
  // the window contains a vertical box whose first child is a box vb
  // which contains the default menubar of graphic windows
  L=window.get_children[];
  L=L(1).get_children[];
  vb=L(1);
  mb=vb.get_children[];
  // if we already have more than 1 widget we already have a toolbar.
  if length(mb) > 1 then return;end
  mb(1).hide[];
  // the actions
  S=scicos_actions();
  group = g_simple_action_group_new();
  sc = gtk_shortcut_controller_new();
  for gn=["global","scicos_stop"]
    T=S(gn);
    for i=1:size(T,1)
      name=T(i,1);
      aname=scicos_gtk4_action_name(name);
      group.add_action_entries[[aname,"",""]];
      action = group.lookup_action[aname];
      action.connect["activate",scicos_gtk4_activate_action,list(win,name)];
      action.set_data[scicos_group=gn];
      action.set_data[scicos_sensitive=%t];
      accel=T(i,3);
      if accel<>"" then
	ok=execstr('trigger=gtk_shortcut_trigger_parse_string(accel);',errcatch=%t);
	if ok then
	  sc.add_shortcut[gtk_shortcut_new(trigger,gtk_named_action_new("scicos."+aname))];
	else
	  lasterror();
	end
      end
    end
  end
  window.insert_action_group["scicos",group];
  window.add_controller[sc];
  window.set_data[scicos_actions=group];
  window.set_data[scicos_groups_sensitive=hash(global=%t,scicos_stop=%t)];
  // the menubar and the toolbar
  vb.append[scicos_gtk4_menubar(is_top)];
  vb.append[scicos_gtk4_toolbar(is_top)];
endfunction

function scicos_gtk4_action_update(window,action)
// enable action according to its sensitivity and its group sensitivity
  // note: a.method1[a.method2[]] crashes nsp when a is a function
  // argument, intermediate variables are used.
  G = window.get_data['scicos_groups_sensitive'];
  s = action.get_data['scicos_sensitive'];
  gn = action.get_data['scicos_group'];
  action.set_enabled[s && G(gn)];
endfunction

function scicos_gtk4_action_set_sensitivity(window,name,sensitive)
// gtk4 version of scicos_action_set_sensitivity
  if window.check_data['scicos_actions']==%f then return;end
  group = window.get_data['scicos_actions'];
  aname = scicos_gtk4_action_name(name);
  if ~or(group.list_actions[]==aname) then return;end
  action = group.lookup_action[aname];
  action.set_data[scicos_sensitive=sensitive];
  scicos_gtk4_action_update(window,action);
endfunction

function scicos_gtk4_group_set_sensitivity(window,gnames,sensitive)
// gtk4 version of the sensitivity of action groups (gnames)
  if window.check_data['scicos_actions']==%f then return;end
  G = window.get_data['scicos_groups_sensitive'];
  for gn=gnames, G(gn)=sensitive;end
  window.set_data[scicos_groups_sensitive=G];
  group = window.get_data['scicos_actions'];
  names = group.list_actions[];
  for i=1:size(names,'*')
    scicos_gtk4_action_update(window,group.lookup_action[names(i)]);
  end
endfunction

function scicos_gtk4_set_icon_size(widget,size)
// gtk4: the pixbufs of cell renderers are drawn at the icon size given
// by css (16 pixels by default), the block images need larger icons.
  if gtk_get_major_version() < 4 then return;end
  provider = gtk_css_provider_new();
  provider.load_from_data[sprintf("* { -gtk-icon-size: %dpx; }",size),-1];
  context = widget.get_style_context[];
  context.add_provider[provider,600];
endfunction
