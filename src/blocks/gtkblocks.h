/*
 * Copyright (C) 2026 Jean-Philippe Chancelier Enpc/Cermics
 *
 * small gtk3/gtk4 helpers for the scicos blocks which open a gtk window
 * (gtkrange.c, gtkswitch.c). The gtk version is the one used by nsp
 * (GTK_PKG and cflags given by Makefile.incl).
 *--------------------------------------------------------------------------*/

#ifndef SCICOS_GTKBLOCKS_H
#define SCICOS_GTKBLOCKS_H

#include <gtk/gtk.h>

/* a toplevel window; *window is set to NULL when the window is destroyed
 * (for example closed by the user before the end of the simulation) */

static inline GtkWidget *scicos_gtk_window_new(const char *title, GtkWidget **window)
{
#if GTK_CHECK_VERSION(4,0,0)
  *window = gtk_window_new ();
#else
  *window = gtk_window_new (GTK_WINDOW_TOPLEVEL);
#endif
  gtk_window_set_title (GTK_WINDOW (*window), title);
  g_object_add_weak_pointer (G_OBJECT (*window), (gpointer *) window);
  return *window;
}

static inline void scicos_gtk_window_set_child(GtkWidget *window, GtkWidget *child)
{
#if GTK_CHECK_VERSION(4,0,0)
  gtk_window_set_child (GTK_WINDOW (window), child);
#else
  gtk_container_add (GTK_CONTAINER (window), child);
#endif
}

static inline void scicos_gtk_window_destroy(GtkWidget *window)
{
  if ( window == NULL ) return;
#if GTK_CHECK_VERSION(4,0,0)
  gtk_window_destroy (GTK_WINDOW (window));
#else
  gtk_widget_destroy (window);
#endif
}

static inline void scicos_gtk_window_show(GtkWidget *window)
{
#if GTK_CHECK_VERSION(4,0,0)
  gtk_window_present (GTK_WINDOW (window));
#else
  gtk_widget_show_all (window);
#endif
}

/* append child to a box, expanding in the box direction */

static inline void scicos_gtk_box_append(GtkWidget *box, GtkWidget *child)
{
#if GTK_CHECK_VERSION(4,0,0)
  if (gtk_orientable_get_orientation (GTK_ORIENTABLE (box)) == GTK_ORIENTATION_VERTICAL)
    gtk_widget_set_vexpand (child, TRUE);
  else
    gtk_widget_set_hexpand (child, TRUE);
  gtk_box_append (GTK_BOX (box), child);
#else
  gtk_box_pack_start (GTK_BOX (box), child, TRUE, TRUE, 0);
#endif
}

static inline void scicos_gtk_set_margin(GtkWidget *w, int margin)
{
  gtk_widget_set_margin_start (w, margin);
  gtk_widget_set_margin_end (w, margin);
  gtk_widget_set_margin_top (w, margin);
  gtk_widget_set_margin_bottom (w, margin);
}

#endif /* SCICOS_GTKBLOCKS_H */
