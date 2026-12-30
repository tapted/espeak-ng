#pragma once

#include <esp_heap_caps.h>
#include <stdlib.h>

// Route all eSpeak NG heap allocations (en_dict 168 KB, phontab 64 KB, phonindex 49 KB, etc.)
// explicitly into PSRAM so the rest of the firmware can keep CONFIG_SPIRAM_USE_CAPS_ALLOC=y.
// Note: standard free() in ESP-IDF delegates to heap_caps_free() and handles PSRAM pointers.
static inline void* espeak_psram_malloc(size_t size) {
  return heap_caps_malloc_prefer(size, 2, MALLOC_CAP_SPIRAM | MALLOC_CAP_8BIT, MALLOC_CAP_8BIT);
}

static inline void* espeak_psram_calloc(size_t n, size_t size) {
  return heap_caps_calloc_prefer(n, size, 2, MALLOC_CAP_SPIRAM | MALLOC_CAP_8BIT, MALLOC_CAP_8BIT);
}

static inline void* espeak_psram_realloc(void* ptr, size_t size) {
  return heap_caps_realloc_prefer(ptr, size, 2, MALLOC_CAP_SPIRAM | MALLOC_CAP_8BIT,
                                  MALLOC_CAP_8BIT);
}

#define malloc(sz) espeak_psram_malloc(sz)
#define calloc(n, sz) espeak_psram_calloc((n), (sz))
#define realloc(p, sz) espeak_psram_realloc((p), (sz))
