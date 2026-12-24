@tool
extends EditorExportPlugin
## Puts the ad and purchase code, Google's libraries for them and the AdMob IDs into
## Android builds.

const LIBRARIES := ["com.google.android.gms:play-services-ads:25.6.0", "com.android.billingclient:billing:9.2.1"]
## AdMob's app ID and banner ID. Debug builds always use Google's samples, because
## tapping our own real ads while testing could get the account suspended.
const TEST_IDS := ["ca-app-pub-3940256099942544~3347511713", "ca-app-pub-3940256099942544/9214589741"]
const REAL_IDS := ["ca-app-pub-2719124872952257~7784461837", "ca-app-pub-2719124872952257/1717426137"]
const SOURCE := "res://addons/mahjong_ads/java/"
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
	for part: String in ["MahjongAds.java", "MahjongStore.java"]:
		DirAccess.copy_absolute(SOURCE + part, TARGET + "/" + part)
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
	return LIBRARIES


func _get_android_manifest_application_element_contents(_platform: EditorExportPlatform, debug: bool) -> String:
	return """
		<meta-data android:name="org.godotengine.plugin.v2.MahjongAds" android:value="com.emptyfishtank.ads.MahjongAds" />
		<meta-data android:name="org.godotengine.plugin.v2.MahjongStore" android:value="com.emptyfishtank.ads.MahjongStore" />
		<meta-data android:name="com.google.android.gms.ads.APPLICATION_ID" android:value="%s" />
		<meta-data android:name="com.emptyfishtank.ads.BANNER" android:value="%s" />
	""" % (TEST_IDS if debug else REAL_IDS)
