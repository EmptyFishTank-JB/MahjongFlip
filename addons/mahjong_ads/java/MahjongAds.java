package com.emptyfishtank.ads;

import android.app.Activity;
import android.content.pm.PackageManager;
import android.util.Log;
import android.view.View;
import android.widget.FrameLayout;

import com.google.android.gms.ads.AdListener;
import com.google.android.gms.ads.AdRequest;
import com.google.android.gms.ads.AdSize;
import com.google.android.gms.ads.AdView;
import com.google.android.gms.ads.LoadAdError;
import com.google.android.gms.ads.MobileAds;

import org.godotengine.godot.Godot;
import org.godotengine.godot.plugin.GodotPlugin;
import org.godotengine.godot.plugin.UsedByGodot;

/** Shows one banner ad over the strip that scripts/ads.gd keeps free. */
public class MahjongAds extends GodotPlugin {
	private static final String TAG = "MahjongAds";

	private FrameLayout layer;
	private AdView banner;
	private int bannerWidth;

	public MahjongAds(Godot godot) {
		super(godot);
	}

	@Override
	public String getPluginName() {
		return "MahjongAds";
	}

	@Override
	public View onMainCreate(Activity activity) {
		layer = new FrameLayout(activity);
		new Thread(() -> MobileAds.initialize(activity, status -> Log.i(TAG, "ready"))).start();
		return layer;
	}

	/** The banner's ad unit ID, which export.gd puts in the manifest. */
	private String unit() {
		Activity activity = getActivity();
		try {
			return activity.getPackageManager().getApplicationInfo(activity.getPackageName(),
					PackageManager.GET_META_DATA).metaData.getString("com.emptyfishtank.ads.BANNER");
		} catch (PackageManager.NameNotFoundException e) {
			throw new IllegalStateException(e);  // can't happen: it's this app
		}
	}

	private AdSize sizeFor(int width) {
		float density = getActivity().getResources().getDisplayMetrics().density;
		return AdSize.getCurrentOrientationAnchoredAdaptiveBannerAdSize(getActivity(), (int) (width / density));
	}

	/** Height in pixels of a banner this many pixels wide. */
	@UsedByGodot
	public int bannerHeight(int width) {
		return getActivity() == null ? 0 : sizeFor(width).getHeightInPixels(getActivity());
	}

	@UsedByGodot
	public void showBanner(int x, int y, int width) {
		runOnUiThread(() -> {
			if (layer == null) {
				return;
			}
			if (banner == null || bannerWidth != width) {  // an ad can't change size
				removeBanner();
				bannerWidth = width;
				banner = new AdView(getActivity());
				banner.setAdUnitId(unit());
				banner.setAdSize(sizeFor(width));
				banner.setAdListener(new AdListener() {
					@Override
					public void onAdLoaded() {
						Log.i(TAG, "banner loaded");
					}

					@Override
					public void onAdFailedToLoad(LoadAdError error) {
						Log.w(TAG, "banner failed: " + error.getMessage());
					}
				});
				layer.addView(banner, new FrameLayout.LayoutParams(
						FrameLayout.LayoutParams.WRAP_CONTENT, FrameLayout.LayoutParams.WRAP_CONTENT));
				banner.loadAd(new AdRequest.Builder().build());
			}
			banner.setX(x);
			banner.setY(y);
			banner.setVisibility(View.VISIBLE);
			banner.resume();
		});
	}

	@UsedByGodot
	public void hideBanner() {
		runOnUiThread(() -> {
			if (banner != null) {
				banner.setVisibility(View.GONE);
				banner.pause();
			}
		});
	}

	private void removeBanner() {
		if (banner != null) {
			layer.removeView(banner);
			banner.destroy();
			banner = null;
		}
	}

	@Override
	public void onMainPause() {
		if (banner != null) {
			banner.pause();
		}
	}

	@Override
	public void onMainResume() {
		if (banner != null && banner.getVisibility() == View.VISIBLE) {
			banner.resume();
		}
	}

	@Override
	public void onMainDestroy() {
		removeBanner();
	}
}
