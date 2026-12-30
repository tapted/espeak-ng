# ESP-IDF G2P-only eSpeak NG component (included by root CMakeLists.txt when ESP_PLATFORM is set).
set(ESPEAK_ROOT "${CMAKE_CURRENT_SOURCE_DIR}")

set(espeak_files
    common mnemonics error ieee80 compiledata compiledict dictionary
    encoding intonation langopts numbers phoneme phonemelist readclause setlengths
    soundicon spect speech ssml synthdata synthesize tr_languages translate translateword
    voices wavegen espeak_api)

set(sources)
foreach(name IN LISTS espeak_files)
    list(APPEND sources "${ESPEAK_ROOT}/src/libespeak-ng/${name}.c")
endforeach()
foreach(name IN ITEMS case categories ctype proplist scripts tostring)
    list(APPEND sources "${ESPEAK_ROOT}/src/ucd-tools/src/${name}.c")
endforeach()

idf_component_register(
    SRCS ${sources}
    INCLUDE_DIRS "${ESPEAK_ROOT}/src/include"
    PRIV_INCLUDE_DIRS
        "${ESPEAK_ROOT}/esp_idf/port"
        "${ESPEAK_ROOT}/src/libespeak-ng"
        "${ESPEAK_ROOT}/src/ucd-tools/src/include"
    REQUIRES spiffs
    LDFRAGMENTS "${ESPEAK_ROOT}/esp_idf/linker.lf"
)

if(CMAKE_BUILD_EARLY_EXPANSION)
    return()
endif()

target_compile_definitions(${COMPONENT_LIB} PRIVATE HAVE_CONFIG_H)
# Route eSpeak's large dictionary/phoneme table heap allocations explicitly to PSRAM
# so consumers can keep CONFIG_SPIRAM_USE_CAPS_ALLOC=y.
target_compile_options(${COMPONENT_LIB} PRIVATE
    -std=gnu11 -O2 -w -fstack-usage
    -include "${ESPEAK_ROOT}/esp_idf/port/espeak_psram_alloc.h")

spiffs_create_partition_image(espeak "${ESPEAK_ROOT}/esp_idf/data" FLASH_IN_PROJECT)
