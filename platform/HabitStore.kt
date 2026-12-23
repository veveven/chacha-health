package com.veveven.chacha_health

import android.app.Activity
import android.content.Intent
import android.net.Uri
import com.android.billingclient.api.*
import io.flutter.plugin.common.BinaryMessenger
import io.flutter.plugin.common.MethodChannel

// Separate Play entitlements. A subscription ending cannot erase a lifetime purchase.
class HabitStore(private val activity: Activity, messenger: BinaryMessenger) {
    private val products = mapOf("chacha_premium" to BillingClient.ProductType.INAPP,
        "chacha_monthly" to BillingClient.ProductType.SUBS)
    private val channel = MethodChannel(messenger,"chacha/habits")
    private data class Item(val details:ProductDetails, val offer:String?)
    private val catalog = mutableMapOf<String,Item>()
    private var connecting = false
    private var generation = 0
    private var closed = false
    private val client = BillingClient.newBuilder(activity)
        .enablePendingPurchases(PendingPurchasesParams.newBuilder().enableOneTimeProducts().build())
        .enableAutoServiceReconnection()
        .setListener { result, _ ->
            if (result.responseCode == BillingClient.BillingResponseCode.OK) refresh()
            else fail(if(result.responseCode == BillingClient.BillingResponseCode.USER_CANCELED) "cancelled" else "unavailable")
        }.build()
    init {
        channel.setMethodCallHandler { call, result ->
            when(call.method) {
                "check" -> { refresh(); result.success(null) }
                "buy", "subscribe" -> {
                    val item=catalog[if(call.method=="subscribe") "chacha_monthly" else "chacha_premium"]
                    if(item==null || !client.isReady) result.success(false)
                    else {
                        val builder=BillingFlowParams.ProductDetailsParams.newBuilder().setProductDetails(item.details)
                        item.offer?.let { builder.setOfferToken(it) }
                        val flow=BillingFlowParams.newBuilder().setProductDetailsParamsList(listOf(builder.build())).build()
                        result.success(client.launchBillingFlow(activity,flow).responseCode==BillingClient.BillingResponseCode.OK)
                    }
                }
                "manage" -> {
                    val uri=Uri.parse("https://play.google.com/store/account/subscriptions?sku=chacha_monthly&package="+activity.packageName)
                    result.success(runCatching { activity.startActivity(Intent(Intent.ACTION_VIEW,uri)) }.isSuccess)
                }
                else -> result.notImplemented()
            }
        }
    }
    private fun notifyState(id:String,state:String,price:String?=null) {
        if (!closed && !activity.isDestroyed) channel.invokeMethod("status",
            mapOf("state" to state,"price" to price,"monthly" to (id=="chacha_monthly")))
    }
    private fun fail(code:String){ products.keys.forEach{notifyState(it,code)} }
    private fun refresh(){
        if(closed)return
        if(client.isReady){ owned(); return }
        if(connecting)return
        connecting=true
        client.startConnection(object:BillingClientStateListener{
            override fun onBillingSetupFinished(result:BillingResult) {
                connecting=false
                if(result.responseCode==BillingClient.BillingResponseCode.OK)owned() else fail("unavailable")
            }
            override fun onBillingServiceDisconnected(){connecting=false;fail("unavailable")}
        })
    }
    private fun owned(){
        if(closed)return
        val revision=++generation
        catalog.clear()
        for((id,type) in products){
            client.queryPurchasesAsync(QueryPurchasesParams.newBuilder().setProductType(type).build()){result, purchases ->
                activity.runOnUiThread main@{
                    if(closed||revision!=generation)return@main
                    if(result.responseCode!=BillingClient.BillingResponseCode.OK){
                        notifyState(id,"unavailable")
                        return@main
                    }
                    val matches=purchases.filter{id in it.products && it.packageName==activity.packageName}
                    val p=matches.firstOrNull{it.purchaseState==Purchase.PurchaseState.PURCHASED}
                    if(p!=null){
                        if(p.isAcknowledged)notifyState(id,"owned")
                        else client.acknowledgePurchase(AcknowledgePurchaseParams.newBuilder()
                            .setPurchaseToken(p.purchaseToken).build()){ack->
                            activity.runOnUiThread {
                                if(revision==generation)notifyState(id,if(ack.responseCode==BillingClient.BillingResponseCode.OK)"owned" else "unavailable")
                            }
                        }
                    }else if(matches.any{it.purchaseState==Purchase.PurchaseState.PENDING})notifyState(id,"pending")
                    else {
                        notifyState(id,"absent")
                        price(id,type,revision)
                    }
                }
            }
        }
    }
    private fun price(id:String,type:String,revision:Int){
        val product=QueryProductDetailsParams.Product.newBuilder().setProductId(id).setProductType(type).build()
        client.queryProductDetailsAsync(QueryProductDetailsParams.newBuilder().setProductList(listOf(product)).build()){result,data->
            activity.runOnUiThread main@{
                if(closed||revision!=generation)return@main
                val info=data.productDetailsList.firstOrNull{it.productId==id}
                if(result.responseCode!=BillingClient.BillingResponseCode.OK||info==null){
                    notifyState(id,"unlisted")
                    return@main
                }
                val monthly=type==BillingClient.ProductType.SUBS
                val plan=if(monthly)info.subscriptionOfferDetails?.firstOrNull{
                    val phase=it.pricingPhases.pricingPhaseList.singleOrNull()
                    it.offerId==null && phase!=null && phase.billingPeriod=="P1M" &&
                        phase.recurrenceMode==ProductDetails.RecurrenceMode.INFINITE_RECURRING
                }else null
                val amount=if(monthly)plan?.pricingPhases?.pricingPhaseList?.single()?.formattedPrice
                    else info.oneTimePurchaseOfferDetails?.formattedPrice
                if(amount!=null)catalog[id]=Item(info,plan?.offerToken)
                notifyState(id,if(amount==null)"unlisted" else "ready",amount)
            }
        }
    }
    fun close(){closed=true;channel.setMethodCallHandler(null);client.endConnection()}
}
