//
//  Generated file. Do not edit.
//

// clang-format off

#include "generated_plugin_registrant.h"

#include <flutter_secure_storage_linux/flutter_secure_storage_linux_plugin.h>
#include <flutter_timezone/flutter_timezone_plugin.h>
#include <just_audio_engine/just_audio_engine_plugin.h>
#include <just_gamepads/just_gamepads_plugin.h>

void fl_register_plugins(FlPluginRegistry* registry) {
  g_autoptr(FlPluginRegistrar) flutter_secure_storage_linux_registrar =
      fl_plugin_registry_get_registrar_for_plugin(registry, "FlutterSecureStorageLinuxPlugin");
  flutter_secure_storage_linux_plugin_register_with_registrar(flutter_secure_storage_linux_registrar);
  g_autoptr(FlPluginRegistrar) flutter_timezone_registrar =
      fl_plugin_registry_get_registrar_for_plugin(registry, "FlutterTimezonePlugin");
  flutter_timezone_plugin_register_with_registrar(flutter_timezone_registrar);
  g_autoptr(FlPluginRegistrar) just_audio_engine_registrar =
      fl_plugin_registry_get_registrar_for_plugin(registry, "JustAudioEnginePlugin");
  just_audio_engine_plugin_register_with_registrar(just_audio_engine_registrar);
  g_autoptr(FlPluginRegistrar) just_gamepads_registrar =
      fl_plugin_registry_get_registrar_for_plugin(registry, "JustGamepadsPlugin");
  just_gamepads_plugin_register_with_registrar(just_gamepads_registrar);
}
