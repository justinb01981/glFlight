//
//  glFlight.h
//  gl_flight
//
//  Created by Justin Brady on 2/28/13.
//
//

#ifndef gl_flight_glFlight_h
#define gl_flight_glFlight_h

#include "worldElem.h"

extern int world_inited;
extern int game_paused;
extern int game_terminated_gracefully;
extern unsigned long tex_pass;
extern char* world_data;
extern WorldElem* pWorldElemMyShip;

extern void (*glFlightDrawframeHook)(void);

extern void initGL(void);

void
glFlightFrameStage1(void);

void
glFlightFrameStage2(void);

void
glFlightCamFix(int elem_id);

#endif
