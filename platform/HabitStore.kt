package com.veveven.chacha_health

import android.app.Activity
import com.android.billingclient.api.*
import io.flutter.plugin.common.BinaryMessenger
import io.flutter.plugin.common.MethodChannel

// Non-consumable product. No health data is passed to Play.
class HabitStore(private val activity: Activity, messenger: BinaryMessenger) {
    private val product = "chacha_premium"
    private val channel = MethodChannel(messenger,"chacha/habits")
    private var details: ProductDetails? = null
    private var connecting = false
    private val client = BillingClient.newBuilder(activity)
        .enablePendingPurchases(PendingPurchasesParams.newBuilder().enableOneTimeProducts().build())
        .enableAutoServiceReconnection()
        .setListener { result, _ ->
            if (result.responseCode == BillingClient.BillingResponseCode.OK) refresh()
            else notifyState(if(result.responseCode == BillingClient.BillingResponseCode.USER_CANCELED) "cancelled" else "unavailable")
        }.build()

    init {
        channel.setMethodCallHandler { call, result ->
            when(call.method) {
                "check" -> { refresh(); result.success(null) }
                "buy" -> {
                    val item = details
                    if (item == null || !client.isReady) result.success(false)
                    else {
                        val param = BillingFlowParams.ProductDetailsParams.newBuilder()
                            .setProductDetails(item).build()
                        val flow = BillingFlowParams.newBuilder().setProductDetailsParamsList(listOf(param)).build()
                        result.success(client.launchBillingFlow(activity, flow).responseCode == BillingClient.BillingResponseCode.OK)
                    }
                }
                else -> result.notImplemented()
            }
        }
    }
    private fun notifyState(state:String, price:String?=null) {
        activity.runOnUiThread {
            if (!activity.isDestroyed) channel.invokeMethod("status", mapOf("state" to state,"price" to price))
        }
    }
    private fun refresh() {
        if (client.isReady) { owned(); return }
        if (connecting) return
        connecting = true
        client.startConnection(object : BillingClientStateListener {
            override fun onBillingSetupFinished(result:BillingResult) {
                connecting=false
                if(result.responseCode==BillingClient.BillingResponseCode.OK) owned()
                else notifyState("unavailable")
            }
            override fun onBillingServiceDisconnected() {
                connecting=false
                notifyState("unavailable")
            }
        })
    }
    private fun owned(){
        val query=QueryPurchasesParams.newBuilder().setProductType(BillingClient.ProductType.INAPP).build()
        client.queryPurchasesAsync(query) { result, purchases ->
            if(result.responseCode!=BillingClient.BillingResponseCode.OK){
                notifyState("unavailable")
                return@queryPurchasesAsync
            }
            val p=purchases.firstOrNull { product in it.products && it.packageName==activity.packageName }
            when(p?.purchaseState){
                Purchase.PurchaseState.PURCHASED -> {
                    if(p.isAcknowledged)notifyState("owned")
                    else client.acknowledgePurchase(AcknowledgePurchaseParams.newBuilder()
                        .setPurchaseToken(p.purchaseToken).build()) { ack ->
                        notifyState(if(ack.responseCode==BillingClient.BillingResponseCode.OK)"owned" else "unavailable")
                    }
                }
                Purchase.PurchaseState.PENDING -> notifyState("pending")
                else -> catalog()
            }
        }
    }
    private fun catalog(){
        val item=QueryProductDetailsParams.Product.newBuilder()
            .setProductId(product).setProductType(BillingClient.ProductType.INAPP).build()
        client.queryProductDetailsAsync(QueryProductDetailsParams.newBuilder()
            .setProductList(listOf(item)).build()) { result, data ->
            if(result.responseCode!=BillingClient.BillingResponseCode.OK) {
                notifyState("unavailable")
            } else {
                details=data.productDetailsList.firstOrNull{it.productId==product}
                val price=details?.oneTimePurchaseOfferDetails?.formattedPrice
                notifyState(if(price==null)"unlisted" else "ready",price)
            }
        }
    }
    fun close(){channel.setMethodCallHandler(null);client.endConnection()}
}
