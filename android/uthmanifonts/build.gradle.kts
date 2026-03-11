plugins {
    id("com.android.asset-pack")
}

assetPack {
    packName = "uthmanifonts"
    dynamicDelivery {
        deliveryType = "install-time"
    }
}
