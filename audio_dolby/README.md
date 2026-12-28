# Audio & Dolby Atmos Patched Partition Notes (`X6885-OP`)

Reference metadata for the patched `vendor_a_audio_dolby.img` and
`odm_a_audio_dolby.img` used alongside `addons/DolbyAtmos/` (`co.aospa.dolby`).

| Artifact | Bytes | EROFS UUID | SHA-256 |
| --- | ---: | --- | --- |
| `vendor_a_audio_dolby.img` | `647,467,008` | `88e44085-d006-5a03-a3a4-52d9f3a75de1` | `dfbb7594bbea55808bc17abe0ef5614bf178b3afeb919139bd5a2fceeaf42ccf` |
| `odm_a_audio_dolby.img` | `849,428,480` | `949eb5e0-b5a2-5e13-a5f9-875cc256b592` | `6b9a143637b57544536c42d8b24d8ca9057978f2447d9a501b75669322d525cd` |
| `dax-default.xml` | `90,513` | — | `62ca25885d5fbe956c5b4402406aeb58f73fb6e3929aadd9162f03f5a331350a` |

Verified settings inside `vendor_a_audio_dolby.img`:
- `etc/audio_param/PlaybackVolAna_AudioParam.xml`: `speaker_pga="10"`
- `etc/audio_param/SoundEnhancement_AudioParam.xml`: `besloudness="0x2"`
- `build.prop`: `ro.vendor.dolby.dax.version=DAX3_3.14.1.14.r1`
- Live-verified on PixelOS 17.2 and crDroid 13.2 v1 (`vendor.dolby.dms.service`,
  `IDms/default: found`, `DAP` `9d4921da-8225-4f29-aefa-39537a04bcaa` registered & enabled).
