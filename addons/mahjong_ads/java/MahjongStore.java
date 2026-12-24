package com.emptyfishtank.ads;

import android.app.Activity;
import android.util.Log;

import com.android.billingclient.api.AcknowledgePurchaseParams;
import com.android.billingclient.api.BillingClient;
import com.android.billingclient.api.BillingClient.BillingResponseCode;
import com.android.billingclient.api.BillingClient.ProductType;
import com.android.billingclient.api.BillingClientStateListener;
import com.android.billingclient.api.BillingFlowParams;
import com.android.billingclient.api.BillingResult;
import com.android.billingclient.api.PendingPurchasesParams;
import com.android.billingclient.api.ProductDetails;
import com.android.billingclient.api.Purchase;
import com.android.billingclient.api.QueryProductDetailsParams;
import com.android.billingclient.api.QueryPurchasesParams;

import org.godotengine.godot.Godot;
import org.godotengine.godot.plugin.GodotPlugin;
import org.godotengine.godot.plugin.SignalInfo;
import org.godotengine.godot.plugin.UsedByGodot;

import java.util.Collections;
import java.util.HashSet;
import java.util.List;
import java.util.Set;

/** Sells one thing through Google Play: no more ads. scripts/store.gd is the game's side. */
public class MahjongStore extends GodotPlugin {
	private static final String TAG = "MahjongStore";
	private static final String PRODUCT = "remove_ads";  // the product ID in Play Console

	private BillingClient client;
	private boolean connecting;
	private volatile ProductDetails details;

	public MahjongStore(Godot godot) {
		super(godot);
	}

	@Override
	public String getPluginName() {
		return "MahjongStore";
	}

	@Override
	public Set<SignalInfo> getPluginSignals() {
		Set<SignalInfo> signals = new HashSet<>();
		signals.add(new SignalInfo("priced", String.class));  // the price in the player's own money
		signals.add(new SignalInfo("checked", Boolean.class));  // Google's answer: bought or not
		signals.add(new SignalInfo("failed", String.class));  // offline, cancelled, pending or error
		return signals;
	}

	/** Asks Google for the price and whether it's been bought. */
	@UsedByGodot
	public void refresh() {
		runOnUiThread(() -> {
			Activity activity = getActivity();
			if (activity == null) {
				return;
			}
			if (client == null) {
				client = BillingClient.newBuilder(activity)
						.setListener(this::onBought)
						.enablePendingPurchases(PendingPurchasesParams.newBuilder().enableOneTimeProducts().build())
						.enableAutoServiceReconnection()
						.build();
			}
			if (client.isReady()) {
				ask();
			} else if (!connecting) {
				connecting = true;
				client.startConnection(new BillingClientStateListener() {
					@Override
					public void onBillingSetupFinished(BillingResult result) {
						runOnUiThread(() -> {
							connecting = false;
							if (client == null) {
								return;
							}
							Log.i(TAG, "connected: " + result.getResponseCode() + " " + result.getDebugMessage());
							if (result.getResponseCode() == BillingResponseCode.OK) {
								ask();
							} else {
								emitSignal("failed", "offline");
							}
						});
					}

					@Override
					public void onBillingServiceDisconnected() {
						runOnUiThread(() -> connecting = false);
					}
				});
			}
		});
	}

	private void ask() {
		client.queryProductDetailsAsync(QueryProductDetailsParams.newBuilder().setProductList(
				Collections.singletonList(QueryProductDetailsParams.Product.newBuilder()
						.setProductId(PRODUCT).setProductType(ProductType.INAPP).build())).build(),
				(result, found) -> {
					List<ProductDetails> list = found.getProductDetailsList();
					Log.i(TAG, "products: " + list.size() + " " + result.getDebugMessage());
					if (result.getResponseCode() == BillingResponseCode.OK && !list.isEmpty()) {
						ProductDetails.OneTimePurchaseOfferDetails offer = offerOf(list.get(0));
						if (offer != null) {
							details = list.get(0);
							emitSignal("priced", offer.getFormattedPrice());
						}
					}
				});
		client.queryPurchasesAsync(QueryPurchasesParams.newBuilder().setProductType(ProductType.INAPP).build(),
				(result, purchases) -> {
					if (result.getResponseCode() == BillingResponseCode.OK) {
						emitSignal("checked", owns(purchases));
					} else {
						emitSignal("failed", "offline");
					}
				});
	}

	private static ProductDetails.OneTimePurchaseOfferDetails offerOf(ProductDetails product) {
		List<ProductDetails.OneTimePurchaseOfferDetails> offers = product.getOneTimePurchaseOfferDetailsList();
		return offers == null || offers.isEmpty() ? product.getOneTimePurchaseOfferDetails() : offers.get(0);
	}

	@UsedByGodot
	public void buy() {
		runOnUiThread(() -> {
			ProductDetails product = details;
			if (client == null || product == null || getActivity() == null) {
				emitSignal("failed", "offline");
				return;
			}
			BillingFlowParams.ProductDetailsParams.Builder item =
					BillingFlowParams.ProductDetailsParams.newBuilder().setProductDetails(product);
			String token = offerOf(product).getOfferToken();
			if (token != null && !token.isEmpty()) {
				item.setOfferToken(token);
			}
			BillingResult result = client.launchBillingFlow(getActivity(), BillingFlowParams.newBuilder()
					.setProductDetailsParamsList(Collections.singletonList(item.build())).build());
			if (result.getResponseCode() != BillingResponseCode.OK) {
				onBought(result, null);
			}
		});
	}

	/** Google calls this when its payment screen closes, or a slow payment goes through. */
	private void onBought(BillingResult result, List<Purchase> purchases) {
		int code = result.getResponseCode();
		Log.i(TAG, "purchase: " + code + " " + result.getDebugMessage());
		if (code == BillingResponseCode.OK && purchases != null) {
			if (owns(purchases)) {
				emitSignal("checked", true);
			} else {
				emitSignal("failed", "pending");
			}
		} else if (code == BillingResponseCode.ITEM_ALREADY_OWNED) {
			refresh();
		} else {
			emitSignal("failed", code == BillingResponseCode.USER_CANCELED ? "cancelled" : "error");
		}
	}

	/** Also tells Google we've handed it over; otherwise it refunds the player after 3 days. */
	private boolean owns(List<Purchase> purchases) {
		boolean owned = false;
		for (Purchase purchase : purchases) {
			if (!purchase.getProducts().contains(PRODUCT)
					|| purchase.getPurchaseState() != Purchase.PurchaseState.PURCHASED) {
				continue;  // a pending payment doesn't count yet
			}
			owned = true;
			BillingClient store = client;
			if (!purchase.isAcknowledged() && store != null) {
				store.acknowledgePurchase(AcknowledgePurchaseParams.newBuilder()
						.setPurchaseToken(purchase.getPurchaseToken()).build(),
						result -> Log.i(TAG, "acknowledged: " + result.getResponseCode()));  // retried at the next refresh
			}
		}
		return owned;
	}

	@Override
	public void onMainResume() {
		if (client != null) {  // a slow payment may have gone through, or a refund
			refresh();
		}
	}

	@Override
	public void onMainDestroy() {
		if (client != null) {
			client.endConnection();
			client = null;
		}
	}
}
