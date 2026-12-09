# AMS SDK

Score English WAV recordings with the [AMSoft Pronunciation Assessment API].
The SDK returns overall scores, word scores, syllables, phonemes, and timing.

Create an [AMSoft account API key] and supply it at runtime. Keep app-wide
keys in your backend. The [request examples] cover all four SDKs.

## Install version 0.2.0

```sh
npm install amsoft-sdk
python -m pip install amsoft-sdk
```

Use Node.js 22 or newer and Python 3.11 or newer.

In Xcode, add this repository as a Swift package from version 0.2.0.
Select the `AMSSDK` product for your target. The minimum is iOS 15.

On Android, place `ams-sdk-android-0.2.0.jar` from the release in
`app/libs` and add `implementation(files("libs/ams-sdk-android-0.2.0.jar"))`
to Gradle. Include the Internet permission and call from a background thread.

[AMSoft Pronunciation Assessment API]: https://amsoft.vn/docs
[AMSoft account API key]: https://amsoft.vn/account/api-keys
[request examples]: https://amsoft.vn/docs#request
