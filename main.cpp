#define MINIAUDIO_IMPLEMENTATION
#include "miniaudio.h"

int main() {
	ma_result result;
    ma_engine engine;
    ma_engine_config engine_config;
    ma_sound sound;

    engine_config = ma_engine_config_init();
    // engineConfig.pResourceManager = nullptr;

    result = ma_engine_init(&engine_config, &engine);
    if (result != MA_SUCCESS) {
    	printf("Error, Miniaudio failed to initialize Engine, code: %d\n", result);
        return result;
    }

    result = ma_sound_init_from_file(&engine, "test.mp3", 0, NULL, NULL, &sound);
    if (result != MA_SUCCESS) {
    	printf("Error, Miniaudio failed to initialize sound from file, code: %d\n", result);
        return result;
    }

    ma_sound_start(&sound);

    while (ma_sound_is_playing(&sound)) {}

    ma_sound_uninit(&sound);
    // Windows: WASAPI
    // Linux: ALSA, PulseAudio, Pipewire
    // Mac: ??
    // Cross Platform: JACK, Miniaudio
    //
    // Libraries: Soloud, JUCE
}
