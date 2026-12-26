#ifndef NX_IOS_H
#define NX_IOS_H
/*
 * iOS services for the shared platform code (switch_port/src, under NX_IOS):
 * ios_port/src/nx_ios.m, which also has iOS's NxHttp_Get (nx_http.h).
 * Platform side only: no game headers. All but that one are called on the
 * main thread, the game's.
 */
#include <stdbool.h>
#include <stddef.h>

/* The folder for the save, settings, log and debug files: the app's
 * Documents, which the player sees in Files (a models.pack can be put there
 * by hand). The packs in it are left out of iCloud's backup. */
const char *NxIos_DataDir(void);

/* The player's first preferred language, as es-ES or pt-BR ("": unknown). */
void NxIos_Language(char *out, size_t size);

/* The screen's density in pixels per inch (for touch sizes). */
float NxIos_PixelsPerInch(void);

/* The GL framebuffer of the window's view, which on iOS is not 0. */
unsigned NxIos_ScreenFramebuffer(void *sdlWindow);

/* The GPU's work sent and finished: before the app leaves the screen, as
 * iOS ends one that still draws behind. */
void NxIos_FinishGraphics(void);

/* What the system covers (notch, Dynamic Island, home indicator): at the top
 * as a fraction of the window's height, and on the side that has more as one
 * of its width. 0 where nothing is covered. */
void NxIos_SafeArea(float *top, float *side);

/* A knock of the phone's haptics, level 1 to 3 (the rumble's). */
void NxIos_Knock(int level);

/* A file chosen by the player in the system's picker (nx_platform.h's
 * PickFile, Picked and PickDone; nx_android.h's, the same values). Picked: 1
 * chosen (said once), -1 nothing, 0 not yet. The file is a copy in tmp/,
 * which PickDone removes. */
bool NxIos_PickFile(void);
int NxIos_Picked(char *path, size_t pathSize, char *name, size_t nameSize);
bool NxIos_IsPicked(const char *path);
void NxIos_PickCancel(void);

#endif
