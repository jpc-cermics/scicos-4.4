/*
 * Copyright (C) 2019-2010 Jean-Philippe Chancelier Enpc/Cermics
 *
 * This library is free software; you can redistribute it and/or
 * modify it under the terms of the GNU General Public
 * License as published by the Free Software Foundation; either
 * version 2 of the License, or (at your option) any later version.
 *
 * This library is distributed in the hope that it will be useful,
 * but WITHOUT ANY WARRANTY; without even the implied warranty of
 * MERCHANTABILITY or FITNESS FOR A PARTICULAR PURPOSE.  See the GNU
 * General Public License for more details.
 *
 * You should have received a copy of the GNU General Public
 * License along with this library; if not, write to the
 * Free Software Foundation, Inc., 59 Temple Place - Suite 330,
 * Boston, MA 02111-1307, USA.
 *
 * a gtkscale block
 *--------------------------------------------------------------------------*/

#include <stdio.h>
#include <stdlib.h>
#include <string.h>
#include <sys/stat.h>
#include <math.h>
#include <time.h>

#include <gtk/gtk.h>
#include "gtkblocks.h"

#include "blocks.h"
#include <nsp/matrix.h>
#include <nsp/imatrix.h>
#include <nsp/cells.h>
#include <nsp/hash.h>
#include <nsp/datas.h>

typedef struct _gtkscale_data gtkscale_data;

struct _gtkscale_data
{
  double value;
  int changed;
  GtkWidget *window;
};

static void create_range_controls (gtkscale_data *D,double initial, double lower, double upper) ;

void scicos_gtkrange_block (scicos_block * block, int flag)
{
  double *rpar = GetRparPtrs (block);
  double *y = GetRealOutPortPtrs (block, 1);
  if (flag == 4)
    {
      gtkscale_data *D;
      if ((D= malloc(sizeof(gtkscale_data)))== NULL)
	{
	  Coserror ("Cannot set up data for gtkscale block\n");
	  return;
	}
      *block->work = D;
      D->value = rpar[0];
      D->changed  = FALSE;
      create_range_controls (D,rpar[0],rpar[1],rpar[2]);
      *y = rpar[0]/ rpar[3];
    }
  else if (flag == 1 || flag == 6 )
    {
      gtkscale_data *D = (gtkscale_data *) (*block->work);
      *y = D->value/ rpar[3];
    }
  else if (flag == 5)
    {
      gtkscale_data *D = (gtkscale_data *) (*block->work);
      if ( D == NULL ) return;
      /* D->window is NULL if the window was closed by the user */
      scicos_gtk_window_destroy(D->window);
      free(D);
      *block->work = NULL;
    }
}

static void  adjustment_value_changed(GtkAdjustment *adjustment,gpointer user_data)
{
  gtkscale_data *D = (gtkscale_data *) user_data;
  double x = gtk_adjustment_get_value (adjustment);
  /* printf("Adjustment changed to %f\n",x); */
  D->changed = TRUE;
  D->value = x;
}

static void create_range_controls (gtkscale_data *D,double initial, double lower, double upper)
{
  GtkWidget *box;
  GtkWidget *scale;
  GtkWidget *hbox;
  GtkAdjustment *adjustment;

  scicos_gtk_window_new ("range controls", &D->window);
  box = gtk_box_new (GTK_ORIENTATION_VERTICAL, 10);
  scicos_gtk_set_margin (box, 10);
  scicos_gtk_window_set_child (D->window, box);

  /* initial, lower,upper, step_incr, page_incr,page size */
  adjustment = gtk_adjustment_new (initial , lower, upper+1.0, 0.1, 1.0, 1.0);
  g_signal_connect (adjustment, "value-changed",
		    G_CALLBACK (adjustment_value_changed),
		    (gpointer) D);

  scale = gtk_scale_new (GTK_ORIENTATION_HORIZONTAL, adjustment);
  gtk_widget_set_size_request (scale, 150, -1);
  gtk_scale_set_digits (GTK_SCALE (scale), 2 );
  gtk_scale_set_draw_value (GTK_SCALE (scale), TRUE);
  scicos_gtk_box_append (box, scale);

  hbox = gtk_box_new (GTK_ORIENTATION_HORIZONTAL, 0);
  scale = gtk_scale_new (GTK_ORIENTATION_VERTICAL, adjustment);
  gtk_widget_set_size_request (scale, -1, 200);
  gtk_scale_set_digits (GTK_SCALE (scale), 2);
  gtk_scale_set_draw_value (GTK_SCALE (scale), TRUE);
  scicos_gtk_box_append (hbox, scale);
  scicos_gtk_box_append (box, hbox);

  scicos_gtk_window_show (D->window);
}
