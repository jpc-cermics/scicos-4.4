/*
 * Copyright (C) 2019-2014 Jean-Philippe Chancelier Enpc/Cermics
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
 * a gtkswitch block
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

typedef struct _gtkswitch_data gtkswitch_data;

struct _gtkswitch_data
{
  int value; /* value of the switch 1 or 2 */
  int changed;
  GtkWidget *window;
};

static void create_switch_controls (gtkswitch_data *D,int initial);

void scicos_gtkswitch_block (scicos_block * block, int flag)
{
  int *ipar = GetIparPtrs (block);     /* parameters */
  double *y = GetRealOutPortPtrs (block, 1);
  int mu1 = GetInPortRows (block, 1);
  int nu1 = GetInPortCols (block, 1);
  double *u1 = GetRealInPortPtrs (block, 1);
  double *u2 = GetRealInPortPtrs (block, 2);
  if (flag == 4)
    {
      int i;
      gtkswitch_data *D;
      if ((D= malloc(sizeof(gtkswitch_data)))== NULL)
	{
	  Coserror ("Cannot set up data for gtkswitch block\n");
	  return;
	}
      *block->work = D;
      D->value = *ipar;
      D->changed  = FALSE;
      create_switch_controls (D,ipar[0]);
      D->value = *ipar;
      if ( D->value == 1)
	for (i = 0; i < mu1*nu1; i++) y[i] = u1[i];
      else
	for (i = 0; i < mu1*nu1; i++) y[i] = u2[i];
    }
  else if (flag == 1 || flag == 6 )
    {
      int i;
      gtkswitch_data *D = (gtkswitch_data *) (*block->work);
      if (D == NULL || D->value == 1)
	for (i = 0; i < mu1*nu1; i++) y[i] = u1[i];
      else
	for (i = 0; i < mu1*nu1; i++) y[i] = u2[i];
    }
  else if (flag == 5)
    {
      gtkswitch_data *D = (gtkswitch_data *) (*block->work);
      if ( D == NULL ) return;
      /* D->window is NULL if the window was closed by the user */
      scicos_gtk_window_destroy(D->window);
      free(D);
      *block->work = NULL;
    }
}



/* the value is changed by the button which becomes active */

#if GTK_CHECK_VERSION(4,0,0)
#define SCICOS_BUTTON_IS_ACTIVE(b) gtk_check_button_get_active (GTK_CHECK_BUTTON (b))
#else
#define SCICOS_BUTTON_IS_ACTIVE(b) gtk_toggle_button_get_active (GTK_TOGGLE_BUTTON (b))
#endif

static void cb_draw_value1( GtkWidget *button, gtkswitch_data *D)
{
  if ( SCICOS_BUTTON_IS_ACTIVE(button) ) D->value = 1;
}

static void cb_draw_value2( GtkWidget *button, gtkswitch_data *D )
{
  if ( SCICOS_BUTTON_IS_ACTIVE(button) ) D->value = 2;
}

static void create_switch_controls (gtkswitch_data *D,int initial)
{
  GtkWidget *button1, *button2;
  GtkWidget *box;

  scicos_gtk_window_new ("switch controls", &D->window);
  box = gtk_box_new (GTK_ORIENTATION_VERTICAL, 10);
  scicos_gtk_set_margin (box, 10);
  scicos_gtk_window_set_child (D->window, box);

#if GTK_CHECK_VERSION(4,0,0)
  /* gtk4: radio buttons are grouped check buttons */
  button1 = gtk_check_button_new_with_label ("input one");
  button2 = gtk_check_button_new_with_label ("input two");
  gtk_check_button_set_group (GTK_CHECK_BUTTON (button2), GTK_CHECK_BUTTON (button1));
  gtk_check_button_set_active (GTK_CHECK_BUTTON ((initial == 2) ? button2 : button1), TRUE);
#else
  button1 = gtk_radio_button_new_with_label (NULL, "input one");
  button2 = gtk_radio_button_new_with_label_from_widget (GTK_RADIO_BUTTON (button1), "input two");
  gtk_toggle_button_set_active (GTK_TOGGLE_BUTTON ((initial == 2) ? button2 : button1), TRUE);
#endif
  g_signal_connect (button1, "toggled", G_CALLBACK (cb_draw_value1), D);
  g_signal_connect (button2, "toggled", G_CALLBACK (cb_draw_value2), D);
  scicos_gtk_box_append (box, button1);
  scicos_gtk_box_append (box, button2);

  scicos_gtk_window_show (D->window);
}
