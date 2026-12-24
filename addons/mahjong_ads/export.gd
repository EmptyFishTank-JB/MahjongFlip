@tool
extends EditorExportPlugin
## Puts the ad code, Google's ads SDK and the AdMob app ID into Android builds.

const SDK := "com.google.android.gms:play-services-ads:25.6.0"
const APP_ID := "ca-app-pub-3940256099942544~3347511713"  # Google's sample ID; replace before release
const SOURCE := "res://addons/mahjong_ads/java/MahjongAds.java"
const BUILD := "res://android/build/"
const TOOLS := """
// Mahjong Ads: every part uses the same build tools
subprojects {
	plugins.withId('com.android.library') {
		android.buildToolsVersion = versions.buildTools
	}
}
"""
const TARGET := BUILD + "src/main/java/com/emptyfishtank/ads"


func _get_name() -> String:
	return "MahjongAds"


func _supports_platform(platform: EditorExportPlatform) -> bool:
	return platform is EditorExportPlatformAndroid


## The build folder is made by Godot and isn't in git, so it's topped up every time.
func _export_begin(features: PackedStringArray, _is_debug: bool, _path: String, _flags: int) -> void:
	if "android" not in features or not DirAccess.dir_exists_absolute(BUILD):
		return
	DirAccess.make_dir_recursive_absolute(TARGET)
	DirAccess.copy_absolute(SOURCE, TARGET + "/MahjongAds.java")
	var settings := FileAccess.get_file_as_string(BUILD + "gradle.properties")
	if "sdkDownload" not in settings:  # never fetch the large NDK, which isn't needed
		var file := FileAccess.open(BUILD + "gradle.properties", FileAccess.WRITE)
		file.store_string(settings + "\nandroid.builder.sdkDownload=false\n")
		file.close()
	var script := FileAccess.get_file_as_string(BUILD + "build.gradle")
	if "same build tools" not in script:  # or its smaller parts ask for another version
		var file := FileAccess.open(BUILD + "build.gradle", FileAccess.WRITE)
		file.store_string(script + TOOLS)


func _get_android_dependencies(_platform: EditorExportPlatform, _debug: bool) -> PackedStringArray:
	return [SDK]


func _get_android_manifest_application_element_contents(_platform: EditorExportPlatform, _debug: bool) -> String:
	return """
		<meta-data android:name="org.godotengine.plugin.v2.MahjongAds" android:value="com.emptyfishtank.ads.MahjongAds" />
		<meta-data android:name="com.google.android.gms.ads.APPLICATION_ID" android:value="%s" />
	""" % APP_ID
