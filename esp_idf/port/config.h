#pragma once
/* Minimal espeak-ng config for ESP32 phoneme-only (no audio/async/mbrola). */
#define HAVE_MKSTEMP 0
#define USE_ASYNC 0
#define USE_KLATT 0
#define USE_LIBPCAUDIO 0
#define USE_LIBSONIC 0
#define USE_MBROLA 0
#define USE_SPEECHPLAYER 0
#define PACKAGE_VERSION "1.53.0"
/* Override the default fallback macro; real data path is set via espeak_ng_InitializePath(). */
#define PATH_ESPEAK_DATA "/espeak"
