# Vendor Tree for Infinix Hot 60 Pro (`X6885-OP`)

Prebuilt vendor/ODM/DLKM partition Makefile tree derived from stock XOS
`X6885-16.3.0.155SP15(OP006PF001AZ)` (Android 16, SDK 36, `target-level="202504"`).

Large `.img` blobs (>100 MB) are intentionally excluded from Git; place them in `images/`:
- `vendor_a.img` (`647,462,912 B` — includes `speaker_pga=4` audio fix)
- `odm_a.img` (`849,412,096 B` — includes `ro.odm.tr_light.backlight.hal.optimization.feature.support=1`, `TRAN_AUDIO_NUMBER_OF_SPK=2`, `speaker_pga=4`, `PlaybackVolDigi`, `SpeechVol`, `VoIPVol`)
- `vendor_dlkm_a.img`
- `odm_dlkm_a.img`
- `system_dlkm_a.img`
