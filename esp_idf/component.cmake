# ESP-IDF G2P-only eSpeak NG component (included by root CMakeLists.txt when ESP_PLATFORM is set).
set(espeak_files
    common mnemonics error ieee80 compiledata compiledict dictionary
    encoding intonation langopts numbers phoneme phonemelist readclause setlengths
    soundicon spect speech ssml synthdata synthesize tr_languages translate translateword
    voices wavegen espeak_api)

set(sources)
foreach(name IN LISTS espeak_files)
    list(APPEND sources "src/libespeak-ng/${name}.c")
endforeach()
foreach(name IN ITEMS case categories ctype proplist scripts tostring)
    list(APPEND sources "src/ucd-tools/src/${name}.c")
endforeach()

idf_component_register(
    SRCS ${sources}
    INCLUDE_DIRS "src/include"
    PRIV_INCLUDE_DIRS "esp_idf/port" "src/libespeak-ng" "src/ucd-tools/src/include"
    REQUIRES spiffs
    LDFRAGMENTS "esp_idf/linker.lf"
)

if(CMAKE_BUILD_EARLY_EXPANSION)
    return()
endif()

target_compile_definitions(${COMPONENT_LIB} PRIVATE HAVE_CONFIG_H)
# Route eSpeak's large dictionary/phoneme table heap allocations explicitly to PSRAM
# so consumers can keep CONFIG_SPIRAM_USE_CAPS_ALLOC=y.
target_compile_options(${COMPONENT_LIB} PRIVATE
    -std=gnu11 -O2 -w -fstack-usage
    -include "${CMAKE_CURRENT_LIST_DIR}/esp_idf/port/espeak_psram_alloc.h")

spiffs_create_partition_image(espeak "${CMAKE_CURRENT_LIST_DIR}/esp_idf/data" FLASH_IN_PROJECT)
