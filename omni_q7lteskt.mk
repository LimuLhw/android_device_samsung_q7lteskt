# Inherit from the common Omni product configuration
$(call inherit-product, $(SRC_TARGET_DIR)/product/full_base_telephony.mk)
$(call inherit-product, vendor/omni/config/common.mk)

PRODUCT_NAME := omni_q7lteskt
PRODUCT_DEVICE := q7lteskt
PRODUCT_BRAND := samsung
PRODUCT_MODEL := SM-T255S
PRODUCT_MANUFACTURER := samsung
