# Vendor Tree for Infinix Hot 60 Pro (`X6885-OP`)

Prebuilt vendor/ODM/DLKM Makefile tree derived from stock XOS
`X6885-16.3.0.155SP15(OP006PF001AZ)` (Android 16, SDK 36, `target-level="202504"`).

Large `.img` blobs are excluded from Git. Extract raw stock images directly from
`super.img` (pure Python 3, no external tools needed):
```bash
./extract-images.sh /path/to/155SP15/super.img
```

## Stock `155SP15` Partition Images (`images/`)
| File | Size (EROFS) | SHA-256 |
| --- | ---: | --- |
| `odm_a.img` | `849,420,288 B` | `7402370153d5612a67eeadc2a5f847474c98a442ec76b3889996856e98f3adeb` |
| `odm_dlkm_a.img` | `4,255,744 B` | `ff0852910aa24b312b50d57b17d4f10141898164172a75ed85b789266652a890` |
| `system_dlkm_a.img` | `7,790,592 B` | `6a5e2c65130c13d2249b806c963c17cf08de016e8c7fd80211c18fcd3e705760` |
| `vendor_a.img` | `651,489,280 B` | `142fec9a299ef32dc11a8e8d7dd53adb4377932860244f869bc75aad0cc3086b` |
| `vendor_dlkm_a.img` | `13,889,536 B` | `8095ec727960e5641423db44832ebe2ba660805322d910c66b7c5b4953d1d4e7` |

*(See `audio_dolby/README.md` for the patched Dolby Atmos + audio `vendor_a`/`odm_a` images and `audio_dolby/dax-default.xml`.)*

## Files Included
- `BoardConfigVendor.mk` — Guarded `BOARD_PREBUILT_*IMAGE` hooks (works with or without extracted images).
- `X6885-vendor.mk` & `Android.bp` — Soong namespace setup.
- `extract-images.sh` — Pure-Python sparse + LP v10.2 extractor with SHA-256 verification.
- `SHA256SUMS.txt` — Verified hashes for all stock & Dolby/audio artifacts.
- `audio_dolby/` — `dax-default.xml` + verified Dolby/audio patch notes.
- `proprietary-files-vendor.txt` (`4154` files) & `proprietary-files-odm.txt` (`746` files) — Full reference inventory from stock `installed-files-*.txt`.
