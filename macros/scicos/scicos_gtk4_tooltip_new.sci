// gtk4 version of the block tooltips of cosclick.
//
// With gtk3 the tooltip is a toplevel window moved at the pointer
// position on the screen: windows cannot be positioned in gtk4. The
// tooltip is a GtkPopover attached to the drawing area of the graphic
// window and pointing to the mouse position (converted in pixels).

function w=scicos_gtk4_find_drawing(widget)
// the drawing widget (GtkDrawingArea or GtkGLArea) in widget
  w=[];
  if is(widget,%types.GtkDrawingArea) || is(widget,%types.GtkGLArea) then
    w=widget;return;
  end
  L=widget.get_children[];
  for i=1:length(L)
    w=scicos_gtk4_find_drawing(L(i));
    if type(w,'short')<>'m' then return;end
  end
endfunction

function popover=scicos_gtk4_tooltip_new(o,xc,yc)
// a popover for block o at position (xc,yc) (user coordinates)
// of the current graphic window
  popover=[];
  F=get_current_figure();
  drawing=scicos_gtk4_find_drawing(nsp_graphic_widget(F.id));
  if type(drawing,'short')=='m' then return;end
  [x,y]=scicos_gtk4_f2i(xc,yc);
  popover = gtk_popover_new(drawing);
  popover.set_autohide[%f];
  popover.set_has_arrow[%f];
  popover.set_can_focus[%f];
  popover.set_position[GTK.POS_BOTTOM];
  popover.set_pointing_to[gdk_rectangle_new(x+10,y+10,1,1)];
  label = gtk_label_new(str=o.gui);
  popover.set_child[label];
  popover.set_data[label=label];
  popover.set_data[id=0];
  popover.set_data[id2=0];
endfunction

function scicos_gtk4_tooltip_destroy(popover)
  popover.popdown[];
  popover.unparent[];
endfunction
